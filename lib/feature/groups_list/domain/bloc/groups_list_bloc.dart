import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:quizzerg/core/feature/core/entity/result.dart';
import 'package:quizzerg/core/feature/core/exension/string_title_x.dart';
import 'package:quizzerg/core/feature/core/failure.dart';
import 'package:quizzerg/core/feature/core/failures/unknown_failure.dart';
import 'package:quizzerg/feature/groups_list/domain/entity/test_group_entity.dart';
import 'package:quizzerg/feature/groups_list/domain/repository/i_groups_list_repository.dart';
import 'package:quizzerg/feature/groups_list/domain/service/manual_order.dart';
import 'package:quizzerg/feature/sync/domain/repository/i_sync_signal_repository.dart';
import 'package:rxdart/rxdart.dart';

part 'groups_list_bloc.freezed.dart';
part 'groups_list_event.dart';
part 'groups_list_state.dart';

/// BLoC для экрана списка групп.
final class GroupsListBloc extends Bloc<GroupsListEvent, GroupsListState> {
  final IGroupsListRepository _repository;
  final ISyncSignalRepository _syncSignal;
  StreamSubscription<void>? _changesSubscription;

  GroupsListBloc({
    required IGroupsListRepository repository,
    required ISyncSignalRepository syncSignal,
  })  : _repository = repository,
        _syncSignal = syncSignal,
        super(const GroupsListState.loading()) {
    on<GroupsListEvent>(
      (event, emit) => switch (event) {
        _GroupsListEvent$Started() => _onStarted(event, emit),
        _GroupsListEvent$GroupAdded() => _onGroupAdded(event, emit),
        _GroupsListEvent$GroupRenamed() => _onGroupRenamed(event, emit),
        _GroupsListEvent$GroupDeleted() => _onGroupDeleted(event, emit),
        _GroupsListEvent$ReorderStarted() => _onReorderStarted(event, emit),
        _GroupsListEvent$ReorderChanged() => _onReorderChanged(event, emit),
        _GroupsListEvent$ReorderSaved() => _onReorderSaved(event, emit),
        _GroupsListEvent$ReorderCancelled() =>
          _onReorderCancelled(event, emit),
      },
    );

    _changesSubscription = _repository.groupChanges
        .skip(1)
        .debounceTime(const Duration(milliseconds: 300))
        .listen((_) => add(const GroupsListEvent.started()));
  }

  Future<void> _onStarted(
    _GroupsListEvent$Started event,
    Emitter<GroupsListState> emit,
  ) async {
    if (state is! GroupsListState$Loaded) {
      emit(const GroupsListState.loading());
    }

    final result = await _repository.getGroups();
    switch (result) {
      case ResultOk(:final data):
        emit(_loaded(data));
      case ResultFailed(:final error, :final stackTrace):
        emit(GroupsListState.error(
          failure: UnknownFailure.fromException(error, stackTrace),
        ));
    }
  }

  Future<void> _onGroupAdded(
    _GroupsListEvent$GroupAdded event,
    Emitter<GroupsListState> emit,
  ) async {
    final addResult = await _repository.addGroup(
      title: event.title.toCapitalized,
    );
    switch (addResult) {
      case ResultOk():
        _syncSignal.notifyLocalMutation();
        final groupsResult = await _repository.getGroups();
        switch (groupsResult) {
          case ResultOk(:final data):
            emit(_loaded(data));
          case ResultFailed(:final error, :final stackTrace):
            emit(GroupsListState.error(
              failure: UnknownFailure.fromException(error, stackTrace),
            ));
        }
      case ResultFailed(:final error, :final stackTrace):
        emit(GroupsListState.error(
          failure: UnknownFailure.fromException(error, stackTrace),
        ));
    }
  }

