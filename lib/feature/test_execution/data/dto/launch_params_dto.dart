import 'package:json_annotation/json_annotation.dart';

import 'package:quizzerg/feature/tinder_test/domain/mixup/mixup_algorithm.dart';

part 'launch_params_dto.g.dart';

/// Параметры запуска теста, сохранённые вместе с активной сессией.
@JsonSerializable(checked: true)
class LaunchParamsDto {
  final bool swapSides;
  final int answerIndex;
  final bool mixup;
  final int mixupMin;
  final int mixupMax;
  final MixupAlgorithm algorithm;

  /// Группа, из которой запущен тест. Нет у сессий, сохранённых до появления
  /// поля, и у тестов, запущенных не из группы.
  final String? groupId;

  /// «Хаос»: сторона выбирается случайно на каждый вопрос. Нет у сессий,
  /// сохранённых до появления поля.
  final bool chaosSides;

  const LaunchParamsDto({
    required this.swapSides,
    required this.answerIndex,
    required this.mixup,
    required this.mixupMin,
    required this.mixupMax,
    required this.algorithm,
    this.groupId,
    this.chaosSides = false,
  });

  factory LaunchParamsDto.fromJson(Map<String, dynamic> json) =>
      _$LaunchParamsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LaunchParamsDtoToJson(this);
}
