/// Вариант эксперимента. Варианты одного эксперимента — enum: его `values`
/// всегда полный, а `switch` по нему не даёт пропустить вариант.
abstract interface class ExperimentVariant {
  /// Ключ варианта: под ним выбор сохраняется на устройстве.
  String get key;

  /// Подпись варианта на экране разработчика.
  String get label;
}

/// Локальный эксперимент интерфейса: несколько вариантов одного места
/// экрана, между которыми переключаются на экране разработчика.
///
/// Тип варианта [V] — enum эксперимента, поэтому место применения получает
/// не строку, а значение, по которому `switch` исчерпывающий.
final class Experiment<V extends ExperimentVariant> {
  /// Ключ эксперимента: под ним выбор сохраняется на устройстве.
  final String key;

  /// Название на экране разработчика.
  final String title;

  /// Что именно сравнивается — одна строка под названием.
  final String description;

  /// Все варианты — `values` enum эксперимента.
  final List<V> variants;

  /// Вариант, пока на экране разработчика ничего не выбрано.
  final V defaultVariant;

  const Experiment({
    required this.key,
    required this.title,
    required this.description,
    required this.variants,
    required this.defaultVariant,
  });

  /// Вариант по сохранённому ключу. Неизвестный ключ (вариант удалили) и
  /// отсутствие выбора дают [defaultVariant].
  V variantByKey(String? variantKey) {
    for (final variant in variants) {
      if (variant.key == variantKey) return variant;
    }

    return defaultVariant;
  }
}
