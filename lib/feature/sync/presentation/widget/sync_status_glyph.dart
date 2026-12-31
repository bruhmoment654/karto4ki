import 'package:flutter/material.dart';

import 'package:quizzerg/feature/sync/presentation/sync_status_visual.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/motion/app_animated_switcher.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/progress/app_loading_indicator.dart';

/// Иконка статуса на тональной подложке.
///
/// Общая для карточки профиля и заголовка диалога. Индикатор в шапке —
/// кнопка, он берёт отсюда только тон ([toneOf]) и глиф
/// ([SyncStatusGlyphIcon]).
class SyncStatusGlyph extends StatelessWidget {
  final SyncStatusVisual visual;
  final double size;
  final BorderRadius? borderRadius;

  /// Тональный фон под глифом.
  ///
  /// Нейтральный — верхний тон шкалы: плашка стоит и на карточке
  /// (`surfaceContainer`), и на диалоге (`surfaceContainerHigh`) и не должна
  /// с ними сливаться.
  static Color toneOf(SyncStatusVisual visual, ColorScheme colorScheme) =>
      visual.isNeutral
          ? colorScheme.surfaceContainerHighest
          : visual.color.withValues(alpha: 0.16);

  /// `false` — вместо спиннера статичная иконка состояния: загрузку на этом
  /// экране показывает что-то другое.
  final bool isSpinnerAllowed;

  const SyncStatusGlyph({
    required this.visual,
    this.size = 48,
    this.borderRadius,
    this.isSpinnerAllowed = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // При смене статуса тон подложки перетекает, глиф сменяется свитчером.
    return AnimatedContainer(
      duration: AppMotion.reduced(context)
          ? Duration.zero
          : AppAnimatedSwitcher.duration,
      curve: AppMotion.emphasized,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: toneOf(visual, colorScheme),
        borderRadius: borderRadius ?? BorderRadius.circular(AppDimens.radius12),
      ),
      alignment: Alignment.center,
      child: SyncStatusGlyphIcon(
        visual: visual,
        size: size * 0.54,
        isSpinnerAllowed: isSpinnerAllowed,
      ),
    );
  }
}

/// Глиф статуса без подложки: иконка либо спиннер, смена — свитчером.
class SyncStatusGlyphIcon extends StatelessWidget {
  /// Морфящийся полигон визуально легче глифа — по дизайну он чуть крупнее.
  static const _spinnerScale = 1.08;

  final SyncStatusVisual visual;

  /// Размер иконки.
  final double size;

  /// `false` — вместо спиннера статичная иконка состояния.
  final bool isSpinnerAllowed;

  const SyncStatusGlyphIcon({
    required this.visual,
    this.size = 24,
    this.isSpinnerAllowed = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AppAnimatedSwitcher(
      child: visual.isSpinner && isSpinnerAllowed
          ? AppLoadingIndicator(
              key: const ValueKey('sync_spinner'),
              size: size * _spinnerScale,
              color: visual.color,
            )
          : Icon(
              visual.icon,
              key: ValueKey((visual.icon, visual.color)),
              size: size,
              color: visual.color,
            ),
    );
  }
}
