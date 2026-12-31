import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/amoled_palette.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

/// Golden компонента в пяти темах: цветная тёмная (тема конфигурации
/// тестов) и светлая, монохром светлый и тёмный, AMOLED.
///
/// Снимки называются `<name>_dark`, `_light`, `_monochrome_light`,
/// `_monochrome_dark`, `_amoled`. Содержимое стоит на `surface` и в
/// reduced-motion: зацикленные анимации не дают `pumpAndSettle` завершиться.
/// Высота снимка — по содержимому.
void paletteGoldens(String name, WidgetBuilder builder) {
  final themes = <String, ThemeData?>{
    'dark': null,
    'light': AppTheme.light(),
    'monochrome_light': AppTheme.light(palette: const MonochromePalette()),
    'monochrome_dark': AppTheme.dark(palette: const MonochromePalette()),
    'amoled': AppTheme.dark(palette: const AmoledPalette()),
  };

  for (final MapEntry(key: suffix, value: theme) in themes.entries) {
    Zoloto.zolotoTest(
      '${name}_$suffix',
      widgetBuilder: (context, tester, testCase) {
        final content = MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Builder(
            builder: (context) => Material(
              color: Theme.of(context).colorScheme.surface,
              // Высота «по содержимому» считается по первой прокрутке
              // в дереве — эта стоит раньше прокруток самого компонента.
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: builder(context),
              ),
            ),
          ),
        );

        return theme == null ? content : Theme(data: theme, child: content);
      },
      testHeight: const TestHeight$BasedOnContent(),
    );
  }
}
