import 'package:flutter/material.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/app_theme_scope.dart';

/// Выбор стиля палитры: карточки с мини-превью в ряд.
///
/// Превью строится из тёмной палитры самого стиля с текущим акцентом, так
/// что новый стиль получает превью без доработок.
class ColorStylePicker extends StatelessWidget {
  final AppColorStyle value;

  /// Seed-цвет из слайдера акцента.
  final Color accent;
  final ValueChanged<AppColorStyle> onChanged;

  const ColorStylePicker({
    required this.value,
    required this.accent,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final style in AppColorStyle.values) ...[
          if (style != AppColorStyle.values.first) const Width(8),
          Expanded(
            child: _ColorStyleOption(
              style: style,
              // Схема по seed дорогая, а карточка пересобирается в каждом
              // кадре анимации смены темы. Здесь — только при смене
              // настроек.
              previewScheme: AppThemeScope.paletteOf(
                style,
              ).colorScheme(brightness: Brightness.dark, accent: accent),
              isSelected: style == value,
              onTap: () => onChanged(style),
            ),
          ),
        ],
      ],
    );
  }
}

class _ColorStyleOption extends StatelessWidget {
  /// Отступ плитки: радиус превью = радиус плитки − отступ.
  static const _padding = 8.0;

  final AppColorStyle style;

  /// Тёмная палитра стиля с текущим акцентом.
  final ColorScheme previewScheme;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorStyleOption({
    required this.style,
    required this.previewScheme,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.fast;

    // Выбор без обводки: тон плитки и залитая галочка на превью. Одного
    // тона мало — в светлом монохроме тона плиток почти совпадают.
    return Semantics(
      selected: isSelected,
      button: true,
      child: ShapePressable.builder(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimens.radius16),
        builder: (context, borderRadius) => AnimatedContainer(
          duration: duration,
          curve: AppMotion.emphasized,
          padding: const EdgeInsets.all(_padding),
          decoration: BoxDecoration(
            color: isSelected ? cs.secondaryContainer : cs.surfaceContainerHigh,
            borderRadius: borderRadius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  _ColorStylePreview(scheme: previewScheme),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: AnimatedScale(
                      scale: isSelected ? 1 : 0,
                      duration: duration,
                      curve: AppMotion.emphasized,
                      child: ShapePlate(
                        kind: ShapePlateKind.circle,
                        size: 20,
                        color: cs.primary,
                        child: Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: cs.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Height(8),
              // На узком экране подпись не влезает в треть карточки —
              // ужимаем, а не переносим посреди слова.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  style: (theme.textTheme.labelLarge ?? const TextStyle())
                      .copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? cs.onSecondaryContainer
                            : cs.onSurface,
                      ),
                  child: Text(_labelOf(context, style), maxLines: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _labelOf(BuildContext context, AppColorStyle style) {
    final l10n = context.l10n;

    return switch (style) {
      AppColorStyle.colorful => l10n.settingsStyleColorful,
      AppColorStyle.monochrome => l10n.settingsStyleMonochrome,
      AppColorStyle.amoled => l10n.settingsStyleAmoled,
    };
  }
}

/// Мини-экран стиля: фон, три полосы из пула карточек групп и точка акцента.
class _ColorStylePreview extends StatelessWidget {
  static const _height = 72.0;
  static const _dotSize = 16.0;

  final ColorScheme scheme;

  const _ColorStylePreview({required this.scheme});

  @override
  Widget build(BuildContext context) {
    final pool = scheme.groupCardPool;

    return Container(
      height: _height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        // Радиус плитки минус её отступ. Край чёрного превью AMOLED
        // даёт тон самой плитки.
        borderRadius: BorderRadius.circular(AppDimens.radius8),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < pool.length; i++) ...[
                if (i > 0) const Height(4),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: pool[i].$1,
                      borderRadius: BorderRadius.circular(AppDimens.radius4),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(AppDimens.radius4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
