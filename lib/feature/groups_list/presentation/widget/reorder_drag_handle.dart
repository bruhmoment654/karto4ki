import 'package:flutter/material.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';

/// Ручка перетаскивания карточки в режиме ручного порядка.
///
/// Работает внутри `SliverReorderableList`: перетаскивание начинается сразу
/// по нажатию на ручку, без долгого нажатия. Цвет иконки берётся из
/// `IconTheme` карточки.
class ReorderDragHandle extends StatelessWidget {
  static const _size = 48.0;
  static const _liftScale = 0.03;

  /// Позиция карточки в списке.
  final int index;

  const ReorderDragHandle({required this.index, super.key});

  /// Порядок [ids] после переноса элемента с [oldIndex] на [newIndex].
  ///
  /// [newIndex] — в координатах `onReorderItem`: позиция элемента в итоговом
  /// списке.
  static List<String> movedIds(List<String> ids, int oldIndex, int newIndex) {
    final result = [...ids];
    final moved = result.removeAt(oldIndex);
    result.insert(newIndex, moved);

    return result;
  }

  /// Поднятая карточка чуть увеличивается — видно, что её держат.
  static Widget proxyDecorator(
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.scale(
        scale: AppMotion.reduced(context)
            ? 1
            : 1 + _liftScale * AppMotion.emphasized.transform(animation.value),
        child: child,
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableDragStartListener(
      index: index,
      child: Semantics(
        label: context.l10n.commonReorderHandle,
        child: const SizedBox.square(
          dimension: _size,
          child: Icon(Icons.drag_indicator_rounded),
        ),
      ),
    );
  }
}
