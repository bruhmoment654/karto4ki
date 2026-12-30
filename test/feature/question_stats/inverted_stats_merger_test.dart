import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/core/utils/answers_codec.dart';
import 'package:quizzerg/feature/question_stats/data/service/inverted_stats_merger.dart';
import 'package:quizzerg/feature/question_stats/data/sync/stats_sync_adapter.dart';
import 'package:quizzerg/feature/question_stats/domain/util/question_key_normalizer.dart';
import 'package:quizzerg/feature/question_stats/domain/util/stats_remote_id.dart';
import 'package:quizzerg/feature/sync/domain/entity/sync_state.dart';
import 'package:quizzerg/persistence/database/app_database.dart';

/// Инвертированные прохождения писали вопрос под ключом перевёрнутой
/// карточки. Слияние возвращает его в строку оригинала и не должно ничего
/// потерять или задвоить — ни при повторе, ни после синхронизации.
void main() {
  late AppDatabase database;
  late InvertedStatsMerger merger;

  final created = DateTime.utc(2026, 9);
  final originalKey = QuestionKeyNormalizer.normalize('cat', ['кот', 'кошка']);
  // Перевёрнуто по второму варианту: «кошка» → cat | кот.
  final invertedKey = QuestionKeyNormalizer.normalize('кошка', ['cat', 'кот']);

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    merger = InvertedStatsMerger(database);
  });

  tearDown(() => database.close());

  Future<void> insertCard(String id, String front, List<String> answers) async {
    await database
        .into(database.tests)
        .insert(
          TestsCompanion.insert(
            id: 'test',
            title: 'Тест',
            type: 'tinder',
            createdAt: created,
            updatedAt: created,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    await database
        .into(database.cards)
        .insert(
          CardsCompanion.insert(
            id: id,
            testId: 'test',
            front: front,
            answers: AnswersCodec.encode(answers),
            questionKey: QuestionKeyNormalizer.normalize(front, answers),
            createdAt: created,
            updatedAt: created,
          ),
        );
  }

  Future<void> insertStats(
    String key, {
    required int correct,
    required int incorrect,
    required int streak,
    required DateTime answeredAt,
    SyncState syncState = SyncState.synced,
  }) => database
      .into(database.questionStats)
      .insert(
        QuestionStatsCompanion.insert(
          questionKey: key,
          frontText: key,
          backText: key,
          streak: Value(streak),
          totalCorrect: Value(correct),
          totalIncorrect: Value(incorrect),
          totalShown: Value(correct + incorrect),
          lastAnsweredAt: Value(answeredAt),
          lastShownAt: Value(answeredAt),
          createdAt: answeredAt,
          updatedAt: answeredAt,
          syncState: Value(syncState.dbValue),
        ),
      );

  Future<Map<String, QuestionStatsDatabaseDto>> stats() async => {
    for (final row in await database.questionStatsDatabase.getAllStats())
      row.questionKey: row,
  };

  test('дубль вливается в оригинал: счётчики сложены, дубль удалён', () async {
    await insertCard('1', 'cat', ['кот', 'кошка']);
    await insertStats(
      originalKey,
      correct: 3,
      incorrect: 1,
      streak: 2,
      answeredAt: DateTime.utc(2026, 10),
    );
    await insertStats(
      invertedKey,
      correct: 1,
      incorrect: 2,
      streak: -2,
      answeredAt: DateTime.utc(2026, 10, 5),
    );

    expect(await merger.mergeExisting(), 1);

    final rows = await stats();
    expect(rows.keys, [originalKey]);
    final merged = rows[originalKey]!;
    expect(merged.totalCorrect, 4);
    expect(merged.totalIncorrect, 3);
    expect(merged.totalShown, 7);
    // Стрик — из строки со свежим ответом, а не сумма.
    expect(merged.streak, -2);
    expect(merged.lastAnsweredAt, DateTime.utc(2026, 10, 5).toLocal());
    expect(merged.createdAt, DateTime.utc(2026, 10).toLocal());
    // Выросшие счётчики должны уехать на сервер.
    expect(merged.syncState, SyncState.pending.dbValue);
    expect(merged.frontText, originalKey);
  });

  test('повторный запуск ничего не меняет', () async {
    await insertCard('1', 'cat', ['кот', 'кошка']);
    await insertStats(
      originalKey,
      correct: 3,
      incorrect: 1,
      streak: 2,
      answeredAt: DateTime.utc(2026, 10),
    );
    await insertStats(
      invertedKey,
      correct: 1,
      incorrect: 2,
      streak: -2,
      answeredAt: DateTime.utc(2026, 10, 5),
    );

    await merger.mergeExisting();
    final first = (await stats())[originalKey]!;

    expect(await merger.mergeExisting(), 0);
    expect((await stats())[originalKey], first);
  });

  /// Оригинал 5 верных и дубль 3 верных, оба уже известны серверу.
  Future<void> seedSynced() async {
    await insertCard('1', 'cat', ['кот', 'кошка']);
    await insertStats(
      originalKey,
      correct: 5,
      incorrect: 0,
      streak: 5,
      answeredAt: DateTime.utc(2026, 10),
    );
    await insertStats(
      invertedKey,
      correct: 3,
      incorrect: 0,
      streak: 3,
      answeredAt: DateTime.utc(2026, 10, 5),
    );
  }

  test('политика sum: известный серверу дубль прибавляется', () async {
    await seedSynced();

    await merger.mergeExisting(
      // Значение названо явно: тест закрепляет поведение политики, а не
      // то, какая из них сейчас выбрана по умолчанию.
      // ignore: avoid_redundant_argument_values
      syncedDuplicates: SyncedDuplicatePolicy.sum,
    );

    final rows = await stats();
    expect(rows.keys, [originalKey]);
    expect(rows[originalKey]!.totalCorrect, 8);
    expect(rows[originalKey]!.syncState, SyncState.pending.dbValue);
  });

  test('политика baselineOnly: известный серверу дубль только учтён', () async {
    await seedSynced();

    await merger.mergeExisting(
      syncedDuplicates: SyncedDuplicatePolicy.baselineOnly,
    );

    final rows = await stats();
    expect(rows.keys, [originalKey]);
    expect(rows[originalKey]!.totalCorrect, 5);
    expect(rows[originalKey]!.streak, 5);
    // Оригинал не менялся — отправлять нечего.
    expect(rows[originalKey]!.syncState, SyncState.synced.dbValue);
    final merges = await database
        .select(database.questionStatsAliasMerges)
        .get();
    expect(
      merges.firstWhere((row) => row.aliasKey == invertedKey).totalCorrect,
      3,
    );
  });

  test('неотправленный дубль прибавляется при любой политике', () async {
    await insertCard('1', 'cat', ['кот', 'кошка']);
    await insertStats(
      originalKey,
      correct: 5,
      incorrect: 0,
      streak: 5,
      answeredAt: DateTime.utc(2026, 10),
    );
    await insertStats(
      invertedKey,
      correct: 3,
      incorrect: 0,
      streak: 3,
      answeredAt: DateTime.utc(2026, 10, 5),
      syncState: SyncState.pending,
    );

    await merger.mergeExisting(
      syncedDuplicates: SyncedDuplicatePolicy.baselineOnly,
    );

    expect((await stats())[originalKey]!.totalCorrect, 8);
  });

  test('значение политики в миграции — sum (решение В-1 не принято)', () {
    expect(
      InvertedStatsMerger.migrationSyncedDuplicates,
      SyncedDuplicatePolicy.sum,
    );
  });

  test('вопрос проходили только перевёрнутым: создаётся оригинал', () async {
    await insertCard('1', 'cat', ['кот', 'кошка']);
    await insertStats(
      invertedKey,
      correct: 2,
      incorrect: 0,
      streak: 2,
      answeredAt: DateTime.utc(2026, 10, 5),
    );

    await merger.mergeExisting();

    final rows = await stats();
    expect(rows.keys, [originalKey]);
    expect(rows[originalKey]!.totalCorrect, 2);
    expect(rows[originalKey]!.frontText, 'cat');
    expect(rows[originalKey]!.backText, 'кот | кошка');
  });

  test('обратная карточка существует — это разные вопросы', () async {
    await insertCard('1', 'cat', ['кот']);
    await insertCard('2', 'кот', ['cat']);
    final direct = QuestionKeyNormalizer.normalize('cat', ['кот']);
    final reverse = QuestionKeyNormalizer.normalize('кот', ['cat']);
    await insertStats(
      direct,
      correct: 1,
      incorrect: 0,
      streak: 1,
      answeredAt: created,
    );
    await insertStats(
      reverse,
      correct: 5,
      incorrect: 0,
      streak: 5,
      answeredAt: created,
    );

    expect(await merger.mergeExisting(), 0);
    expect((await stats()).keys, unorderedEquals([direct, reverse]));
  });

  test('статистика без карточки и не дубль остаётся как есть', () async {
    await insertCard('1', 'cat', ['кот']);
    await insertStats(
      'удалённый вопрос\x1Fответ',
      correct: 4,
      incorrect: 4,
      streak: 0,
      answeredAt: created,
    );

    expect(await merger.mergeExisting(), 0);
    expect((await stats()).keys, ['удалённый вопрос\x1Fответ']);
  });

  test('ответы прохождений переписаны на ключ оригинала', () async {
    await insertCard('1', 'cat', ['кот', 'кошка']);
    await database.testAttemptsDatabase.insertAttempt(
      attempt: TestAttemptsCompanion.insert(
        id: 'attempt',
        testId: 'test',
        startedAt: created,
        completedAt: created,
        total: 1,
        correct: 1,
        mixup: false,
        swapSides: true,
      ),
      answers: [
        TestAttemptAnswersCompanion.insert(
          attemptId: 'attempt',
          questionKey: invertedKey,
          isCorrect: true,
        ),
      ],
    );
    // Точность теста считается только по ответам на его карточки.
    expect(
      await database.testAttemptsDatabase.getRecentAccuracy(attemptsLimit: 5),
      isEmpty,
    );

    await merger.mergeExisting();

    final answers = await database.select(database.testAttemptAnswers).get();
    expect(answers.single.questionKey, originalKey);
    expect(
      await database.testAttemptsDatabase.getRecentAccuracy(attemptsLimit: 5),
      {'test': 1.0},
    );
    expect(await database.select(database.testAttempts).get(), hasLength(1));
  });

  group('синхронизация', () {
    late StatsSyncAdapter adapter;

    setUp(() {
      adapter = StatsSyncAdapter(
        questionStatsDatabase: database.questionStatsDatabase,
      );
    });

    /// Сервер присылает снимок строки статистики.
    Future<void> pull(String key, {required int correct}) =>
        adapter.applyUpsert(StatsRemoteId.of(key), {
          'id': StatsRemoteId.of(key),
          'questionKey': key,
          'frontText': key,
          'backText': key,
          'streak': correct,
          'totalCorrect': correct,
          'totalIncorrect': 0,
          'totalShown': correct,
          'lastAnsweredAt': '2026-10-05T00:00:00.000Z',
          'createdAt': '2026-09-01T00:00:00.000Z',
          'updatedAt': '2026-10-05T00:00:00.000Z',
        });

    /// Сервер хранит дубль и присылает его снимок.
    Future<void> pullInverted({required int correct}) =>
        pull(invertedKey, correct: correct);

    Future<void> seed() async {
      await insertCard('1', 'cat', ['кот', 'кошка']);
      await insertStats(
        originalKey,
        correct: 3,
        incorrect: 0,
        streak: 3,
        answeredAt: DateTime.utc(2026, 10),
      );
      await insertStats(
        invertedKey,
        correct: 2,
        incorrect: 0,
        streak: 2,
        answeredAt: DateTime.utc(2026, 10, 5),
        syncState: SyncState.pending,
      );
    }

    test('наверх уезжает оригинал, дубль не отправляется', () async {
      await seed();

      final dirty = await adapter.collectDirty(limit: 10);

      expect(dirty.single.payload!['questionKey'], originalKey);
      expect(dirty.single.payload!['totalCorrect'], 5);
      expect(dirty.single.op.name, 'upsert');
    });

    test('дубль с сервера не воскресает и не задваивает счётчики', () async {
      await seed();
      await adapter.collectDirty(limit: 10);
      await database.questionStatsDatabase.markSynced(originalKey);

      // Сервер присылает ту же строку-дубль: её уже влили.
      await pullInverted(correct: 2);
      final dirty = await adapter.collectDirty(limit: 10);

      expect(dirty, isEmpty);
      final rows = await stats();
      expect(rows.keys, [originalKey]);
      expect(rows[originalKey]!.totalCorrect, 5);
      expect(rows[originalKey]!.syncState, SyncState.synced.dbValue);
    });

    test('дубль вырос на другом устройстве — доливается прирост', () async {
      await seed();
      await adapter.collectDirty(limit: 10);
      await database.questionStatsDatabase.markSynced(originalKey);

      // Старая версия на втором устройстве ответила ещё дважды.
      await pullInverted(correct: 4);
      final dirty = await adapter.collectDirty(limit: 10);

      expect(dirty.single.payload!['questionKey'], originalKey);
      expect(dirty.single.payload!['totalCorrect'], 7);
      expect((await stats()).keys, [originalKey]);
    });

    test('свежая установка: дубль с сервера не доливается заново', () async {
      // Другое устройство уже влило дубль (5 + 3) и отправило оригинал.
      // Сервер хранит и оригинал, и строку-дубль.
      await insertCard('1', 'cat', ['кот', 'кошка']);
      await pull(originalKey, correct: 8);
      await pullInverted(correct: 3);

      final dirty = await adapter.collectDirty(limit: 10);

      expect(dirty, isEmpty);
      final rows = await stats();
      expect(rows.keys, [originalKey]);
      expect(rows[originalKey]!.totalCorrect, 8);
      expect(rows[originalKey]!.syncState, SyncState.synced.dbValue);

      // Дубль вырос на устройстве со старой версией — доливается прирост.
      await pullInverted(correct: 4);
      await adapter.collectDirty(limit: 10);

      expect((await stats())[originalKey]!.totalCorrect, 9);
    });

    test('дубль, созданный до исправления, после него сливается', () async {
      // Карточки при миграции ещё не было — дубль остался и ждёт push.
      await insertStats(
        invertedKey,
        correct: 2,
        incorrect: 0,
        streak: 2,
        answeredAt: DateTime.utc(2026, 10, 5),
        syncState: SyncState.pending,
      );
      await adapter.collectDirty(limit: 10);
      await insertCard('1', 'cat', ['кот', 'кошка']);

      final dirty = await adapter.collectDirty(limit: 10);

      expect(dirty.single.payload!['questionKey'], originalKey);
      expect(dirty.single.payload!['totalCorrect'], 2);
    });

    test(
      'вопрос, созданный после исправления, в зеркало не вливается',
      () async {
        // «cat → кот» и «кот → cat» — два разных вопроса.
        await insertCard('1', 'cat', ['кот']);
        await insertCard('2', 'кот', ['cat']);
        final direct = QuestionKeyNormalizer.normalize('cat', ['кот']);
        final reverse = QuestionKeyNormalizer.normalize('кот', ['cat']);
        // Первый прогон фиксирует момент исправления.
        await adapter.collectDirty(limit: 10);
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        for (final key in [direct, reverse]) {
          await database.questionStatsDatabase.upsertStat(
            questionKey: key,
            frontText: key,
            backText: key,
            isCorrect: true,
          );
        }

        // Тест с обратной карточкой удалён, её статистика осталась.
        await (database.delete(
          database.cards,
        )..where((card) => card.id.equals('2'))).go();
        await adapter.collectDirty(limit: 10);

        final rows = await stats();
        expect(rows.keys, unorderedEquals([direct, reverse]));
        expect(rows[direct]!.totalCorrect, 1);
        expect(rows[reverse]!.totalCorrect, 1);
      },
    );
  });
}
