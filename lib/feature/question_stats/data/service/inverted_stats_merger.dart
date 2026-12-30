import 'dart:math';

import 'package:drift/drift.dart';

import 'package:quizzerg/core/utils/answers_codec.dart';
import 'package:quizzerg/feature/question_stats/domain/util/question_key_normalizer.dart';
import 'package:quizzerg/feature/sync/domain/entity/sync_state.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/card_sides.dart';

/// Что делать со строкой-дублем, которую сервер уже знает, если в учёте
/// слияний про неё ещё ничего нет.
enum SyncedDuplicatePolicy {
  /// Прибавить счётчики дубля к оригиналу.
  ///
  /// Ничего не теряет, но завышает оригинал, если тот уже включает эти
  /// ответы: сервер учитывает ответ по карточке, с какой бы стороны её ни
  /// показали, а слитый оригинал мог приехать с другого устройства.
  sum,

  /// Только запомнить счётчики дубля как уже учтённые и удалить строку.
  ///
  /// Не завышает, но теряет ответы, которых в оригинале нет: записанные
  /// до появления журнала ответов.
  baselineOnly,
}

/// Вливает статистику «перевёрнутых» вопросов в строки оригиналов.
///
/// Раньше инвертированное прохождение записывало карточку уже перевёрнутой,
/// и её `question_key` получался другим: в `question_stats` появлялась
/// вторая строка на тот же вопрос, а ответы в `test_attempt_answers` не
/// совпадали с карточками теста. Теперь ключ один, а старые строки-дубли
/// сливаются сюда.
///
/// Дубль — строка, ключа которой нет ни у одной карточки, но который
/// получается переворотом ровно одной карточки. Строка-дубль удаляется,
/// а сколько её счётчиков уже учтено, помнит таблица
/// `question_stats_alias_merges`: сервер хранит дубль и присылает его
/// снова, и тогда доливается только прирост.
///
/// Чего учёт про дубль ещё не знает, решает состояние строки:
/// - `pending` — счётчики есть только на этом устройстве, сервер их не
///   видел. Прибавляются к оригиналу целиком;
/// - остальные — строку сервер знает: она либо пришла с него, либо уже
///   уехала. Перед push такая строка только запоминается как базовая
///   линия, без прибавления: оригинал с сервера уже может её включать, и
///   каждая новая установка доливала бы дубль заново. В миграции —
///   по [migrationSyncedDuplicates].
///
/// Запросы — сырой SQL с явными колонками: слияние вызывается из миграции
/// схемы, где сгенерированные классы таблиц могут оказаться новее базы.
class InvertedStatsMerger {
  /// Как миграция 11 → 12 поступает с дублями, которые сервер уже знает.
  ///
  /// Открытое решение владельца (спека `inverted-sides-one-question`, В-1).
  /// Переключается этой строкой.
  static const migrationSyncedDuplicates = SyncedDuplicatePolicy.sum;

  /// Ключ служебной строки учёта с моментом исправления.
  ///
  /// Настоящий ключ вопроса всегда содержит разделитель `0x1F`, поэтому
  /// совпасть с этим не может. Отдельной таблицы и `sync_meta` тут нет
  /// намеренно: первая потребовала бы новой версии схемы, вторую целиком
  /// очищает выход из аккаунта.
  static const fixAppliedKey = '#inverted-sides-fix-applied';

  static const _counterColumns = 'total_correct, total_incorrect, total_shown';

  final GeneratedDatabase _database;

  const InvertedStatsMerger(GeneratedDatabase database) : _database = database;

  /// Слить дубли, накопленные до исправления. Для миграции схемы.
  ///
  /// Возвращает число обработанных строк статистики.
  Future<int> mergeExisting({
    SyncedDuplicatePolicy syncedDuplicates = migrationSyncedDuplicates,
  }) => _database.transaction(() async {
    final merged = await _merge(syncedDuplicates: syncedDuplicates);
    await _readFixAppliedAt();

    return merged;
  });

  /// Слить дубли, которые привёз pull. Вызывается перед push статистики.
  ///
  /// Трогает только строки, появившиеся до исправления: позже это
  /// устройство дублей не пишет, и сирота без карточки — уже статистика
  /// настоящего вопроса, чью карточку удалили. Вливать её в «зеркало»
  /// нельзя: слияние необратимо. Граница по времени выбрана вместо списка
  /// ключей настоящих карточек, потому что такой список неоткуда взять
  /// для карточек, удалённых раньше, и он требует новой таблицы.
  ///
  /// Возвращает число обработанных строк статистики.
  Future<int> mergeBeforePush() => _database.transaction(() async {
    final fixAppliedAt = await _readFixAppliedAt();

    return _merge(
      syncedDuplicates: SyncedDuplicatePolicy.baselineOnly,
      createdUntil: fixAppliedAt,
    );
  });

