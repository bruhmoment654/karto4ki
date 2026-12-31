import 'package:flutter/foundation.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiment.dart';
import 'package:quizzerg/feature/experiments/domain/repository/i_experiments_repository.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/persistence/settings/i_settings_storage.dart';

/// [IExperimentsRepository] поверх хранилища настроек: выбор лежит в
/// [SettingsDto.experiments], о смене сообщает само хранилище.
final class ExperimentsRepository implements IExperimentsRepository {
  final ISettingsStorage _settingsStorage;

  const ExperimentsRepository({required ISettingsStorage settingsStorage})
    : _settingsStorage = settingsStorage;

  @override
  V variantOf<V extends ExperimentVariant>(Experiment<V> experiment) =>
      experiment.variantByKey(_settingsStorage.get().experiments[experiment.key]);

  @override
  ValueListenable<V> watch<V extends ExperimentVariant>(
    Experiment<V> experiment,
  ) => _VariantListenable(_settingsStorage.listenable, experiment);

  @override
  void select<V extends ExperimentVariant>(Experiment<V> experiment, V variant) {
    // Поверх актуального снимка: настройки правят и другие BLoC'и.
    final settings = _settingsStorage.get();
    _settingsStorage.save(
      settings.copyWith(
        experiments: {...settings.experiments, experiment.key: variant.key},
      ),
    );
  }
}

/// Вариант одного эксперимента как срез настроек. Своих подписчиков не
/// держит — закрывать нечего.
final class _VariantListenable<V extends ExperimentVariant>
    implements ValueListenable<V> {
  final ValueListenable<SettingsDto> _settings;
  final Experiment<V> _experiment;

  const _VariantListenable(this._settings, this._experiment);

  @override
  V get value =>
      _experiment.variantByKey(_settings.value.experiments[_experiment.key]);

  @override
  void addListener(VoidCallback listener) => _settings.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _settings.removeListener(listener);
}
