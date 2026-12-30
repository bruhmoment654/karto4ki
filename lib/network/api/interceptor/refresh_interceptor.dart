import 'dart:async';

import 'package:dio/dio.dart';

import 'package:quizzerg/network/api/auth_token_provider.dart';
import 'package:quizzerg/network/api/public_paths.dart';
import 'package:quizzerg/network/error/api_exception.dart';

/// Обновляет токен на 401 и повторяет запрос.
///
/// Обновление — single-flight: параллельные 401 ждут один общий refresh.
/// Иначе один и тот же refresh-токен уйдёт на сервер дважды, сработает
/// reuse-detection и будет отозвана вся цепочка токенов.
///
/// Сессия считается истёкшей только при явном отказе сервера
/// ([IAuthTokenProvider.refreshTokens] вернул `false`). Любой другой провал
/// refresh — обрыв сети, 5xx, 429, сбой хранилища — сессию не трогает:
/// refresh-токен на устройстве по-прежнему годен, а запрос падает с ошибкой
/// самого refresh, а не с 401.
class RefreshInterceptor extends Interceptor {
  static const _retriedKey = 'auth_refresh_retried';

  final IAuthTokenProvider _tokenProvider;
  final Dio _dio;

  Future<_RefreshOutcome>? _inFlight;

  RefreshInterceptor({
    required IAuthTokenProvider tokenProvider,
    required Dio dio,
  })  : _tokenProvider = tokenProvider,
        _dio = dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_shouldRefresh(err)) {
      handler.next(err);
      return;
    }

    final options = err.requestOptions;
    final outcome = await _hasNewerToken(options)
        ? const _Refreshed()
        : await _refreshOnce();

    switch (outcome) {
      case _SessionExpired():
        handler.next(err);
        return;
      case _RefreshFailed(:final error):
        // `reject`, а не `next`: дальше по цепочке стоит RetryInterceptor,
        // и ошибку без ответа он принял бы за сетевую и повторил запрос —
        // то есть ещё трижды сходил бы в `/auth/refresh`.
        handler.reject(
          DioException(
            requestOptions: options,
            error: error,
            message: error.message,
          ),
        );
        return;
      case _Refreshed():
        break;
    }

    options.extra[_retriedKey] = true;

    try {
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _shouldRefresh(DioException err) {
    if (err.response?.statusCode != 401) return false;
    if (PublicPaths.isPublic(err.requestOptions.path)) return false;

    return err.requestOptions.extra[_retriedKey] != true;
  }

  /// Запрос ушёл со старым токеном, а на устройстве уже лежит другой.
  ///
  /// Так бывает, когда 401 приходит после завершённого refresh: запрос был
  /// отправлен до него. Обновлять токен второй раз незачем — каждый лишний
  /// `/auth/refresh` это ротация, которую можно потерять по дороге.
  Future<bool> _hasNewerToken(RequestOptions options) async {
    try {
      final current = await _tokenProvider.accessToken();
      if (current == null || current.isEmpty) return false;

      return options.headers['Authorization'] != 'Bearer $current';
    } on Object {
      // Хранилище не прочиталось. Ошибку не теряем: refresh читает его же
      // и вернёт её вызывающему коду.
      return false;
    }
  }

  Future<_RefreshOutcome> _refreshOnce() {
    final pending = _inFlight;
    if (pending != null) return pending;

    final flight = _runRefresh();
    _inFlight = flight;

    return flight;
  }

  Future<_RefreshOutcome> _runRefresh() async {
    try {
      if (await _tokenProvider.refreshTokens()) return const _Refreshed();

      // Явный отказ сервера — это «сессия истекла», а не повод ретраить.
      await _tokenProvider.onSessionExpired();

      return const _SessionExpired();
    } on ApiException catch (error) {
      // Сети нет, сервер лежит или душит лимитом — сессия ни при чём.
      // Чистить токены нельзя: пользователь разлогинится из-за одного
      // потерянного пакета или рестарта сервера.
      return _RefreshFailed(error);
    } on Object catch (error, stackTrace) {
      return _RefreshFailed(
        UnknownApiException(message: error.toString(), stackTrace: stackTrace),
      );
    } finally {
      _inFlight = null;
    }
  }
}

/// Чем закончилась попытка обновить токен.
sealed class _RefreshOutcome {
  const _RefreshOutcome();
}

/// Токен свежий, запрос можно повторить.
final class _Refreshed extends _RefreshOutcome {
  const _Refreshed();
}

/// Сервер отказал: refresh неизвестен, отозван или истёк.
final class _SessionExpired extends _RefreshOutcome {
  const _SessionExpired();
}

/// Обновить не удалось, но сессия цела.
final class _RefreshFailed extends _RefreshOutcome {
  final ApiException error;

  const _RefreshFailed(this.error);
}