  /// Поиск дублей — через `NOT IN`: у `cards.question_key` нет индекса,
  /// а под `IN` SQLite строит временный и не перебирает карточки на
  /// каждую строку.
  Future<int> _merge({
    required SyncedDuplicatePolicy syncedDuplicates,
    int? createdUntil,
  }) async {
    final orphanStats = await _database
        .customSelect(
          'SELECT question_key, streak, $_counterColumns, last_answered_at, '
          'last_shown_at, created_at, sync_state FROM question_stats '
          'WHERE question_key NOT IN (SELECT question_key FROM cards) '
          'AND (?1 IS NULL OR created_at <= ?1)',
          variables: [Variable<int>(createdUntil)],
        )
        .get();
    final orphanAnswerKeys = await _database
        .customSelect(
          'SELECT DISTINCT answer.question_key AS question_key '
          'FROM test_attempt_answers answer '
          'JOIN test_attempts attempt ON attempt.id = answer.attempt_id '
          'WHERE answer.question_key NOT IN (SELECT question_key FROM cards) '
          'AND (?1 IS NULL OR attempt.completed_at <= ?1)',
          variables: [Variable<int>(createdUntil)],
        )
        .map((row) => row.read<String>('question_key'))
        .get();
    // Обычный случай: дублей нет, карточки читать незачем.
    if (orphanStats.isEmpty && orphanAnswerKeys.isEmpty) return 0;

    final originals = await _loadOriginals();

    var merged = 0;
    for (final row in orphanStats) {
      final original = originals[row.read<String>('question_key')];
      if (original == null) continue;

      await _mergeStats(row, original, syncedDuplicates: syncedDuplicates);
      merged++;
    }

    var hasRewrittenAnswers = false;
    for (final key in orphanAnswerKeys) {
      final original = originals[key];
      if (original == null) continue;

      await _database.customStatement(
        'UPDATE test_attempt_answers SET question_key = ?1 '
        'WHERE question_key = ?2 AND attempt_id IN ( '
        'SELECT id FROM test_attempts '
        'WHERE ?3 IS NULL OR completed_at <= ?3)',
        [original.questionKey, key, createdUntil],
      );
      hasRewrittenAnswers = true;
    }

    if (merged > 0 || hasRewrittenAnswers) {
      _database.markTablesUpdated({
        ..._database.allTables.where(
          (table) =>
              table.actualTableName == 'question_stats' ||
              table.actualTableName == 'test_attempt_answers',
        ),
      });
    }

    return merged;
  }

  /// Момент исправления в unix-секундах: когда это устройство перестало
  /// писать дубли. Если он ещё не записан, им становится текущий момент —
  /// так он появляется и на свежей установке, и на базе, прошедшей
  /// миграцию до того, как момент начали записывать.
  Future<int> _readFixAppliedAt() async {
    final row = await _database
        .customSelect(
          'SELECT merged_at FROM question_stats_alias_merges '
          'WHERE alias_key = ?',
          variables: [const Variable<String>(fixAppliedKey)],
        )
        .getSingleOrNull();
    if (row != null) return row.read<int>('merged_at');

    final now = _seconds(DateTime.now());
    await _database.customStatement(
      'INSERT INTO question_stats_alias_merges '
      "(alias_key, canonical_key, merged_at) VALUES (?, '', ?)",
      [fixAppliedKey, now],
    );

    return now;
  }

  /// Ключ перевёрнутой карточки → её оригинал.
  ///
  /// Ключи, которые есть у настоящих карточек, сюда не попадают: пара
  /// карточек «cat → кот» и «кот → cat» — два разных вопроса. Не попадают
  /// и ключи, к которым приводит переворот разных вопросов: чей это дубль,
  /// решить нельзя, такие строки остаются как есть.
  Future<Map<String, _Original>> _loadOriginals() async {
    final cards = await _database
        .customSelect('SELECT front, answers FROM cards')
        .get();
    final cardKeys = <String>{};
    final candidates = <String, Map<String, _Original>>{};

    for (final row in cards) {
      final front = row.read<String>('front');
      final answers = AnswersCodec.decode(row.read<String>('answers'));
      final original = _Original(
        questionKey: QuestionKeyNormalizer.normalize(front, answers),
        frontText: front,
        backText: answers.join(' | '),
      );
      cardKeys.add(original.questionKey);

      for (var index = 0; index < answers.length; index++) {
        final swapped = CardSides.swapSides(
          front: front,
          answers: answers,
          answerIndex: index,
        );
        final key = QuestionKeyNormalizer.normalize(
          swapped.front,
          swapped.answers,
        );
        (candidates[key] ??= {})[original.questionKey] = original;
      }
    }

    return {
      for (final entry in candidates.entries)
        if (!cardKeys.contains(entry.key) && entry.value.length == 1)
          entry.key: entry.value.values.single,
    };
  }

