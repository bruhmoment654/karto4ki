import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quizzerg/feature/groups_list/presentation/widget/reorder_drag_handle.dart';
import 'package:quizzerg/uikit/motion/staggered_appear.dart';

/// Место карточки в [ReorderableCardsSliver].
class ReorderableCardSlot {
  /// Текущая позиция в списке.
  final int index;

  /// Позиция, которую карточка занимала при входе в режим перетаскивания;
  /// вне режима совпадает с [index]. От неё считается всё, что не должно
  /// скакать, пока пользователь расставляет порядок, — например, цвет.
  final int stableIndex;

  /// Ручка перетаскивания; `null` вне режима.
  final Widget? dragHandle;

  const ReorderableCardSlot({
    required this.index,
    required this.stableIndex,
    required this.dragHandle,
  });
}

/// Список карточек с ручным порядком.
///
/// Список один в обоих режимах: смена виджета пересоздала бы карточки и
/// заново проиграла их появление. Вне режима ручек нет, поэтому
/// перетаскивание не начинается.
///
/// При захвате `SliverReorderableList` убирает карточку из списка и строит её
/// заново в оверлее. Без общего ключа это новый элемент с новым состоянием:
/// появление проигрывается ещё раз, и карточка мерцает. Поэтому содержимое
/// каждой карточки держит [GlobalKey] — при захвате и отпускании переезжает
/// тот же элемент.
class ReorderableCardsSliver extends StatefulWidget {
  /// Id карточек в порядке показа.
  final List<String> ids;
  final bool isReordering;

  /// Зазор между карточками.
  final double spacing;
  final Widget Function(BuildContext context, ReorderableCardSlot slot)
  itemBuilder;

  /// Карточку перенесли: новый порядок id.
  final ValueChanged<List<String>> onReordered;

  const ReorderableCardsSliver({
    required this.ids,
    required this.isReordering,
    required this.spacing,
    required this.itemBuilder,
    required this.onReordered,
    super.key,
  });

  @override
  State<ReorderableCardsSliver> createState() => _ReorderableCardsSliverState();
}

class _ReorderableCardsSliverState extends State<ReorderableCardsSliver> {
  final _contentKeys = <String, GlobalKey>{};

  /// Позиции карточек на момент входа в режим перетаскивания.
  Map<String, int>? _stableIndexById;

  @override
  void initState() {
    super.initState();
    if (widget.isReordering) _stableIndexById = _indexById();
  }

  @override
  void didUpdateWidget(ReorderableCardsSliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isReordering && !oldWidget.isReordering) {
      _stableIndexById = _indexById();
    } else if (!widget.isReordering) {
      _stableIndexById = null;
    }
    _contentKeys.removeWhere((id, _) => !widget.ids.contains(id));
  }

  Map<String, int> _indexById() => {
    for (final (index, id) in widget.ids.indexed) id: index,
  };

  @override
  Widget build(BuildContext context) {
    final ids = widget.ids;

    return SliverReorderableList(
      itemCount: ids.length,
      proxyDecorator: ReorderDragHandle.proxyDecorator,
      onReorderStart: (_) => HapticFeedback.mediumImpact(),
      onReorderItem: (oldIndex, newIndex) => widget.onReordered(
        ReorderDragHandle.movedIds(ids, oldIndex, newIndex),
      ),
      itemBuilder: (context, index) {
        final id = ids[index];

        return Padding(
          key: ValueKey(id),
          padding: EdgeInsets.only(
            bottom: index == ids.length - 1 ? 0 : widget.spacing,
          ),
          child: KeyedSubtree(
            key: _contentKeys.putIfAbsent(id, GlobalKey.new),
            child: StaggeredAppear(
              position: index,
              child: widget.itemBuilder(
                context,
                ReorderableCardSlot(
                  index: index,
                  stableIndex: _stableIndexById?[id] ?? index,
                  dragHandle: widget.isReordering
                      ? ReorderDragHandle(index: index)
                      : null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
