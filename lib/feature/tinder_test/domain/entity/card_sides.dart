import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';

/// Переворот сторон карточки для показа.
///
/// Перевёрнутая карточка существует только на экране. В сессии, статистике
/// и истории прохождений карточка остаётся в оригинале: вопрос один, с какой
/// бы стороны его ни показали.
abstract final class CardSides {
  /// Карточка обратной стороной: вопросом становится вариант ответа
  /// [answerIndex], а прежний вопрос — первым из ответов.
  ///
  /// Остальные варианты остаются ответами: они называют то же самое, что
  /// и вариант, ставший вопросом.
  static CardEntity swap(CardEntity card, {required int answerIndex}) {
    final swapped = swapSides(
      front: card.front,
      answers: card.answers,
      answerIndex: answerIndex,
    );

    return card.copyWith(front: swapped.front, answers: swapped.answers);
  }

  /// То же, что [swap], но над сырыми сторонами — где карточки-сущности нет.
  static ({String front, List<String> answers}) swapSides({
    required String front,
    required List<String> answers,
    required int answerIndex,
  }) {
    if (answers.isEmpty) return (front: front, answers: answers);

    final index = answerIndex.clamp(0, answers.length - 1);

    return (
      front: answers[index],
      answers: [
        front,
        for (var i = 0; i < answers.length; i++)
          if (i != index) answers[i],
      ],
    );
  }

  /// Оригинал карточки, перевёрнутой через [swap] с тем же [answerIndex].
  static CardEntity restore(CardEntity swapped, {required int answerIndex}) {
    if (swapped.answers.isEmpty) return swapped;

    final index = answerIndex.clamp(0, swapped.answers.length - 1);
    final rest = swapped.answers.sublist(1);

    return swapped.copyWith(
      front: swapped.answers.first,
      answers: [
        ...rest.sublist(0, index),
        swapped.front,
        ...rest.sublist(index),
      ],
    );
  }
}