  Future<void> _onGroupRenamed(
    _GroupsListEvent$GroupRenamed event,
    Emitter<GroupsListState> emit,
  ) async {
    final renameResult = await _repository.renameGroup(
      groupId: event.groupId,
      title: event.title.toCapitalized,
    );
    switch (renameResult) {
      case ResultOk():
        _syncSignal.notifyLocalMutation();
        final groupsResult = await _repository.getGroups();
        switch (groupsResult) {
          case ResultOk(:final data):
            emit(_loaded(data));
          case ResultFailed(:final error, :final stackTrace):
            emit(GroupsListState.error(
              failure: UnknownFailure.fromException(error, stackTrace),
            ));
        }
      case ResultFailed(:final error, :final stackTrace):
        emit(GroupsListState.error(
          failure: UnknownFailure.fromException(error, stackTrace),
        ));
    }
  }

  Future<void> _onGroupDeleted(
    _GroupsListEvent$GroupDeleted event,
    Emitter<GroupsListState> emit,
  ) async {
    final deleteResult = await _repository.deleteGroup(event.groupId);
    switch (deleteResult) {
      case ResultOk():
        _syncSignal.notifyLocalMutation();
        final groupsResult = await _repository.getGroups();
        switch (groupsResult) {
          case ResultOk(:final data):
            emit(_loaded(data));
          case ResultFailed(:final error, :final stackTrace):
            emit(GroupsListState.error(
              failure: UnknownFailure.fromException(error, stackTrace),
            ));
        }
      case ResultFailed(:final error, :final stackTrace):
        emit(GroupsListState.error(
          failure: UnknownFailure.fromException(error, stackTrace),
        ));
    }
  }

  void _onReorderStarted(
    _GroupsListEvent$ReorderStarted event,
    Emitter<GroupsListState> emit,
  ) {
    final current = state;
    if (current is! GroupsListState$Loaded || current.groups.length < 2) return;

    emit(current.copyWith(isReordering: true));
  }

  void _onReorderChanged(
    _GroupsListEvent$ReorderChanged event,
    Emitter<GroupsListState> emit,
  ) {
    final current = state;
    if (current is! GroupsListState$Loaded || !current.isReordering) return;

    emit(
      current.copyWith(
        groups: ManualOrder.apply(
          current.groups,
          event.groupIds,
          (group) => group.id,
        ),
      ),
    );
  }

  /// Порядок локальный и на сервер не уходит, поэтому синхронизацию
  /// сохранение не будит.
  Future<void> _onReorderSaved(
    _GroupsListEvent$ReorderSaved event,
    Emitter<GroupsListState> emit,
  ) async {
    final current = state;
    if (current is! GroupsListState$Loaded || !current.isReordering) return;

    final result = await _repository.saveGroupsOrder(
      current.groups.map((group) => group.id).toList(),
    );
    switch (result) {
      case ResultOk():
        final latest = state;
        if (latest is GroupsListState$Loaded) {
          emit(latest.copyWith(isReordering: false));
        }
      case ResultFailed(:final error, :final stackTrace):
        emit(GroupsListState.error(
          failure: UnknownFailure.fromException(error, stackTrace),
        ));
    }
  }

  /// Отмена возвращает сохранённый порядок — список перечитывается из базы.
  Future<void> _onReorderCancelled(
    _GroupsListEvent$ReorderCancelled event,
    Emitter<GroupsListState> emit,
  ) async {
    final current = state;
    if (current is! GroupsListState$Loaded || !current.isReordering) return;

    final result = await _repository.getGroups();
    switch (result) {
      case ResultOk(:final data):
        emit(GroupsListState.loaded(groups: data));
      case ResultFailed(:final error, :final stackTrace):
        emit(GroupsListState.error(
          failure: UnknownFailure.fromException(error, stackTrace),
        ));
    }
  }

  /// Свежий список из базы. В режиме перетаскивания черновой порядок
  /// сохраняется: фоновая перезагрузка (синхронизация, прогресс) не должна
  /// сбрасывать то, что пользователь уже расставил.
  GroupsListState _loaded(List<TestGroupEntity> groups) {
    final current = state;
    if (current is! GroupsListState$Loaded || !current.isReordering) {
      return GroupsListState.loaded(groups: groups);
    }

    return current.copyWith(
      groups: ManualOrder.apply(
        groups,
        current.groups.map((group) => group.id).toList(),
        (group) => group.id,
      ),
    );
  }

  @override
  Future<void> close() {
    _changesSubscription?.cancel();
    return super.close();
  }
}
