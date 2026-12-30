part of 'tinder_test_bloc.dart';

/// Tinder test events.
@freezed
sealed class TinderTestEvent with _$TinderTestEvent {
  /// Start test with given test ID.
  ///
  /// If [resume] is true, bloc tries to restore the saved session from
  /// the repository before starting a fresh one.
  const factory TinderTestEvent.started({
    required String testId,
    @Default(false) bool swapSides,
    @Default(0) int answerIndex,

    /// «Хаос»: сторона выбирается случайно на каждый вопрос.
    /// Сильнее, чем `swapSides`.
    @Default(false) bool chaosSides,
    @Default(false) bool mixup,
    @Default(1) int mixupMin,
    @Default(5) int mixupMax,
    @Default(false) bool resume,
    String? groupId,
  }) = _TinderTestEvent$Started;

  /// Swipe left (incorrect answer).
  const factory TinderTestEvent.swipedLeft({
    required String cardId,
  }) = _TinderTestEvent$SwipedLeft;

  /// Swipe right (correct answer).
  const factory TinderTestEvent.swipedRight({
    required String cardId,
  }) = _TinderTestEvent$SwipedRight;

  /// Force complete the test.
  const factory TinderTestEvent.completed() = _TinderTestEvent$Completed;

  /// Discard the last answer.
  const factory TinderTestEvent.discard() = _TinderTestEvent$Discard;

  /// Restart the test.
  const factory TinderTestEvent.restarted() = _TinderTestEvent$Restarted;
}
