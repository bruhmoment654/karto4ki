import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/auth/domain/bloc/auth_bloc.dart';
import 'package:quizzerg/feature/auth/presentation/auth_screen.dart';
import 'package:quizzerg/feature/auth/presentation/auth_view.dart';
import 'package:quizzerg/network/error/api_exception.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_themes.dart';

class _MockViewModel implements IAuthViewModel {
  _MockViewModel(AuthState state) : authState = FakeStateStreamable(state);

  @override
  final StateStreamable<AuthState> authState;

  @override
  void onSignInTap() {}

  @override
  void onBackTap() {}
}

/// Контент появляется каскадом по таймерам, а лоадер на кнопке крутится
/// бесконечно — `zolotoTest` ждёт `pumpAndSettle` и не дождался бы ни того,
/// ни другого: тикеры выключены, анимации — в reduced-motion.
Widget _screen(AuthState state) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: TickerMode(
      enabled: false,
      child: AuthView(viewModel: _MockViewModel(state)),
    ),
  ),
);

void main() {
  // Гость открыл экран входа.
  Zoloto.zolotoTest(
    'auth_unauthorized',
    widgetBuilder: (context, tester, testCase) =>
        _screen(const AuthState.unauthorized()),
  );

  // Предыдущая попытка входа провалилась: экран остаётся, ошибка уходит
  // в снекбар, поэтому вёрстка та же — проверяем, что она не разъезжается.
  Zoloto.zolotoTest(
    'auth_error',
    widgetBuilder: (context, tester, testCase) => _screen(
      const AuthState.unauthorized(
        error: AuthInvalidToken(code: 'auth.invalid_token', statusCode: 401),
      ),
    ),
  );

  // Идёт вход: лоадер вместо знака Google, кнопки неактивны.
  Zoloto.zolotoTest(
    'auth_authorizing',
    widgetBuilder: (context, tester, testCase) =>
        _screen(const AuthState.authorizing()),
  );

  Zoloto.zolotoTest(
    'auth_unauthorized_light',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      GoldenThemes.light,
      _screen(const AuthState.unauthorized()),
    ),
  );

  Zoloto.zolotoTest(
    'auth_authorizing_light_monochrome',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      GoldenThemes.lightMonochrome,
      _screen(const AuthState.authorizing()),
    ),
  );
}
