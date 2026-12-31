import 'package:flutter/material.dart';

import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/progress/app_wavy_circular_progress.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';

enum Karto4kiButtonVariant {
  primary,
  secondary,
  accent,
  ghost,

  /// Обводок в дизайн-системе нет: рисуется как [secondary].
  @Deprecated('Обводок нет — используй secondary или ghost')
  outline,
  destructive,
  success,
}

/// Кнопка дизайн-системы на каноничных M3-кнопках (pill-форма).
///
/// - primary → [FilledButton]
/// - secondary → [FilledButton.tonal]
/// - ghost → [TextButton]
/// - accent/destructive/success → Filled с tertiary/error/success-контейнером
class Karto4kiButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isExpanded;
  final IconData? icon;
  final Karto4kiButtonVariant variant;

  const Karto4kiButton({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isExpanded = false,
    this.icon,
    this.variant = Karto4kiButtonVariant.primary,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = _ButtonContent(label: label, isLoading: isLoading);
    final iconWidget = icon != null ? Icon(icon) : null;

    final button = _build(context, effectiveOnPressed, child, iconWidget);

    if (!isExpanded) return button;

    return SizedBox(width: double.infinity, child: button);
  }

  Widget _build(
    BuildContext context,
    VoidCallback? onPressed,
    Widget child,
    Widget? iconWidget,
  ) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);

    switch (variant) {
      case Karto4kiButtonVariant.primary:
        return iconWidget == null
            ? AppFilledButton(onPressed: onPressed, child: child)
            : AppFilledButton.icon(
                onPressed: onPressed,
                icon: iconWidget,
                label: child,
              );
      case Karto4kiButtonVariant.secondary:
      // ignore: deprecated_member_use_from_same_package
      case Karto4kiButtonVariant.outline:
        return iconWidget == null
            ? AppFilledButton.tonal(onPressed: onPressed, child: child)
            : AppFilledButton.tonalIcon(
                onPressed: onPressed,
                icon: iconWidget,
                label: child,
              );
      case Karto4kiButtonVariant.ghost:
        return iconWidget == null
            ? AppTextButton(onPressed: onPressed, child: child)
            : AppTextButton.icon(
                onPressed: onPressed,
                icon: iconWidget,
                label: child,
              );
      case Karto4kiButtonVariant.accent:
        return _filledColored(
          onPressed,
          child,
          iconWidget,
          background: cs.tertiaryContainer,
          foreground: cs.onTertiaryContainer,
        );
      case Karto4kiButtonVariant.destructive:
        return _filledColored(
          onPressed,
          child,
          iconWidget,
          background: cs.errorContainer,
          foreground: cs.onErrorContainer,
        );
      case Karto4kiButtonVariant.success:
        return _filledColored(
          onPressed,
          child,
          iconWidget,
          background: colors.success,
          foreground: colors.onSuccess,
        );
    }
  }

  Widget _filledColored(
    VoidCallback? onPressed,
    Widget child,
    Widget? iconWidget, {
    required Color background,
    required Color foreground,
  }) {
    final style = FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
    );
    return iconWidget == null
        ? AppFilledButton(onPressed: onPressed, style: style, child: child)
        : AppFilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: iconWidget,
            label: child,
          );
  }
}

class _ButtonContent extends StatelessWidget {
  final String label;
  final bool isLoading;

  const _ButtonContent({
    required this.label,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppWavyCircularProgress(
          size: 20,
          // Цвет подписи кнопки в её текущем состоянии.
          color: DefaultTextStyle.of(context).style.color ??
              Theme.of(context).colorScheme.onSurface,
          trackColor: Colors.transparent,
        ),
        const Width(8),
        Text(label),
      ],
    );
  }
}
