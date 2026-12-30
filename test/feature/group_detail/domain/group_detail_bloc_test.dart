import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/core/feature/core/entity/request_operation.dart';
import 'package:quizzerg/core/feature/core/entity/result.dart';
import 'package:quizzerg/feature/group_detail/domain/bloc/group_detail_bloc.dart';
import 'package:quizzerg/feature/group_detail/domain/repository/i_group_detail_repository.dart';
import 'package:quizzerg/feature/groups_list/domain/entity/test_group_entity.dart';
import 'package:quizzerg/feature/sync/domain/repository/i_sync_signal_repository.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_type.dart';

const _groupId = 'group';
final _created = DateTime.utc(2026, 9);

TestEntity _test(String id) => TestEntity(
  id: id,
  title: id,
  type: TestType.tinder,
  createdAt: _created,
  updatedAt: _created,
);

void main() {
  late _FakeGroupDetailRepository repository;
  late _FakeSyncSignal syncSignal;
  late GroupDetailBloc bloc;

  List<String> ids() => [for (final test in bloc.state.testsOrEmpty) test.id];

  Future<void> send(GroupDetailEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  setUp(() async {
    repository = _FakeGroupDetailRepository(['a', 'b', 'c']);
    syncSignal = _FakeSyncSignal();
    bloc = GroupDetailBloc(repository: repository, syncSignal: syncSignal);
    await send(const GroupDetailEvent.started(groupId: _groupId));
  });

  tearDown(() => bloc.close());

  test('вход в режим перетаскивания не меняет порядок', () async {
    await send(const GroupDetailEvent.reorderStarted());

    expect(bloc.state.isReorderingOrFalse, isTrue);
    expect(ids(), ['a', 'b', 'c']);
  });

  test('перестановка меняет черновик и не пишет в базу', () async {
    await send(const GroupDetailEvent.reorderStarted());

    await send(const GroupDetailEvent.reorderChanged(testIds: ['b', 'c', 'a']));

    expect(ids(), ['b', 'c', 'a']);
    expect(repository.savedOrders, isEmpty);
  });

  test('сохранение пишет порядок тестов группы и выходит из режима', () async {
    await send(const GroupDetailEvent.reorderStarted());
    await send(const GroupDetailEvent.reorderChanged(testIds: ['b', 'c', 'a']));

    await send(const GroupDetailEvent.reorderSaved());

    expect(repository.savedGroupIds, [_groupId]);
    expect(repository.savedOrders, [
      ['b', 'c', 'a'],
    ]);
    expect(bloc.state.isReorderingOrFalse, isFalse);
    expect(ids(), ['b', 'c', 'a']);
    // Порядок локальный — синхронизацию он не будит.
    expect(syncSignal.notifications, 0);
  });

  test('отмена возвращает сохранённый порядок и ничего не пишет', () async {
    await send(const GroupDetailEvent.reorderStarted());
    await send(const GroupDetailEvent.reorderChanged(testIds: ['b', 'c', 'a']));

    await send(const GroupDetailEvent.reorderCancelled());

    expect(bloc.state.isReorderingOrFalse, isFalse);
    expect(ids(), ['a', 'b', 'c']);
    expect(repository.savedOrders, isEmpty);
  });

  test('удаление теста в режиме не сбрасывает черновик', () async {
    await send(const GroupDetailEvent.reorderStarted());
    await send(const GroupDetailEvent.reorderChanged(testIds: ['b', 'c', 'a']));

    await send(const GroupDetailEvent.testRemoved(testId: 'c'));

    expect(bloc.state.isReorderingOrFalse, isTrue);
    expect(ids(), ['b', 'a']);
  });
}

class _FakeGroupDetailRepository implements IGroupDetailRepository {
  /// Порядок тестов группы «в базе».
  List<String> stored;
  final List<String> savedGroupIds = [];
  final List<List<String>> savedOrders = [];

  _FakeGroupDetailRepository(this.stored);

  TestGroupEntity get _group => TestGroupEntity(
    id: _groupId,
    title: _groupId,
    createdAt: _created,
    updatedAt: _created,
    testCount: stored.length,
  );

  @override
  Stream<void> get groupChanges => const Stream.empty();

  @override
  RequestOperation<TestGroupEntity?> getGroupById(String groupId) async =>
      Result.ok(_group);

  @override
  RequestOperation<List<TestEntity>> getTestsByGroupId(String groupId) async =>
      Result.ok(stored.map(_test).toList());

  @override
  RequestOperation<List<TestGroupEntity>> getAllGroups() async =>
      Result.ok([_group]);

  @override
  RequestOperation<Map<String, List<String>>> getGroupIdsForTests(
    List<String> testIds,
  ) async => Result.ok({
    for (final id in testIds) id: [_groupId],
  });

  @override
  RequestOperation<void> saveTestsOrder({
    required String groupId,
    required List<String> testIds,
  }) async {
    savedGroupIds.add(groupId);
    savedOrders.add(testIds);
    stored = testIds;

    return const Result.ok(null);
  }

  @override
  RequestOperation<void> removeTestFromGroup({
    required String groupId,
    required String testId,
  }) async {
    stored = [...stored]..remove(testId);

    return const Result.ok(null);
  }

  @override
  RequestOperation<void> addTestToGroup({
    required String groupId,
    required String title,
    String? description,
  }) => throw UnimplementedError();

  @override
  RequestOperation<void> renameTest({
    required String testId,
    required String title,
  }) => throw UnimplementedError();

  @override
  RequestOperation<void> updateGroupTitle({
    required String groupId,
    required String title,
  }) => throw UnimplementedError();

  @override
  RequestOperation<void> updateTestGroups({
    required String testId,
    required List<String> groupIds,
  }) => throw UnimplementedError();
}

class _FakeSyncSignal implements ISyncSignalRepository {
  int notifications = 0;

  @override
  Stream<void> get localMutations => const Stream.empty();

  @override
  void notifyLocalMutation() => notifications++;
}
