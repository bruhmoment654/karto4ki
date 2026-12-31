import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/core/feature/core/entity/request_operation.dart';
import 'package:quizzerg/core/feature/core/entity/result.dart';
import 'package:quizzerg/feature/developer/domain/bloc/debug_bloc.dart';
import 'package:quizzerg/feature/developer/domain/repository/i_debug_repository.dart';
import 'package:quizzerg/feature/experiments/data/repository/experiments_repository.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiments.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/persistence/settings/i_settings_storage.dart';

class _DebugRepository implements IDebugRepository {
  @override
  String get baseUrl => 'https://example.test';

  @override
  String? getProxyUrl() => null;

  @override
  RequestOperation<void> saveProxyUrl(String? proxyUrl) async =>
      const Result.ok(null);
}

class _SettingsStorage implements ISettingsStorage {
  final _notifier = ValueNotifier(const SettingsDto());

  @override
  SettingsDto get() => _notifier.value;

  @override
  ValueListenable<SettingsDto> get listenable => _notifier;

  @override
  void save(SettingsDto dto) => _notifier.value = dto;
}

void main() {
  const experiment = Experiments.testDetailTitleFont;

  test('выбор варианта сохраняется и попадает в состояние экрана', () async {
    final storage = _SettingsStorage();
    final experiments = ExperimentsRepository(settingsStorage: storage);
    final bloc = DebugBloc(
      repository: _DebugRepository(),
      experimentsRepository: experiments,
    );
    addTearDown(bloc.close);

    expect(
      bloc.state.experimentVariants[experiment.key],
      TestDetailTitleFont.tall,
    );

    bloc.add(
      const DebugEvent.experimentVariantSelected(
        experiment: experiment,
        variant: TestDetailTitleFont.current,
      ),
    );
    await pumpEventQueue();

    expect(
      bloc.state.experimentVariants[experiment.key],
      TestDetailTitleFont.current,
    );
    expect(storage.get().experiments, {experiment.key: 'current'});
    expect(experiments.variantOf(experiment), TestDetailTitleFont.current);
  });
}
