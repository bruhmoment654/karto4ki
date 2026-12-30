import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/core/feature/core/entity/request_operation.dart';
import 'package:quizzerg/core/feature/core/entity/result.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/repository/i_question_stats_repository.dart';
import 'package:quizzerg/feature/sync/domain/repository/i_sync_signal_repository.dart';
import 'package:quizzerg/feature/test_detail/domain/repository/i_card_repository.dart';
import 'package:quizzerg/feature/test_execution/domain/entity/active_test_session.dart';
import 'package:quizzerg/feature/test_execution/domain/repository/i_active_session_repository.dart';
import 'package:quizzerg/feature/test_execution/domain/repository/i_test_attempt_repository.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/feature/tests_list/domain/repository/i_tests_list_repository.dart';
import 'package:quizzerg/feature/tinder_test/domain/bloc/tinder_test_bloc.dart';
import 'package:quizzerg/feature/tinder_test/domain/mixup/i_question_mixup_service.dart';
import 'package:quizzerg/feature/tinder_test/domain/mixup/mixup_algorithm.dart';

final _created = DateTime.utc(2026, 9);

CardEntity _card(String id) => CardEntity(
  id: id,
  testId: 'test',
  front: 'q-$id',
  answers: ['a-$id'],
  createdAt: _created,
  updatedAt: _created,
);

void main() {
  late _FakeMixupService mixupService;
  late _FakeActiveSessionRepository sessions;

  setUp(() {
    mixupService = _FakeMixupService();
    sessions = _FakeActiveSessionRepository();
  });

  TinderTestBloc createBloc() => TinderTestBloc(
    cardRepository: const _FakeCardRepository(),
    questionStatsRepository: const _FakeQuestionStatsRepository(),
    activeSessionRepository: sessions,
    testAttemptRepository: const _FakeTestAttemptRepository(),
    testsListRepository: const _FakeTestsListRepository(),
    algorithm: MixupAlgorithm.scoring,
    syncSignal: const _FakeSyncSignalRepository(),
    mixupService: mixupService,
  );

  /// Ждёт, пока bloc покажет карточку и сохранит сессию.
  Future<void> waitInProgress(TinderTestBloc bloc) async {
    if (bloc.state is! TinderTestState$InProgress) {
      await bloc.stream.firstWhere((s) => s is TinderTestState$InProgress);
    }
    await pumpEventQueue();
  }

  test('запуск из группы передаёт её в подмешивание и в сессию', () async {
    final bloc = createBloc()
      ..add(
        const TinderTestEvent.started(
          testId: 'test',
          mixup: true,
          groupId: 'g1',
        ),
      );
    await waitInProgress(bloc);

    expect(mixupService.groupIds, ['g1']);
    expect(sessions.saved?.params.groupId, 'g1');

    await bloc.close();
  });

  test('запуск вне группы подмешивает без ограничения по группе', () async {
    final bloc = createBloc()
      ..add(const TinderTestEvent.started(testId: 'test', mixup: true));
    await waitInProgress(bloc);

    expect(mixupService.groupIds, [null]);
    expect(sessions.saved?.params.groupId, isNull);

    await bloc.close();
  });

  test(
    'после возобновления сессии повтор подмешивает из сохранённой группы',
    () async {
      final first = createBloc()
        ..add(
          const TinderTestEvent.started(
            testId: 'test',
            mixup: true,
            groupId: 'g1',
          ),
        );
      await waitInProgress(first);
      await first.close();
      mixupService.groupIds.clear();

      // Возобновление: группа в событии не передана, берётся из сессии.
      final resumed = createBloc()
        ..add(const TinderTestEvent.started(testId: 'test', resume: true));
      await waitInProgress(resumed);
      expect(mixupService.groupIds, isEmpty);

      final restarted = resumed.stream.firstWhere(
        (s) => s is TinderTestState$Loading,
      );
      resumed.add(const TinderTestEvent.restarted());
      await restarted;
      await waitInProgress(resumed);

      expect(mixupService.groupIds, ['g1']);

      await resumed.close();
    },
  );
}

/// Запоминает, с какой группой запрашивали подмешивание.
class _FakeMixupService implements IQuestionMixupService {
  final List<String?> groupIds = [];

  @override
  Future<List<CardEntity>> getMixupCards({
    required String testId,
    required List<CardEntity> mainCards,
    required int mixupMin,
    required int mixupMax,
    String? groupId,
  }) async {
    groupIds.add(groupId);
    return [_card('mixed').copyWith(isMixedIn: true)];
  }
}

class _FakeActiveSessionRepository implements IActiveSessionRepository {
  ActiveTestSession? saved;

  @override
  RequestOperation<ActiveTestSession?> getActiveSession() async =>
      Result.ok(saved);

  @override
  RequestOperation<void> saveActiveSession(ActiveTestSession session) async {
    saved = session;
    return const Result.ok(null);
  }

  @override
  RequestOperation<void> clearActiveSession() async {
    saved = null;
    return const Result.ok(null);
  }

  @override
  Stream<ActiveTestSession?> watchActiveSession() => const Stream.empty();
}

class _FakeCardRepository implements ICardRepository {
  const _FakeCardRepository();

  @override
  RequestOperation<List<CardEntity>> getCardsByTestId(String testId) async =>
      Result.ok([_card('main')]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTestsListRepository implements ITestsListRepository {
  const _FakeTestsListRepository();

  @override
  RequestOperation<TestEntity?> getTestById(String id) async =>
      const Result.ok(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeQuestionStatsRepository implements IQuestionStatsRepository {
  const _FakeQuestionStatsRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTestAttemptRepository implements ITestAttemptRepository {
  const _FakeTestAttemptRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSyncSignalRepository implements ISyncSignalRepository {
  const _FakeSyncSignalRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
