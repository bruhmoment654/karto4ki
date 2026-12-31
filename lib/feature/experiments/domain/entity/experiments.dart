import 'package:quizzerg/feature/experiments/domain/entity/experiment.dart';

/// Реестр экспериментов интерфейса.
///
/// Новый эксперимент — enum вариантов, константа здесь и строка в [all]:
/// хранение выбора и раздел на экране разработчика подхватят его сами.
abstract final class Experiments {
  /// Шрифт названия теста в шапке деталки теста.
  static const testDetailTitleFont = Experiment<TestDetailTitleFont>(
    key: 'testDetailTitleFont',
    title: 'Заголовок деталки теста',
    description: 'Шрифт названия в шапке. Высота шапки одинаковая.',
    variants: TestDetailTitleFont.values,
    defaultVariant: TestDetailTitleFont.current,
  );

  /// Все эксперименты — в порядке показа на экране разработчика.
  static const all = <Experiment<ExperimentVariant>>[testDetailTitleFont];
}

/// Варианты эксперимента [Experiments.testDetailTitleFont].
enum TestDetailTitleFont implements ExperimentVariant {
  /// Заголовок стилем темы.
  current('A · как сейчас'),

  /// Высокий узкий шрифт, как у чисел в плитках профиля.
  tall('B · высокий');

  @override
  final String label;

  const TestDetailTitleFont(this.label);

  @override
  String get key => name;
}
