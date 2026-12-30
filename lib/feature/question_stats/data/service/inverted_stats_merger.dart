import 'dart:math';

import 'package:drift/drift.dart';

import 'package:quizzerg/core/utils/answers_codec.dart';
import 'package:quizzerg/feature/question_stats/domain/util/question_key_normalizer.dart';
import 'package:quizzerg/feature/sync/domain/entity/sync_state.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/card_sides.dart';

/// Вливает статистику «перевёрнутых» вопросов в строки оригиналов.
///
/// Раньше инвертированное прохождение записывало карточку уже перевёрнутой,
/// и её `question_key` получался другим: в `question_stats` появлялась
/// вторая строка на тот же вопрос, а ответы в `test_attempt_answers` не
/// совпадали с карточками теста. Теперь ключ один, а старые строки-дубли
/// сливаются сюда.
///
/// Дубль — строка, ключа которой нет ни у одной карточки, но который
/// получается переворотом ровно одной карточки. Счётчики прибавляются к
/// оригиналу, строка-дубль удаляется. Сколько уже влито, помнит таблица
/// `question_stats_alias_merges`: сервер хранит дубль и может прислать его
/// снова, и тогда доливается только прирост. Поэтому повторный запуск
/// ничего не задваивает.
///
/// Запросы — сырой SQL с явными колонками: слияние вызывается из миграции
/// схемы, где сгенерированные классы таблиц могут оказаться новее базы.
class InvertedStatsMerger {
  static const _counterColumns = 'total_correct, total_incorrect, total_shown';

  final GeneratedDatabase _database;

  const InvertedStatsMerger(GeneratedDatabase database) : _database = database;

  /// Слить все дубли. Возвращает число влитых строк статистики.
  ///
  /// Вызывается перед каждым push статистики, поэтому поиск дублей — через
  /// `NOT IN`: у `cards.question_key` нет индекса, а под `IN` SQLite строит
  /// временный и не перебирает карточки на каждую строку.
  Future<int> mergeAll() => _database.transaction(() async {
    final orphanStats = await _database
        .customSelect(
          'SELECT question_key, streak, $_counterColumns, last_answered_at, '
          'last_shown_at, created_at FROM question_stats '
          'WHERE question_key NOT IN (SELECT question_key FROM cards)',
        )
        .get();
    final orphanAnswerKeys = await _database
        .customSelect(
          'SELECT DISTINCT question_key FROM test_attempt_answers '
          'WHERE question_key NOT IN (SELECT question_key FROM cards)',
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

      await _mergeStats(row, original);
      merged++;
    }

    var hasRewrittenAnswers = false;
    for (final key in orphanAnswerKeys) {
      final original = originals[key];
      if (original == null) continue;

      await _database.customStatement(
        'UPDATE test_attempt_answers SET question_key = ? '
        'WHERE question_key = ?',
        [original.questionKey, key],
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
  });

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

  Future<void> _mergeStats(QueryRow alias, _Original original) async {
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

    if (addCorrect > 0 || addIncorrect > 0 || addShown > 0) {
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
