import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart'
    show M3EIconButton, M3EIconButtonSize, M3EIconButtonVariant;
import 'package:quizzerg/uikit/m3e/m3e_scope.dart';

export 'package:material_3_expressive/material_3_expressive.dart'
    show M3EIconButtonSize, M3EIconButtonVariant;

/// Иконка-кнопка M3 Expressive с заливкой или другой ступенью.
///
/// Занимает область нажатия своей ступени. Размер задан явно: кнопка
/// пакета построена на `LayoutBuilder` и не отдаёт intrinsic-размеры,
/// без него `AlertDialog` падает на измерении содержимого.
///
/// Вариант `outlined` не используй: обводок в дизайн-системе нет.
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final M3EIconButtonVariant variant;
  final M3EIconButtonSize size;

  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = M3EIconButtonVariant.tonal,
    this.size = M3EIconButtonSize.sm,
    super.key,
  });

  /// Область нажатия ступени: XS и S — 48, дальше — размер контейнера.
  double get _hitSize => switch (size) {
    M3EIconButtonSize.xs || M3EIconButtonSize.sm => 48,
    M3EIconButtonSize.md => 56,
    M3EIconButtonSize.lg => 96,
    M3EIconButtonSize.xl => 136,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _hitSize,
      child: M3EScope(
        child: M3EIconButton(
          icon: Icon(icon),
          variant: variant,
          size: size,
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
