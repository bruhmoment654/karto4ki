part of 'groups_list_bloc.dart';

/// События экрана списка групп.
@freezed
sealed class GroupsListEvent with _$GroupsListEvent {
  /// Загрузить список групп.
  const factory GroupsListEvent.started() = _GroupsListEvent$Started;

  /// Добавить новую группу.
  const factory GroupsListEvent.groupAdded({
    required String title,
  }) = _GroupsListEvent$GroupAdded;

  /// Переименовать группу.
  const factory GroupsListEvent.groupRenamed({
    required String groupId,
    required String title,
  }) = _GroupsListEvent$GroupRenamed;

  /// Удалить группу.
  const factory GroupsListEvent.groupDeleted({
    required String groupId,
  }) = _GroupsListEvent$GroupDeleted;

  /// Войти в режим перетаскивания.
  const factory GroupsListEvent.reorderStarted() =
      _GroupsListEvent$ReorderStarted;

  /// Группы переставлены: [groupIds] — новый черновой порядок.
  const factory GroupsListEvent.reorderChanged({
    required List<String> groupIds,
  }) = _GroupsListEvent$ReorderChanged;

  /// Сохранить черновой порядок и выйти из режима.
  const factory GroupsListEvent.reorderSaved() = _GroupsListEvent$ReorderSaved;

  /// Выйти из режима без сохранения.
  const factory GroupsListEvent.reorderCancelled() =
      _GroupsListEvent$ReorderCancelled;
}
