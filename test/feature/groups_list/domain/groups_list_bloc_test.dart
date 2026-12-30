import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/core/feature/core/entity/request_operation.dart';
import 'package:quizzerg/core/feature/core/entity/result.dart';
import 'package:quizzerg/feature/groups_list/domain/bloc/groups_list_bloc.dart';
import 'package:quizzerg/feature/groups_list/domain/entity/test_group_entity.dart';
import 'package:quizzerg/feature/groups_list/domain/repository/i_groups_list_repository.dart';
import 'package:quizzerg/feature/sync/domain/repository/i_sync_signal_repository.dart';

final _created = DateTime.utc(2026, 9);

TestGroupEntity _group(String id) => TestGroupEntity(
  id: id,
  title: id,
  createdAt: _created,
  updatedAt: _created,
  testCount: 0,
);

void main() {
  late _FakeGroupsRepository repository;
  late _FakeSyncSignal syncSignal;
  late GroupsListBloc bloc;

  List<String> ids() => [
    for (final group in bloc.state.groupsOrEmpty) group.id,
  ];

  Future<void> send(GroupsListEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  setUp(() async {
    repository = _FakeGroupsRepository(['a', 'b', 'c']);
    syncSignal = _FakeSyncSignal();
    bloc = GroupsListBloc(repository: repository, syncSignal: syncSignal);
    await send(const GroupsListEvent.started());
  });

  tearDown(() => bloc.close());

  test('вход в режим перетаскивания не меняет порядок', () async {
    await send(const GroupsListEvent.reorderStarted());

    expect(bloc.state.isReorderingOrFalse, isTrue);
    expect(ids(), ['a', 'b', 'c']);
  });

  test('с одной группой режим не включается', () async {
    repository.stored = ['a'];
    await send(const GroupsListEvent.started());

    await send(const GroupsListEvent.reorderStarted());

    expect(bloc.state.isReorderingOrFalse, isFalse);
  });

  test('перестановка меняет черновик и не пишет в базу', () async {
    await send(const GroupsListEvent.reorderStarted());

    await send(const GroupsListEvent.reorderChanged(groupIds: ['c', 'a', 'b']));

    expect(ids(), ['c', 'a', 'b']);
    expect(repository.savedOrders, isEmpty);
  });

  test('вне режима перестановка игнорируется', () async {
    await send(const GroupsListEvent.reorderChanged(groupIds: ['c', 'a', 'b']));

    expect(ids(), ['a', 'b', 'c']);
  });

  test('сохранение пишет порядок и выходит из режима', () async {
    await send(const GroupsListEvent.reorderStarted());
    await send(const GroupsListEvent.reorderChanged(groupIds: ['c', 'a', 'b']));

    await send(const GroupsListEvent.reorderSaved());

    expect(repository.savedOrders, [
      ['c', 'a', 'b'],
    ]);
    expect(bloc.state.isReorderingOrFalse, isFalse);
    expect(ids(), ['c', 'a', 'b']);
    // Порядок локальный — синхронизацию он не будит.
    expect(syncSignal.notifications, 0);
  });

  test('отмена возвращает сохранённый порядок и ничего не пишет', () async {
    await send(const GroupsListEvent.reorderStarted());
    await send(const GroupsListEvent.reorderChanged(groupIds: ['c', 'a', 'b']));

    await send(const GroupsListEvent.reorderCancelled());

    expect(bloc.state.isReorderingOrFalse, isFalse);
    expect(ids(), ['a', 'b', 'c']);
    expect(repository.savedOrders, isEmpty);
  });

  test('перезагрузка списка не сбрасывает черновик', () async {
    await send(const GroupsListEvent.reorderStarted());
    await send(const GroupsListEvent.reorderChanged(groupIds: ['c', 'a', 'b']));
    // Синхронизация принесла новую группу и убрала одну из старых.
    repository.stored = ['a', 'c', 'd'];

    await send(const GroupsListEvent.started());

    expect(bloc.state.isReorderingOrFalse, isTrue);
    expect(ids(), ['c', 'a', 'd']);
  });
}

class _FakeGroupsRepository implements IGroupsListRepository {
  /// Порядок групп «в базе».
  List<String> stored;
  final List<List<String>> savedOrders = [];

  _FakeGroupsRepository(this.stored);

  @override
  Stream<void> get groupChanges => const Stream.empty();

  @override
  RequestOperation<List<TestGroupEntity>> getGroups() async =>
      Result.ok(stored.map(_group).toList());

  @override
  RequestOperation<void> saveGroupsOrder(List<String> groupIds) async {
    savedOrders.add(groupIds);
    stored = groupIds;

    return const Result.ok(null);
  }

  @override
  RequestOperation<void> addGroup({required String title}) =>
      throw UnimplementedError();

  @override
  RequestOperation<void> renameGroup({
    required String groupId,
    required String title,
  }) => throw UnimplementedError();

  @override
  RequestOperation<void> deleteGroup(String groupId) =>
      throw UnimplementedError();

  @override
  RequestOperation<void> updateTestGroups({
    required String testId,
    required List<String> groupIds,
  }) => throw UnimplementedError();

  @override
  RequestOperation<List<String>> getGroupIdsForTest(String testId) =>
      throw UnimplementedError();
}

class _FakeSyncSignal implements ISyncSignalRepository {
  int notifications = 0;

  @override
  Stream<void> get localMutations => const Stream.empty();

  @override
  void notifyLocalMutation() => notifications++;
}
