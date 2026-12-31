import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/experiments/data/repository/experiments_repository.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiments.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/persistence/settings/settings_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const experiment = Experiments.testDetailTitleFont;

  late SharedPreferences prefs;
  late SettingsStorage storage;
  late ExperimentsRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    storage = SettingsStorage(prefs);
    repository = ExperimentsRepository(settingsStorage: storage);
  });

  test('без выбора действует вариант по умолчанию', () {
    expect(repository.variantOf(experiment), TestDetailTitleFont.tall);
    expect(repository.watch(experiment).value, TestDetailTitleFont.tall);
  });

  test('выбор переживает перезапуск', () {
    repository.select(experiment, TestDetailTitleFont.current);

    // Новое хранилище поверх тех же SharedPreferences — как после запуска.
    final restarted = ExperimentsRepository(
      settingsStorage: SettingsStorage(prefs),
    );

    expect(restarted.variantOf(experiment), TestDetailTitleFont.current);
  });

  test('смена варианта сразу доходит до подписчика', () {
    final variant = repository.watch(experiment);
    final seen = <TestDetailTitleFont>[];
    void listener() => seen.add(variant.value);
    variant.addListener(listener);

    repository
      ..select(experiment, TestDetailTitleFont.current)
      ..select(experiment, TestDetailTitleFont.tall);
    variant.removeListener(listener);
    repository.select(experiment, TestDetailTitleFont.current);

    expect(seen, [TestDetailTitleFont.current, TestDetailTitleFont.tall]);
  });

  test('выбор не затирает остальные настройки и наоборот', () {
    storage.save(storage.get().copyWith(mixupMax: 9));
    repository.select(experiment, TestDetailTitleFont.current);
    storage.save(storage.get().copyWith(mixupMin: 2));

    expect(storage.get().mixupMax, 9);
    expect(repository.variantOf(experiment), TestDetailTitleFont.current);
  });

  test('неизвестный сохранённый вариант читается как вариант по умолчанию', () {
    storage.save(
      const SettingsDto(experiments: {'testDetailTitleFont': 'removed'}),
    );

    expect(repository.variantOf(experiment), TestDetailTitleFont.tall);
  });

  test('настройки, сохранённые до появления экспериментов, читаются', () async {
    SharedPreferences.setMockInitialValues({'app_settings': '{"mixupMax":7}'});
    final oldPrefs = await SharedPreferences.getInstance();
    final oldStorage = SettingsStorage(oldPrefs);

    expect(oldStorage.get().experiments, isEmpty);
    expect(oldStorage.get().mixupMax, 7);
  });

  test('ключи экспериментов и вариантов в реестре не повторяются', () {
    final keys = [for (final item in Experiments.all) item.key];
    expect(keys.toSet().length, keys.length);

    for (final item in Experiments.all) {
      final variantKeys = [for (final variant in item.variants) variant.key];
      expect(variantKeys.toSet().length, variantKeys.length);
      expect(item.variants, contains(item.defaultVariant));
    }
  });
}
