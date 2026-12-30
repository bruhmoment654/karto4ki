import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/card_result.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/card_sides.dart';

part 'test_session.freezed.dart';

/// Test execution session.
///
/// Tracks the progress and results of a test run.
@freezed
sealed class TestSession with _$TestSession {
  const TestSession._();

  const factory TestSession({
    /// Test identifier.
    required String testId,

    /// List of cards to go through.
    required List<CardEntity> cards,

    /// Current card index.
    required int currentIndex,

    /// Results for answered cards.
    required List<CardResult> results,

    /// Session start time.
    required DateTime startedAt,

    /// Session completion time (null if not completed).
    DateTime? completedAt,

    /// Карточки, которые показываются обратной стороной.
    ///
    /// В [cards] карточки всегда в оригинале: по нему считаются ключ вопроса,
    /// статистика и история. Сторона — только то, как вопрос показан.
    @Default(<String>{}) Set<String> swappedCardIds,

    /// Какой вариант ответа становится вопросом у перевёрнутой карточки.
    @Default(0) int answerIndex,
  }) = _TestSession;

  /// Whether the test is completed.
  bool get isCompleted => currentIndex >= cards.length;

  /// Current card or null if completed.
  CardEntity? get currentCard => isCompleted ? null : cards[currentIndex];

  /// Карточка [card] той стороной, которой её видит пользователь.
  CardEntity shown(CardEntity card) => swappedCardIds.contains(card.id)
      ? CardSides.swap(card, answerIndex: answerIndex)
      : card;

  /// Текущая карточка той стороной, которой она показана.
  CardEntity? get currentShownCard {
    final card = currentCard;

    return card == null ? null : shown(card);
  }

  /// Number of correct answers.
  int get correctCount => results.where((r) => r.isCorrect).length;

  /// Number of incorrect answers.
  int get incorrectCount => results.where((r) => !r.isCorrect).length;

  /// Progress percentage (0.0 to 1.0).
  double get progress => cards.isEmpty ? 1.0 : currentIndex / cards.length;

  /// Whether the last answer can be undone.
  bool get canUndo => currentIndex > 0 && results.isNotEmpty;

  TestSession get previous {
    assert(canUndo, 'Cannot undo: no previous answers');

    return copyWith(
      currentIndex: currentIndex - 1,
      results: results.sublist(0, results.length - 1),
    );
  }
}