  Future<void> _mergeStats(
    QueryRow alias,
    _Original original, {
    required SyncedDuplicatePolicy syncedDuplicates,
  }) async {
    final aliasKey = alias.read<String>('question_key');
    final already = await _database
        .customSelect(
          'SELECT $_counterColumns FROM question_stats_alias_merges '
          'WHERE alias_key = ?',
          variables: [Variable.withString(aliasKey)],
        )
        .getSingleOrNull();

    final correct = alias.read<int>('total_correct');
    final incorrect = alias.read<int>('total_incorrect');
    final shown = alias.read<int>('total_shown');
    final mergedCorrect = already?.read<int>('total_correct') ?? 0;
    final mergedIncorrect = already?.read<int>('total_incorrect') ?? 0;
    final mergedShown = already?.read<int>('total_shown') ?? 0;
    // Доливаем только то, чего ещё не вливали: сервер присылает ту же
    // строку-дубль повторно, со счётчиками не меньше прежних.
    final addCorrect = max(0, correct - mergedCorrect);
    final addIncorrect = max(0, incorrect - mergedIncorrect);
    final addShown = max(0, shown - mergedShown);
    final isLocalOnly =
        alias.read<String>('sync_state') == SyncState.pending.dbValue;
    // Учёт про дубль ещё не знает, а сервер знает: по политике дубль
    // только запоминается — оригинал уже может включать его ответы.
    final isBaseline =
        already == null &&
        !isLocalOnly &&
        syncedDuplicates == SyncedDuplicatePolicy.baselineOnly;

    if (!isBaseline && (addCorrect > 0 || addIncorrect > 0 || addShown > 0)) {
      await _addToOriginal(
        alias,
        original,
        correct: addCorrect,
        incorrect: addIncorrect,
        shown: addShown,
      );
    }

    final now = _seconds(DateTime.now());
    await _database.customStatement(
      'INSERT OR REPLACE INTO question_stats_alias_merges '
      '(alias_key, canonical_key, $_counterColumns, merged_at) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [
        aliasKey,
        original.questionKey,
        max(correct, mergedCorrect),
        max(incorrect, mergedIncorrect),
        max(shown, mergedShown),
        now,
      ],
    );
    await _database.customStatement(
      'DELETE FROM question_stats WHERE question_key = ?',
      [aliasKey],
    );
  }

  Future<void> _addToOriginal(
    QueryRow alias,
    _Original original, {
    required int correct,
    required int incorrect,
    required int shown,
  }) async {
    final now = _seconds(DateTime.now());
    final aliasAnsweredAt = alias.read<int?>('last_answered_at');
    final aliasShownAt = alias.read<int?>('last_shown_at');
    final aliasCreatedAt = alias.read<int>('created_at');
    final existing = await _database
        .customSelect(
          'SELECT streak, last_answered_at, last_shown_at, created_at '
          'FROM question_stats WHERE question_key = ?',
          variables: [Variable.withString(original.questionKey)],
        )
        .getSingleOrNull();

    if (existing == null) {
      // Вопрос проходили только перевёрнутым — строки оригинала ещё нет.
      await _database.customStatement(
        'INSERT INTO question_stats (question_key, front_text, back_text, '
        'streak, $_counterColumns, last_answered_at, last_shown_at, '
        'created_at, updated_at, sync_state) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          original.questionKey,
          original.frontText,
          original.backText,
          alias.read<int>('streak'),
          correct,
          incorrect,
          shown,
          aliasAnsweredAt,
          aliasShownAt,
          aliasCreatedAt,
          now,
          SyncState.pending.dbValue,
        ],
      );

      return;
    }

    final answeredAt = existing.read<int?>('last_answered_at');
    // Стрик — длина серии, складывать его нельзя: берём у той строки,
    // где ответ свежее.
    final isAliasFresher =
        aliasAnsweredAt != null &&
        (answeredAt == null || aliasAnsweredAt > answeredAt);

    await _database.customStatement(
      'UPDATE question_stats SET streak = ?, '
      'total_correct = total_correct + ?, '
      'total_incorrect = total_incorrect + ?, '
      'total_shown = total_shown + ?, '
      'last_answered_at = ?, last_shown_at = ?, created_at = ?, '
      'updated_at = ?, sync_state = ? WHERE question_key = ?',
      [
        if (isAliasFresher)
          alias.read<int>('streak')
        else
          existing.read<int>('streak'),
        correct,
        incorrect,
        shown,
        _latest(answeredAt, aliasAnsweredAt),
        _latest(existing.read<int?>('last_shown_at'), aliasShownAt),
        min(existing.read<int>('created_at'), aliasCreatedAt),
        now,
        // Счётчики выросли — серверу их надо дослать.
        SyncState.pending.dbValue,
        original.questionKey,
      ],
    );
  }

  /// Позднейшая из двух дат; `null` — «нет данных».
  int? _latest(int? first, int? second) {
    if (first == null) return second;
    if (second == null) return first;

    return max(first, second);
  }

  /// Дата в том виде, в каком drift хранит `DATETIME`, — unix-секунды.
  int _seconds(DateTime value) => value.millisecondsSinceEpoch ~/ 1000;
}

/// Вопрос-оригинал, в который вливается дубль.
class _Original {
  final String questionKey;
  final String frontText;
  final String backText;

  const _Original({
    required this.questionKey,
    required this.frontText,
    required this.backText,
  });
}
