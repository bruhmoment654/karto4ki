/// Ручной порядок элементов списка.
abstract final class ManualOrder {
  /// Расставляет [items] в порядке [orderedIds].
  ///
  /// Элементы, которых в [orderedIds] нет, идут в конец в прежнем порядке;
  /// id без элемента пропускаются. Так черновой порядок переживает
  /// перезагрузку списка: появившиеся элементы встают в конец, пропавшие
  /// исчезают.
  static List<T> apply<T>(
    List<T> items,
    List<String> orderedIds,
    String Function(T item) idOf,
  ) {
    final byId = {for (final item in items) idOf(item): item};
    final ordered = <T>[];
    for (final id in orderedIds) {
      final item = byId.remove(id);
      if (item != null) ordered.add(item);
    }

    return [...ordered, ...byId.values];
  }
}
