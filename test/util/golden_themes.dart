import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';

/// Палитры для golden сверх тёмной цветной из `flutter_test_config.dart`.
abstract final class GoldenThemes {
  static ThemeData get light => AppTheme.light();

  static ThemeData get lightMonochrome =>
      AppTheme.light(palette: const MonochromePalette());

  static ThemeData get darkMonochrome =>
      AppTheme.dark(palette: const MonochromePalette());
}

/// Перекрашивает [child] в [theme] вместе с фоном экрана и цветом текста
/// по умолчанию: одного `Theme` мало, фон и `DefaultTextStyle` остались бы
/// от тёмной темы теста.
Widget goldenThemed(ThemeData theme, Widget child) => Theme(
  data: theme,
  child: Material(color: theme.colorScheme.surface, child: child),
);
