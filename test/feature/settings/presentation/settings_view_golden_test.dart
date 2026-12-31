import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/settings/domain/bloc/settings_bloc.dart';
import 'package:quizzerg/feature/settings/presentation/settings_screen.dart';
import 'package:quizzerg/feature/settings/presentation/settings_view.dart';
import 'package:quizzerg/feature/test_execution/domain/bloc/attempt_history_bloc.dart';
import 'package:quizzerg/feature/test_execution/domain/entity/attempt_history_usage.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_themes.dart';
import '../../../util/static_gif_bundle.dart';

class _MockViewModel implements ISettingsViewModel {
  _MockViewModel({
    required SettingsState settings,
    required AttemptHistoryState history,
  }) : settingsState = FakeStateStreamable(settings),
       attemptHistoryState = FakeStateStreamable(history);

  @override
  final StateStreamable<SettingsState> settingsState;

  @override
  final StateStreamable<AttemptHistoryState> attemptHistoryState;

  @override
  void onAnimationDurationChanged(double value) {}

  @override
  void onAccentColorHueChanged(double value) {}

  @override
  void onThemeModeChanged(AppThemeMode mode) {}

  @override
  void onColorStyleChanged(AppColorStyle style) {}

  @override
  void onCardFontSizeChanged(double value) {}

  @override
  void onStatsExportPressed() {}

  @override
  void onAttemptHistoryClearPressed() {}

  @override
  void onBackPressed() {}
}

const _loaded = AttemptHistoryState.loaded(
  usage: AttemptHistoryUsage(bytes: 1200000),
);

/// Лоадеры в кнопках и скелетон крутятся бесконечно, а `zolotoTest` ждёт
/// `pumpAndSettle`: тикеры выключены, анимации — в reduced-motion, GIF
/// скелета в шапке и внизу экрана подменён заглушкой.
Widget _screen({
  required SettingsDto settings,
  AttemptHistoryState history = _loaded,
  bool isExporting = false,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: TickerMode(
      enabled: false,
      child: withStaticGifs(
        SettingsView(
          viewModel: _MockViewModel(
            settings: SettingsState(
              settings: settings,
              appVersion: '1.4.0 (52)',
              isExporting: isExporting,
            ),
            history: history,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  Zoloto.zolotoTest(
    'settings_view',
    widgetBuilder: (context, tester, testCase) =>
        _screen(settings: const SettingsDto(themeMode: AppThemeMode.dark)),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'settings_view_light',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      GoldenThemes.light,
      _screen(settings: const SettingsDto(themeMode: AppThemeMode.light)),
    ),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // История ещё считается, экспорт идёт: скелетон и лоадер в кнопке.
  Zoloto.zolotoTest(
    'settings_view_busy_monochrome',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      GoldenThemes.darkMonochrome,
      _screen(
        settings: const SettingsDto(
          themeMode: AppThemeMode.dark,
          colorStyle: AppColorStyle.monochrome,
        ),
        history: const AttemptHistoryState.loading(),
        isExporting: true,
      ),
    ),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
