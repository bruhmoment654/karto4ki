import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/core/feature/core/entity/request_operation.dart';
import 'package:quizzerg/core/feature/core/entity/result.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/repository/i_question_stats_repository.dart';
import 'package:quizzerg/feature/test_detail/domain/repository/i_card_repository.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/card_result.dart';
import 'package:quizzerg/feature/tinder_test/domain/mixup/mixup_candidate_loader.dart';
import 'package:quizzerg/persistence/database/app_database.dart';

final _created = DateTime.utc(2026, 9);

CardEntity _card(String testId) => CardEntity(
  id: 'card-$testId',
  testId: testId,
  front: 'q-$testId',
  answers: ['a-$testId'],
  createdAt: _created,
  updatedAt: _created,
);

void main() {
  late AppDatabase database;
  late MixupCandidateLoader loader;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    loader = MixupCandidateLoader(
      cardRepository: const _FakeCardRepository(),
      groupsDatabase: database.groupsDatabase,
      questionStatsRepository: const _FakeQuestionStatsRepository(),
      questionStatsDatabase: database.questionStatsDatabase,
    );
  });

  tearDown(() => database.close());

  Future<void> seedTest(String id) => database.testsDatabase.insertTest(
    TestsCompanion.insert(
      id: id,
      title: id,
      type: 'tinder',
      createdAt: _created,
      updatedAt: _created,
    ),
  );

  Future<void> seedGroup(String id, List<String> testIds) async {
    await database.groupsDatabase.insertGroup(
      TestGroupsCompanion.insert(
        id: id,
        title: id,
        createdAt: _created,
        updatedAt: _created,
      ),
    );
    for (final testId in testIds) {
      await database.groupsDatabase.addTestToGroup(id, testId);
    }
  }

  /// Тест `shared` лежит в группах `g1` и `g2`; у каждой группы есть ещё
  /// по одному своему тесту.
  Future<void> seedSharedTest() async {
    for (final id in ['shared', 'only-g1', 'only-g2']) {
      await seedTest(id);
    }
    await seedGroup('g1', ['shared', 'only-g1']);
    await seedGroup('g2', ['shared', 'only-g2']);
  }

  Future<Set<String>> candidateTestIds({String? groupId}) async {
    final candidates = await loader.loadCandidates(
      testId: 'shared',
      mainCards: [_card('shared')],
      groupId: groupId,
    );
    return candidates.cards.map((card) => card.testId).toSet();
  }

  test('запуск из группы подмешивает вопросы только её тестов', () async {
    await seedSharedTest();

    expect(await candidateTestIds(groupId: 'g1'), {'only-g1'});
    expect(await candidateTestIds(groupId: 'g2'), {'only-g2'});
  });

  test('запуск вне группы подмешивает вопросы всех групп теста', () async {
    await seedSharedTest();

    expect(await candidateTestIds(), {'only-g1', 'only-g2'});
  });

  test('группа, в которой теста уже нет, не ограничивает кандидатов', () async {
    await seedSharedTest();
    await seedTest('foreign');
    await seedGroup('g3', ['foreign']);

    expect(await candidateTestIds(groupId: 'g3'), {'only-g1', 'only-g2'});
    expect(await candidateTestIds(groupId: 'deleted'), {'only-g1', 'only-g2'});
  });
}

/// У каждого теста одна карточка с уникальным вопросом.
class _FakeCardRepository implements ICardRepository {
  const _FakeCardRepository();

  @override
  RequestOperation<List<CardEntity>> getCardsByTestId(String testId) async =>
      Result.ok([_card(testId)]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeQuestionStatsRepository implements IQuestionStatsRepository {
  const _FakeQuestionStatsRepository();

  @override
  RequestOperation<List<QuestionStatsEntity>> getStatsByKeys(
    List<String> keys,
  ) async => const Result.ok([]);

  @override
  RequestOperation<void> saveSessionResults({
    required List<CardResult> results,
    required List<CardEntity> cards,
  }) => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
