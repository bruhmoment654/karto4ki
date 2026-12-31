import 'package:flutter/foundation.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiment.dart';

/// Выбранные варианты экспериментов интерфейса. Один на приложение: выбор
/// сразу доходит до открытых экранов и переживает перезапуск.
abstract interface class IExperimentsRepository {
  /// Выбранный вариант [experiment]; без выбора — вариант по умолчанию.
  V variantOf<V extends ExperimentVariant>(Experiment<V> experiment);

  /// Выбранный вариант [experiment], за сменой которого можно следить.
  ValueListenable<V> watch<V extends ExperimentVariant>(
    Experiment<V> experiment,
  );

  /// Выбрать [variant] для [experiment].
  void select<V extends ExperimentVariant>(Experiment<V> experiment, V variant);
}
