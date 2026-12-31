import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/settings/domain/bloc/settings_bloc.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/app_theme_scope.dart';

const _system = Color(0xFF2E7D32);
const _hue = 200.0;

SettingsState _state({required bool useSystemColors, Color? systemAccent}) =>
    SettingsState(
      settings: SettingsDto(
        accentColorHue: _hue,
        useSystemColors: useSystemColors,
      ),
      systemAccent: systemAccent,
    );

void main() {
  group('seed темы', () {
    test('цвета системы включены и доступны — seed из системы', () {
      final seed = AppThemeScope.seedOf(
        _state(useSystemColors: true, systemAccent: _system),
      );

      expect(seed, _system);
    });

    test('настройка выключена — seed из оттенка пользователя', () {
      final seed = AppThemeScope.seedOf(
        _state(useSystemColors: false, systemAccent: _system),
      );

      expect(seed, AppTheme.seedColorFromHue(_hue));
    });

    test('система цветов не отдаёт — seed из оттенка пользователя', () {
      final seed = AppThemeScope.seedOf(_state(useSystemColors: true));

      expect(seed, AppTheme.seedColorFromHue(_hue));
    });
  });

  // Системный seed идёт тем же конвейером палитры, что и пользовательский:
  // при одном и том же цвете темы совпадают целиком, включая яркие акцентные
  // контейнеры тёмной темы и цвета сверх ролей.
  for (final style in AppColorStyle.values) {
    for (final brightness in Brightness.values) {
      test('палитра от системного seed равна палитре от того же '
          'пользовательского: ${style.name}, ${brightness.name}', () {
        final palette = AppThemeScope.paletteOf(style);
        final fromSystem = AppThemeScopeData(
          seedColor: AppThemeScope.seedOf(
            _state(useSystemColors: true, systemAccent: _system),
          ),
          palette: palette,
        );
        final systemTheme = brightness == Brightness.dark
            ? fromSystem.darkTheme
            : fromSystem.lightTheme;
        final userTheme = AppTheme.fromPalette(
          palette,
          brightness: brightness,
          accent: _system,
        );

        expect(systemTheme.colorScheme, userTheme.colorScheme);
        expect(systemTheme.appColors, userTheme.appColors);
      });
    }
  }

  test('монохром с цветами системы остаётся серым, акцент — системный', () {
    final theme = AppTheme.fromPalette(
      AppThemeScope.paletteOf(AppColorStyle.monochrome),
      brightness: Brightness.dark,
      accent: _system,
    );
    final container = HSLColor.fromColor(theme.colorScheme.primaryContainer);
    final hero = HSLColor.fromColor(theme.appColors.heroContainer);

    expect(container.saturation, lessThan(0.05));
    // Зелёный seed — зелёная шапка деталки.
    expect(hero.hue, inInclusiveRange(90, 170));
  });
}
