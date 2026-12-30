import 'package:flutter/material.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/motion/app_animated_switcher.dart';

/// Кнопка шапки, которую в режиме перетаскивания сменяет галочка «принять».
///
/// Это одна и та же стандартная icon button: меняются только иконка,
/// подсказка и действие, поэтому галочка того же размера, что и кнопка,
/// которую она заменяет.
class ReorderToggleButton extends StatelessWidget {
  /// Ключ кнопки в состоянии «принять» — для тестов.
  static const doneKey = ValueKey('reorder_done');

  final bool isReordering;

  /// Иконка и подсказка кнопки вне режима перетаскивания.
  final IconData reorderIcon;
  final String reorderTooltip;
  final VoidCallback onReorderPressed;
  final VoidCallback onDonePressed;

  const ReorderToggleButton({
    required this.isReordering,
    required this.reorderIcon,
    required this.reorderTooltip,
    required this.onReorderPressed,
    required this.onDonePressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: isReordering ? onDonePressed : onReorderPressed,
      tooltip: isReordering ? context.l10n.commonReorderDone : reorderTooltip,
      icon: AppAnimatedSwitcher(
        child: isReordering
            ? Icon(
                Icons.check_rounded,
                key: doneKey,
                color: Theme.of(context).colorScheme.primary,
              )
            : Icon(reorderIcon, key: const ValueKey('reorder_idle')),
      ),
    );
  }
}
