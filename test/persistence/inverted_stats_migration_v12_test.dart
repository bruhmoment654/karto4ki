import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/question_stats/data/service/inverted_stats_merger.dart';
import 'package:quizzerg/persistence/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

const _originalKey = 'cat\x1Fкот';
const _invertedKey = 'кот\x1Fcat';

/// База схемы 11: без таблицы учёта слияний, с задвоенной статистикой
/// от инвертированного прохождения.
Future<File> _createSchema11Database() async {
  final directory = Directory.systemTemp.createTempSync('karto4ki_v12_');
  final file = File('${directory.path}/v11.sqlite');

  final current = AppDatabase.forTesting(NativeDatabase(file));
  await current.customSelect('SELECT 1').get();
  await current.close();

  const statsColumns =
      '(question_key, front_text, back_text, streak, total_correct, '
      'total_incorrect, total_shown, last_answered_at, last_shown_at, '
      'created_at, updated_at, sync_state)';

  raw.sqlite3.open(file.path)
    ..execute('DROP TABLE question_stats_alias_merges')
    ..execute(
      'INSERT INTO tests (id, title, type, created_at, updated_at) '
      "VALUES ('test', 'Тест', 'tinder', 100, 100)",
    )
    ..execute(
      'INSERT INTO cards (id, test_id, front, answers, question_key, '
      "created_at, updated_at) VALUES ('1', 'test', 'cat', '[\"кот\"]', "
      "'$_originalKey', 100, 100)",
    )
    ..execute(
      'INSERT INTO question_stats $statsColumns '
      "VALUES ('$_originalKey', 'cat', 'кот', 3, 3, 1, 4, 200, 200, 100, "
      "200, 'synced')",
    )
    ..execute(
      'INSERT INTO question_stats $statsColumns '
      "VALUES ('$_invertedKey', 'кот', 'cat', -1, 2, 1, 3, 300, 300, 150, "
      "300, 'synced')",
    )
    ..execute(
      'INSERT INTO test_attempts (id, test_id, started_at, completed_at, '
      "total, correct, mixup, swap_sides) VALUES ('a1', 'test', 100, 200, "
      "1, 1, 0, 0), ('a2', 'test', 250, 300, 1, 0, 0, 1)",
    )
    ..execute(
      'INSERT INTO test_attempt_answers (attempt_id, question_key, '
      "is_correct) VALUES ('a1', '$_originalKey', 1), "
      "('a2', '$_invertedKey', 0)",
    )
    ..execute('PRAGMA user_version = 11')
    ..close();

  return file;
}

void main() {
  test('11 → 12: дубли инверсии слиты, прохождения и ответы целы', () async {
    final file = await _createSchema11Database();
    final database = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(database.close);

    final stats = await database.questionStatsDatabase.getAllStats();
    final attempts = await database.select(database.testAttempts).get();
    final answers = await database.select(database.testAttemptAnswers).get();
    final merges = await database
        .select(database.questionStatsAliasMerges)
        .get();

    final merged = stats.single;
    expect(merged.questionKey, _originalKey);
    expect(merged.totalCorrect, 5);
    expect(merged.totalIncorrect, 2);
    expect(merged.totalShown, 7);
    expect(merged.streak, -1);
    expect(merged.syncState, 'pending');

    expect(attempts, hasLength(2));
    expect(answers.map((answer) => answer.questionKey), [
      _originalKey,
      _originalKey,
    ]);
    final merge = merges.firstWhere((row) => row.aliasKey == _invertedKey);
    expect(merge.totalShown, 3);
    // Момент исправления: после него постоянное слияние новые строки
    // не трогает.
    expect(
      merges.map((row) => row.aliasKey),
      contains(InvertedStatsMerger.fixAppliedKey),
    );
  });
}
