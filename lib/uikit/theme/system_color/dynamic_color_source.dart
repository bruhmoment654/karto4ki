import 'dart:ui' show Color;

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:quizzerg/uikit/theme/system_color/i_system_color_source.dart';

/// Системный акцент через пакет `dynamic_color`.
///
/// Из системной палитры берётся только seed — тон 40 основного акцента.
/// Готовую `ColorScheme` пакета приложение не использует: палитру строит
/// тот же конвейер, что и от акцента из настроек (`AppPalette`), поэтому
/// стили «Монохром» и AMOLED, яркие акцентные контейнеры и `AppColors`
/// ведут себя одинаково.
class DynamicColorSource implements ISystemColorSource {
  /// Тон, в котором `primary` светлой схемы совпадает с акцентом системы.
  static const _seedTone = 40;

  const DynamicColorSource();

  @override
  Future<Color?> loadAccent() async {
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (palette == null) return null;

      return Color(palette.primary.get(_seedTone));
    } on MissingPluginException {
      // Платформа без плагина (тесты, десктоп) — системных цветов нет.
      return null;
    }
  }
}
