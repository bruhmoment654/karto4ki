import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';

abstract interface class IQuestionMixupService {
  /// Карточки для подмешивания к тесту [testId].
  ///
  /// [groupId] — группа, из которой запущен тест: подмешиваются вопросы
  /// только её тестов. `null` — тест запущен не из группы, подмешиваются
  /// вопросы всех групп теста.
  Future<List<CardEntity>> getMixupCards({
    required String testId,
    required List<CardEntity> mainCards,
    required int mixupMin,
    required int mixupMax,
    String? groupId,
  });
}
