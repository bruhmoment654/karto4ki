import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/groups_list/data/sync/group_sync_adapter.dart';
import 'package:quizzerg/feature/sync/domain/entity/sync_state.dart';
import 'package:quizzerg/persistence/database/app_database.dart';

final _created = DateTime.utc(2026, 9);

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase.forTesting(NativeDatabase.memory()));

  tearDown(() => database.close());

  Future<void> seedGroup(String id) => database.groupsDatabase.insertGroup(
    TestGroupsCompanion.insert(
      id: id,
      title: id,
      createdAt: _created,
      updatedAt: _created,
      syncState: Value(SyncState.synced.dbValue),
    ),
  );

  Future<void> seedTest(String id, {List<String> groups = const []}) async {
    await database.testsDatabase.insertTest(
      TestsCompanion.insert(
        id: id,
        title: id,
        type: 'tinder',
        createdAt: _created,
        updatedAt: _created,
      ),
    );
    for (final groupId in groups) {
      await database.groupsDatabase.addTestToGroup(groupId, id);
    }
  }

  Future<List<String>> groupIds() async => [
    for (final group in await database.groupsDatabase.getAllGroups()) group.id,
  ];

  group('порядок групп', () {
    test('без ручного порядка группы идут в порядке создания', () async {
      await seedGroup('b');
      await seedGroup('a');
      await seedGroup('c');

      expect(await groupIds(), ['b', 'a', 'c']);
    });

    test('сохранённый порядок читается, новая группа встаёт в конец', () async {
      await seedGroup('a');
      await seedGroup('b');
      await seedGroup('c');

      await database.groupsDatabase.saveGroupsOrder(['c', 'a', 'b']);
      await seedGroup('d');

      expect(await groupIds(), ['c', 'a', 'b', 'd']);
    });

    test('сохранение порядка не делает группу неотправленной', () async {
      await seedGroup('a');
      await seedGroup('b');

      await database.groupsDatabase.saveGroupsOrder(['b', 'a']);

      final rows = await database.groupsDatabase.getAllGroups();
      expect(rows.map((row) => row.syncState).toSet(), {
        SyncState.synced.dbValue,
      });
      expect(rows.map((row) => row.updatedAt.toUtc()).toSet(), {_created});
      expect(await database.groupsDatabase.countPendingGroups(), 0);
    });

    test('группа, пришедшая с сервера, не теряет позицию', () async {
      await seedGroup('a');
      await seedGroup('b');
      await database.groupsDatabase.saveGroupsOrder(['b', 'a']);

      await GroupSyncAdapter(
        groupsDatabase: database.groupsDatabase,
      ).applyUpsert('b', {
        'id': 'b',
        'title': 'Переименована на сервере',
        'testCount': 0,
        'createdAt': '2026-09-01T00:00:00.000Z',
        'updatedAt': '2026-09-02T00:00:00.000Z',
      });

      final rows = await database.groupsDatabase.getAllGroups();
      expect(rows.map((row) => row.id), ['b', 'a']);
      expect(rows.first.title, 'Переименована на сервере');
    });
  });

  group('порядок тестов в группе', () {
    setUp(() async {
      await seedGroup('g');
      await seedGroup('other');
      await seedTest('t1', groups: ['g']);
      await seedTest('t2', groups: ['g', 'other']);
      await seedTest('t3', groups: ['g']);
    });

    Future<List<String>> testIds(String groupId) =>
        database.groupsDatabase.getTestIdsByGroupId(groupId);

    test('без ручного порядка тесты идут как раньше — по id', () async {
      expect(await testIds('g'), ['t1', 't2', 't3']);
    });

    test('сохранённый порядок читается, новый тест встаёт в конец', () async {
      await database.groupsDatabase.saveTestsOrder('g', ['t3', 't1', 't2']);
      await seedTest('t0', groups: ['g']);

      expect(await testIds('g'), ['t3', 't1', 't2', 't0']);
    });

    test('порядок в одной группе не трогает другую', () async {
      await seedTest('t4', groups: ['other']);

      await database.groupsDatabase.saveTestsOrder('g', ['t3', 't2', 't1']);

      expect(await testIds('other'), ['t2', 't4']);
    });

    test('обновление групп теста не стирает его позицию', () async {
      await database.groupsDatabase.saveTestsOrder('g', ['t3', 't2', 't1']);

      // Так связи теста применяет pull с сервера и диалог «в группы».
      await database.groupsDatabase.updateTestGroups('t3', ['g', 'other']);
      await database.groupsDatabase.updateTestGroups('t2', ['g']);

      expect(await testIds('g'), ['t3', 't2', 't1']);
      expect(await testIds('other'), ['t3']);
    });

    test('обновление групп теста снимает лишние связи', () async {
      await database.groupsDatabase.updateTestGroups('t2', []);

      expect(await testIds('g'), ['t1', 't3']);
      expect(await testIds('other'), isEmpty);
    });
  });
}
