import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/persistence/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

final _created = DateTime.utc(2026, 9);

/// База схемы 11: актуальная схема без таблицы слияний статистики (шаг 12)
/// и без колонок ручного порядка (шаг 13), с группой, тестом и связью
/// между ними.
Future<File> _createSchema11Database() async {
  final directory = Directory.systemTemp.createTempSync('karto4ki_v13_');
  final file = File('${directory.path}/v11.sqlite');

  final current = AppDatabase.forTesting(NativeDatabase(file));
  await current.groupsDatabase.insertGroup(
    TestGroupsCompanion.insert(
      id: 'group',
      title: 'Группа',
      createdAt: _created,
      updatedAt: _created,
    ),
  );
  await current.testsDatabase.insertTest(
    TestsCompanion.insert(
      id: 'test',
      title: 'Тест',
      type: 'tinder',
      createdAt: _created,
      updatedAt: _created,
    ),
  );
  await current.groupsDatabase.addTestToGroup('group', 'test');
  await current.close();

  raw.sqlite3.open(file.path)
    ..execute('DROP TABLE question_stats_alias_merges')
    ..execute('ALTER TABLE test_groups DROP COLUMN sort_order')
    ..execute('ALTER TABLE test_group_entries DROP COLUMN sort_order')
    ..execute('PRAGMA user_version = 11')
    ..close();

  return file;
}

Future<List<String>> _tableNames(AppDatabase database) => database
    .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
    .map((row) => row.read<String>('name'))
    .get();

Future<int> _userVersion(AppDatabase database) => database
    .customSelect('PRAGMA user_version')
    .map((row) => row.read<int>('user_version'))
    .getSingle();

void main() {
  test('свежая установка: схема 13 с таблицей слияний и порядком', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    await database.groupsDatabase.insertGroup(
      TestGroupsCompanion.insert(
        id: 'group',
        title: 'Группа',
        createdAt: _created,
        updatedAt: _created,
      ),
    );
    await database.groupsDatabase.saveGroupsOrder(['group']);
    final groups = await database.groupsDatabase.getAllGroups();

    expect(await _userVersion(database), 13);
    expect(
      await _tableNames(database),
      contains('question_stats_alias_merges'),
    );
    expect(groups.single.sortOrder, 0);
  });

  test('11 → 13: оба шага прошли, группы и связи на месте', () async {
    final file = await _createSchema11Database();
    final database = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(database.close);

    expect(
      await _tableNames(database),
      contains('question_stats_alias_merges'),
    );
    expect(await _userVersion(database), 13);

    final groups = await database.select(database.testGroups).get();
    final entries = await database.select(database.testGroupEntries).get();

    expect(groups.single.title, 'Группа');
    expect(groups.single.sortOrder, isNull);
    expect(entries.single.testId, 'test');
    expect(entries.single.sortOrder, isNull);
  });

  test(
    'порядок, сохранённый после миграции, переживает переоткрытие',
    () async {
      final file = await _createSchema11Database();
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.groupsDatabase.insertGroup(
        TestGroupsCompanion.insert(
          id: 'second',
          title: 'Вторая',
          createdAt: _created,
          updatedAt: _created,
        ),
      );
      await first.groupsDatabase.saveGroupsOrder(['second', 'group']);
      await first.close();

      final reopened = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(reopened.close);
      final groups = await reopened.groupsDatabase.getAllGroups();

      expect(groups.map((group) => group.id), ['second', 'group']);
    },
  );
}
