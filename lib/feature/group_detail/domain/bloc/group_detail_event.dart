part of 'group_detail_bloc.dart';

/// События экрана деталки группы.
@freezed
sealed class GroupDetailEvent with _$GroupDetailEvent {
  /// Загрузить данные группы.
  const factory GroupDetailEvent.started({
    required String groupId,
  }) = _GroupDetailEvent$Started;

  /// Добавить тест в группу.
  const factory GroupDetailEvent.testAdded({
    required String title,
    String? description,
  }) = _GroupDetailEvent$TestAdded;

  /// Убрать тест из группы.
  const factory GroupDetailEvent.testRemoved({
    required String testId,
  }) = _GroupDetailEvent$TestRemoved;

  /// Переименовать тест.
  const factory GroupDetailEvent.testRenamed({
    required String testId,
    required String title,
  }) = _GroupDetailEvent$TestRenamed;

  /// Обновить название группы.
  const factory GroupDetailEvent.titleUpdated({
    required String title,
  }) = _GroupDetailEvent$TitleUpdated;

  /// Обновить привязки теста к группам.
  const factory GroupDetailEvent.testGroupsUpdated({
    required String testId,
    required List<String> groupIds,
  }) = _GroupDetailEvent$TestGroupsUpdated;

  /// Войти в режим перетаскивания тестов.
  const factory GroupDetailEvent.reorderStarted() =
      _GroupDetailEvent$ReorderStarted;

  /// Тесты переставлены: [testIds] — новый черновой порядок.
  const factory GroupDetailEvent.reorderChanged({
    required List<String> testIds,
  }) = _GroupDetailEvent$ReorderChanged;

  /// Сохранить черновой порядок и выйти из режима.
  const factory GroupDetailEvent.reorderSaved() =
      _GroupDetailEvent$ReorderSaved;

  /// Выйти из режима без сохранения.
  const factory GroupDetailEvent.reorderCancelled() =
      _GroupDetailEvent$ReorderCancelled;
}
