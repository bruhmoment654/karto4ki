import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/settings/domain/bloc/settings_bloc.dart';
import 'package:quizzerg/feature/settings/presentation/settings_screen.dart';
import 'package:quizzerg/feature/settings/presentation/settings_view.dart';
import 'package:quizzerg/feature/test_execution/domain/bloc/attempt_history_bloc.dart';
import 'package:quizzerg/l10n/app_localizations.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/slider/hue_slider.dart';
import 'package:quizzerg/uikit/switch/app_switch.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/static_gif_bundle.dart';

class _ViewModel implements ISettingsViewModel {
  _ViewModel(SettingsState settings)
    : settingsState = FakeStateStreamable(settings);

  final toggles = <bool>[];

  @override
  final StateStreamable<SettingsState> settingsState;

  @override
  final StateStreamable<AttemptHistoryState> attemptHistoryState =
      const FakeStateStreamable(AttemptHistoryState.loading());

  @override
  void onLanguageChanged(AppLanguage language) {}

  @override
  void onSystemColorsChanged({required bool isEnabled}) =>
      toggles.add(isEnabled);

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

Future<_ViewModel> _pump(
  WidgetTester tester, {
  required bool useSystemColors,
  Color? systemAccent,
}) async {
  final viewModel = _ViewModel(
    SettingsState(
      settings: SettingsDto(useSystemColors: useSystemColors),
      systemAccent: systemAccent,
    ),
  );
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      locale: const Locale('ru', 'RU'),
      supportedLocales: const [Locale('ru', 'RU')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(400, 2400),
          disableAnimations: true,
        ),
        child: TickerMode(
          enabled: false,
          child: withStaticGifs(SettingsView(viewModel: viewModel)),
        ),
      ),
    ),
  );
  await tester.pump();

  return viewModel;
}

void main() {
  testWidgets('без системных цветов переключателя нет, слайдер акцента на '
      'месте', (tester) async {
    // Настройка могла остаться включённой с другого устройства.
    await _pump(tester, useSystemColors: true);

    expect(find.byType(AppSwitch), findsNothing);
    expect(find.text('Цвета системы'), findsNothing);
    expect(find.byType(HueSlider), findsOneWidget);
  });

  testWidgets('система отдаёт цвета — переключатель стоит между стилем и '
      'акцентным цветом', (tester) async {
    final viewModel = await _pump(
      tester,
      useSystemColors: false,
      systemAccent: const Color(0xFF2E7D32),
    );

    final style = tester.getCenter(find.text('Стиль')).dy;
    final toggle = tester.getCenter(find.text('Цвета системы')).dy;
    final accent = tester.getCenter(find.text('Акцентный цвет')).dy;
    expect(style, lessThan(toggle));
    expect(toggle, lessThan(accent));

    await tester.tap(find.byType(AppSwitch));
    expect(viewModel.toggles, [true]);
  });

  testWidgets('с цветами системы слайдер акцента свёрнут', (tester) async {
    await _pump(
      tester,
      useSystemColors: true,
      systemAccent: const Color(0xFF2E7D32),
    );

    expect(find.byType(AppSwitch), findsOneWidget);
    expect(find.byType(HueSlider), findsNothing);
    expect(find.text('Акцентный цвет'), findsNothing);
  });
}
