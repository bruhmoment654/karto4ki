import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart'
    show M3EIconButton, M3EIconButtonVariant, M3EIconButtonWidth;
import 'package:quizzerg/uikit/m3e/m3e_scope.dart';
import 'package:quizzerg/uikit/motion/app_animated_size.dart';
import 'package:quizzerg/uikit/motion/app_animated_switcher.dart';

/// Обычное действие шапки: иконка-кнопка ступени S без контейнера —
/// 40×40, иконка 24.
class AppHeaderIconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const AppHeaderIconAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return M3EScope(
      child: M3EIconButton(
        icon: Icon(icon),
        // Ступень по умолчанию — S: контейнер 40, иконка 24.
        variant: M3EIconButtonVariant.standard,
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}

/// Действия шапки экрана с режимом редактирования.
///
/// В обычном режиме показывает [idle] — действия экрана. В режиме
/// редактирования их сменяет одно действие «Готово»: единственный залитый
/// элемент шапки, той же высоты, что обычные кнопки, но шире (52×40) —
/// выделен заливкой и формой, а не размером иконки.
///
/// Смена анимирована: содержимое сменяется на месте, ширина доезжает до
/// нового значения. При отключённых анимациях смена мгновенная.
class AppHeaderModeAction extends StatelessWidget {
  final bool isEditing;

  /// Действия обычного режима. В режиме редактирования скрыты.
  final Widget idle;

  final String doneTooltip;
  final VoidCallback onDonePressed;

  /// Ключ кнопки «Готово» — для тестов.
  final Key? doneKey;

  const AppHeaderModeAction({
    required this.isEditing,
    required this.idle,
    required this.doneTooltip,
    required this.onDonePressed,
    this.doneKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AppAnimatedSize(
      alignment: Alignment.centerRight,
      child: AppAnimatedSwitcher(
        alignment: Alignment.centerRight,
        child: isEditing
            ? M3EScope(
                key: const ValueKey('header_mode_done'),
                child: M3EIconButton(
                  key: doneKey,
                  icon: const Icon(Icons.check_rounded),
                  // Залитая ступень S — вид и размер по умолчанию; шире
                  // обычной: 52×40.
                  width: M3EIconButtonWidth.wide,
                  tooltip: doneTooltip,
                  onPressed: onDonePressed,
                ),
              )
            : KeyedSubtree(
                key: const ValueKey('header_mode_idle'),
                child: idle,
              ),
      ),
    );
  }
}
