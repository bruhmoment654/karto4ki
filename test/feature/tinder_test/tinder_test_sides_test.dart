import 'dart:async';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/core/feature/core/entity/request_operation.dart';
import 'package:quizzerg/core/feature/core/entity/result.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/question_stats/data/repository/question_stats_repository.dart';
import 'package:quizzerg/feature/question_stats/domain/util/question_key_normalizer.dart';
import 'package:quizzerg/feature/sync/domain/repository/i_sync_signal_repository.dart';
import 'package:quizzerg/feature/test_detail/domain/repository/i_card_repository.dart';
import 'package:quizzerg/feature/test_execution/data/repository/active_session_drift_repository.dart';
import 'package:quizzerg/feature/test_execution/data/repository/test_attempt_repository.dart';
import 'package:quizzerg/feature/tests_list/domain/repository/i_tests_list_repository.dart';
import 'package:quizzerg/feature/tinder_test/domain/bloc/tinder_test_bloc.dart';
import 'package:quizzerg/feature/tinder_test/domain/mixup/mixup_algorithm.dart';
import 'package:quizzerg/persistence/database/app_database.dart';

import '../auth/auth_fakes.dart';

final _created = DateTime.utc(2026, 9);

CardEntity _card(String id, String front, List<String> answers) => CardEntity(
  id: id,
  testId: 'test',
  front: front,
  answers: answers,
  createdAt: _created,
  updatedAt: _created,
);

final _cards = [
  _card('1', 'cat', ['кот', 'кошка']),
  _card('2', 'dog', ['собака']),
  _card('3', 'bird', ['птица']),
  _card('4', 'fish', ['рыба']),
];

class _Cards implements ICardRepository {
  @override
  RequestOperation<List<CardEntity>> getCardsByTestId(String testId) async =>
      Result.ok(_cards);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tests implements ITestsListRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(
    const Result<Never, Object>.failed('not used', StackTrace.empty),
  );
}

class _Signal implements ISyncSignalRepository {
  @override
  Stream<void> get localMutations => const Stream.empty();

