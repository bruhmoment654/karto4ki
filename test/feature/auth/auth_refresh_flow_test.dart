import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/auth/data/auth_token_provider.dart';
import 'package:quizzerg/feature/auth/data/repository/auth_api_repository.dart';
import 'package:quizzerg/feature/auth/data/repository/auth_status_repository.dart';
import 'package:quizzerg/feature/auth/domain/entity/auth_status.dart';
import 'package:quizzerg/feature/auth/domain/entity/auth_token_pair.dart';
import 'package:quizzerg/network/api/api_client.dart';
import 'package:quizzerg/network/api/api_config.dart';
import 'package:quizzerg/network/api/api_environment.dart';
import 'package:quizzerg/network/api/dio_factory.dart';
import 'package:quizzerg/network/error/api_exception.dart';

import 'auth_fakes.dart';

/// Фейковый бэкенд с настоящей ротацией refresh-токена.
///
/// Повторяет `karto4ki_backend`: refresh одноразовый, предъявленный повторно
/// даёт `401 auth.invalid_token`, приватные пути принимают только текущий
/// access. Сеть наружу не уходит — это адаптер Dio.
class _FakeBackend implements HttpClientAdapter {
  static const refreshDelay = Duration(milliseconds: 10);
  static const slowDelay = Duration(milliseconds: 60);

  String access = 'access-1';
  String refresh = 'refresh-0';
  int generation = 1;
  int refreshCalls = 0;

  /// Статус, которым `/auth/refresh` отвечает вместо ротации.
  int? refreshStatus;

  /// `/auth/refresh` рвёт соединение, не ответив.
  bool refreshDropsConnection = false;

  /// Вызывается, когда `/auth/refresh` уже принят, но ещё не ответил.
  Future<void> Function()? onRefreshInFlight;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/auth/refresh') return _refresh(options);

    final header = options.headers['Authorization'];
    // Медленный путь: его 401 приходит уже после того, как refresh завершён.
    if (options.path == '/slow' && header != 'Bearer $access') {
      await Future<void>.delayed(slowDelay);

      return _json(401, {'code': 'auth.invalid_token'});
    }

    return header == 'Bearer $access'
        ? _json(200, {'ok': true})
        : _json(401, {'code': 'auth.invalid_token'});
  }

  @override
  void close({bool force = false}) {}

  Future<ResponseBody> _refresh(RequestOptions options) async {
    refreshCalls++;
    await Future<void>.delayed(refreshDelay);
    await onRefreshInFlight?.call();

    if (refreshDropsConnection) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'connection reset',
      );
    }

    final status = refreshStatus;
    if (status != null) return _json(status, const {});

    final presented = (options.data as Map<String, dynamic>)['refresh'];
    if (presented != refresh) {
      return _json(401, {'code': 'auth.invalid_token'});
    }

    generation++;
    access = 'access-$generation';
    refresh = 'refresh-$generation';

    return _json(200, {'accessToken': access, 'refreshToken': refresh});
  }

  ResponseBody _json(int status, Map<String, Object?> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
}

void main() {
  late _FakeBackend backend;
  late FakeAuthTokenStorage storage;
  late AuthStatusRepository authStatus;
  late ApiClient client;

  Future<Object?> get(String path) => client.request(
    send: (dio) => dio.get<Object?>(path),
    parse: (data) => data,
  );

  setUp(() async {
    backend = _FakeBackend();
    // Access на устройстве протух: сервер ждёт `access-1`.
    storage = FakeAuthTokenStorage(
      const AuthTokenPair(accessToken: 'expired', refreshToken: 'refresh-0'),
    );
    authStatus = AuthStatusRepository(storage: storage);
    await authStatus.restore();

    final provider = AuthTokenProvider(
      authStatus: authStatus,
      errorLogger: const SilentErrorLogger(),
    );
    final dio = DioFactory.create(
      config: const ApiConfig(environment: AppUrl.dev),
      tokenProvider: provider,
      errorLogger: const SilentErrorLogger(),
    )..httpClientAdapter = backend;
    client = ApiClient(dio);
    provider.attach(AuthApiRepository(client: client));
  });

  tearDown(() => authStatus.close());

  group('Обновление токена через весь транспорт', () {
    test(
      'десять параллельных 401 — один refresh, никто не разлогинен',
      () async {
        await Future.wait([for (var i = 0; i < 10; i++) get('/tests/$i')]);

        expect(backend.refreshCalls, 1);
        expect(authStatus.status, AuthStatus.authorized);
        expect(storage.pair?.refreshToken, backend.refresh);
      },
    );

    test(
      '401, пришедший после завершённого refresh, не обновляет токен снова',
      () async {
        await Future.wait([get('/me'), get('/slow')]);

        // Запрос ушёл со старым access, а токен к его 401 уже свежий:
        // достаточно повторить, второй refresh не нужен.
        expect(backend.refreshCalls, 1);
        expect(authStatus.status, AuthStatus.authorized);
      },
    );

    for (final status in [500, 502, 503, 429]) {
      test(
        '$status на refresh — сессия цела, ошибка не «токен невалиден»',
        () async {
          backend.refreshStatus = status;

          await expectLater(
            get('/me'),
            throwsA(
              isA<ApiException>().having(
                (error) => error,
                'не 401',
                isNot(isA<AuthInvalidToken>()),
              ),
            ),
          );
          expect(authStatus.status, AuthStatus.authorized);
          expect(storage.pair?.refreshToken, 'refresh-0');

          // Сервер ожил — тот же refresh-токен срабатывает.
          backend.refreshStatus = null;
          await get('/me');
          expect(authStatus.status, AuthStatus.authorized);
        },
      );
    }

    test('обрыв сети на refresh — сессия цела, наружу уходит офлайн', () async {
      backend.refreshDropsConnection = true;

      await expectLater(get('/me'), throwsA(isA<NetworkUnavailable>()));
      expect(authStatus.status, AuthStatus.authorized);
      expect(storage.pair?.refreshToken, 'refresh-0');
    });

    test('явный отказ сервера (401 на refresh) — сессия истекла', () async {
      storage.pair = const AuthTokenPair(
        accessToken: 'expired',
        refreshToken: 'revoked',
      );

      await expectLater(get('/me'), throwsA(isA<AuthInvalidToken>()));
      expect(authStatus.status, AuthStatus.expired);
      expect(storage.pair, isNull);
    });

    test('выход из аккаунта во время refresh не воскрешает сессию', () async {
      backend.onRefreshInFlight = authStatus.clear;

      await expectLater(get('/me'), throwsA(isA<ApiException>()));
      expect(storage.pair, isNull);
      expect(authStatus.status, AuthStatus.unauthorized);
    });
  });
}
