import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/settings/domain/bloc/settings_bloc.dart';
import 'package:quizzerg/feature/settings/presentation/settings_screen.dart';
import 'package:quizzerg/feature/settings/presentation/settings_view.dart';
import 'package:quizzerg/feature/test_execution/domain/bloc/attempt_history_bloc.dart';
import 'package:quizzerg/feature/test_execution/domain/entity/attempt_history_usage.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_locales.dart';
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
  void onLanguageChanged(AppLanguage language) {}

  @override
  void onSystemColorsChanged({required bool isEnabled}) {}

  @override
  void onCardFontSizeChanged(double value) {}

  @override
  void onStatsExportPressed() {}

  @override
  void onAttemptHistoryClearPressed() {}

  @override
  void onBackPressed() {}
}

/// Акцент «темы устройства» — зелёный, чтобы отличаться от фиолетового
/// оттенка из настроек.
const _systemAccent = Color(0xFF2E7D32);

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
  Color? systemAccent,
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
              systemAccent: systemAccent,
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

  // Английский и французский: длина строк в карточках, выбранный язык.
  // Система отдаёт цвета — виден и переключатель «Цвета системы».
  for (final (locale, language) in [
    (goldenLocales.first, AppLanguage.en),
    (goldenLocales.last, AppLanguage.fr),
  ]) {
    Zoloto.zolotoTest(
      'settings_view_l10n_${locale.languageCode}',
      widgetBuilder: (context, tester, testCase) => goldenLocalized(
        locale,
        _screen(
          settings: SettingsDto(
            themeMode: AppThemeMode.dark,
            language: language,
          ),
          systemAccent: _systemAccent,
        ),
      ),
      testHeight: const TestHeight$BasedOnContent(),
    );
  }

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

  // Система отдаёт цвета, настройка выключена: переключатель над слайдером
  // акцента, тема — от оттенка из настроек.
  Zoloto.zolotoTest(
    'settings_view_system_colors_off',
    widgetBuilder: (context, tester, testCase) => _screen(
      settings: const SettingsDto(themeMode: AppThemeMode.dark),
      systemAccent: _systemAccent,
    ),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // Настройка включена: слайдер акцента свёрнут, тема — от цвета системы.
  Zoloto.zolotoTest(
    'settings_view_system_colors_on',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      AppTheme.dark(seedColor: _systemAccent),
      _screen(
        settings: const SettingsDto(
          themeMode: AppThemeMode.dark,
          useSystemColors: true,
        ),
        systemAccent: _systemAccent,
      ),
    ),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // Монохром: серая палитра, от системы — только акцент.
  Zoloto.zolotoTest(
    'settings_view_system_colors_on_monochrome',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      AppTheme.dark(
        seedColor: _systemAccent,
        palette: const MonochromePalette(),
      ),
      _screen(
        settings: const SettingsDto(
          themeMode: AppThemeMode.dark,
          colorStyle: AppColorStyle.monochrome,
          useSystemColors: true,
        ),
        systemAccent: _systemAccent,
      ),
    ),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