  @override
  void notifyLocalMutation() {}
}

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => database.close());

  TinderTestBloc createBloc({Random? random}) => TinderTestBloc(
    cardRepository: _Cards(),
    questionStatsRepository: QuestionStatsRepository(
      questionStatsDatabase: database.questionStatsDatabase,
      syncDatabase: database.syncDatabase,
      errorLogger: const SilentErrorLogger(),
    ),
    activeSessionRepository: ActiveSessionDriftRepository(
      database: database.activeSessionsDatabase,
      errorLogger: const SilentErrorLogger(),
    ),
    testAttemptRepository: TestAttemptRepository(
      database: database.testAttemptsDatabase,
      errorLogger: const SilentErrorLogger(),
    ),
    testsListRepository: _Tests(),
    algorithm: MixupAlgorithm.classic,
    syncSignal: _Signal(),
    random: random,
  );

  /// Ждёт, пока блок покажет вопрос.
  Future<TinderTestState$InProgress> question(TinderTestBloc bloc) async {
    if (bloc.state case final TinderTestState$InProgress state) return state;

    return bloc.stream
        .where((state) => state is TinderTestState$InProgress)
        .cast<TinderTestState$InProgress>()
        .first;
  }

  /// Проходит тест до конца, отвечая верно; возвращает показанные карточки.
  Future<List<CardEntity>> pass(TinderTestBloc bloc) async {
    final shown = <CardEntity>[];
    var state = await question(bloc);
    for (var index = 0; index < _cards.length; index++) {
      shown.add(state.currentCard);
      bloc.add(TinderTestEvent.swipedRight(cardId: state.currentCard.id));
      final next = await bloc.stream.firstWhere(
        (it) =>
            it is TinderTestState$Completed ||
            (it is TinderTestState$InProgress &&
                it.session.currentIndex == index + 1),
      );
      if (next is TinderTestState$InProgress) state = next;
    }
    // Сводка приходит вторым состоянием — к этому моменту всё записано.
    await bloc.stream.firstWhere(
      (it) => it is TinderTestState$Completed && it.summary != null,
    );
    await pumpEventQueue();

    return shown;
  }

  Set<String> originalKeys() => {
    for (final card in _cards)
      QuestionKeyNormalizer.normalize(card.front, card.answers),
  };

  Future<Set<String>> statsKeys() async => {
    for (final row in await database.questionStatsDatabase.getAllStats())
      row.questionKey,
  };

  Future<Set<String>> attemptKeys() async => {
    for (final row in await database.select(database.testAttemptAnswers).get())
      row.questionKey,
  };

  test(
    'инвертированное прохождение пишет статистику в те же вопросы',
    () async {
      final direct = createBloc()
        ..add(const TinderTestEvent.started(testId: 'test'));
      await pass(direct);
      await direct.close();

      final inverted = createBloc()
        ..add(
          const TinderTestEvent.started(
            testId: 'test',
            swapSides: true,
            answerIndex: 1,
          ),
        );
      final shown = await pass(inverted);
      await inverted.close();

      // На экране карточка перевёрнута: вопросом стал второй вариант ответа.
      final cat = shown.firstWhere((card) => card.id == '1');
      expect(cat.front, 'кошка');
      expect(cat.answers, ['cat', 'кот']);

      expect(await statsKeys(), originalKeys());
      expect(await attemptKeys(), originalKeys());
      final stats = await database.questionStatsDatabase.getAllStats();
      expect(stats.map((row) => row.totalShown), everyElement(2));
      expect(stats.map((row) => row.frontText), contains('cat'));
    },
  );

  test('хаос: сторона выбирается на каждый вопрос, статистика общая', () async {
    final bloc = createBloc(random: Random(7))
      ..add(const TinderTestEvent.started(testId: 'test', chaosSides: true));
    final first = await question(bloc);
    final swapped = first.session.swappedCardIds;

    // Зерно подобрано так, что в прохождении есть обе стороны.
    expect(swapped, isNotEmpty);
    expect(swapped.length, lessThan(_cards.length));

    final shown = await pass(bloc);
    await bloc.close();

    for (final card in shown) {
      final original = _cards.firstWhere((it) => it.id == card.id);
      expect(
        card.front,
        swapped.contains(card.id) ? original.answers.first : original.front,
      );
    }
    expect(await statsKeys(), originalKeys());
    expect(await attemptKeys(), originalKeys());
  });

  test('хаос: перевёрнутые карточки берут вариант из настроек', () async {
    final bloc = createBloc(random: Random(7))
      ..add(
        const TinderTestEvent.started(
          testId: 'test',
          chaosSides: true,
          answerIndex: 1,
        ),
      );
    final swapped = (await question(bloc)).session.swappedCardIds;
    expect(swapped, isNotEmpty);

    final shown = await pass(bloc);
    await bloc.close();

    for (final card in shown.where((card) => swapped.contains(card.id))) {
      final answers = _cards.firstWhere((it) => it.id == card.id).answers;
      // Вариантов меньше выбранного номера — вопросом становится последний.
      expect(card.front, answers.length > 1 ? answers[1] : answers.last);
    }
    expect(await statsKeys(), originalKeys());
    expect(await attemptKeys(), originalKeys());
  });

  test('хаос: одно зерно — один и тот же расклад сторон', () async {
    Future<Set<String>> swappedWith(int seed) async {
      final bloc = createBloc(random: Random(seed))
        ..add(const TinderTestEvent.started(testId: 'test', chaosSides: true));
      final state = await question(bloc);
      await bloc.close();

      return state.session.swappedCardIds;
    }

    expect(await swappedWith(7), await swappedWith(7));
  });

  test('хаос: возобновлённая сессия показывает те же стороны', () async {
    final bloc = createBloc(random: Random(7))
      ..add(const TinderTestEvent.started(testId: 'test', chaosSides: true));
    final first = await question(bloc);
    bloc.add(TinderTestEvent.swipedRight(cardId: first.currentCard.id));
    final second = await bloc.stream
        .where((it) => it is TinderTestState$InProgress)
        .cast<TinderTestState$InProgress>()
        .firstWhere((it) => it.session.currentIndex == 1);
    await pumpEventQueue();
    await bloc.close();

    // Другое зерно: стороны должны прийти из сохранённой сессии.
    final resumed = createBloc(random: Random(99))
      ..add(const TinderTestEvent.started(testId: 'test', resume: true));
    final restored = await question(resumed);

    expect(restored.session.swappedCardIds, first.session.swappedCardIds);
    expect(restored.session.currentIndex, 1);
    expect(restored.currentCard, second.currentCard);

    resumed.add(TinderTestEvent.swipedRight(cardId: restored.currentCard.id));
    await resumed.stream.firstWhere(
      (it) => it is TinderTestState$InProgress && it.session.currentIndex == 2,
    );
    await pumpEventQueue();
    await resumed.close();
  });
}
