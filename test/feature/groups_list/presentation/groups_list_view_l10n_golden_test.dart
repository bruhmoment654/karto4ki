import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/groups_list/domain/bloc/groups_list_bloc.dart';
import 'package:quizzerg/feature/groups_list/domain/entity/test_group_entity.dart';
import 'package:quizzerg/feature/groups_list/presentation/groups_list_screen.dart';
import 'package:quizzerg/feature/groups_list/presentation/groups_list_view.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/study_progress_entity.dart';
import 'package:quizzerg/feature/sync/domain/bloc/sync_bloc.dart';
import 'package:quizzerg/feature/test_execution/domain/bloc/active_session_bloc.dart';
import 'package:quizzerg/feature/test_execution/domain/entity/active_session_launch_params.dart';
import 'package:quizzerg/feature/test_execution/domain/entity/active_test_session.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/test_session.dart';
import 'package:quizzerg/feature/tinder_test/domain/mixup/mixup_algorithm.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_locales.dart';

class _MockViewModel implements IGroupsListViewModel {
  _MockViewModel({required List<TestGroupEntity> groups})
    : groupsListState = FakeStateStreamable(
        GroupsListState.loaded(groups: groups),
      );

  @override
  final StateStreamable<GroupsListState> groupsListState;

  @override
  final StateStreamable<SyncState> syncState = const FakeStateStreamable(
    SyncState(status: SyncStatus.synced()),
  );

  @override
  final StateStreamable<ActiveSessionState> activeSessionState =
      FakeStateStreamable(ActiveSessionState.available(session: _session));

  @override
  void onSyncBadgeTap() {}

  @override
  void onSignInTap() {}

  @override
  void onSessionResumeTap(ActiveTestSession session) {}

  @override
  void onSessionDismissTap() {}

  @override
  void onAddGroupPressed() {}

  @override
  void onReorderPressed() {}

  @override
  void onReorderDonePressed() {}

  @override
  void onReorderCancelled() {}

  @override
  void onGroupsReordered(List<String> groupIds) {}

  @override
  void onGroupTapped(TestGroupEntity group) {}

  @override
  void onGroupDeletePressed(TestGroupEntity group) {}

  @override
  void onGroupLongPressed(TestGroupEntity group) {}
}

final _created = DateTime(2026, 9);

final _session = ActiveTestSession(
  session: TestSession(
    testId: 'test',
    cards: [
      for (var i = 0; i < 70; i++)
        CardEntity(
          id: 'card-$i',
          testId: 'test',
          front: 'q$i',
          answers: ['a$i'],
          createdAt: _created,
          updatedAt: _created,
        ),
    ],
    currentIndex: 24,
    results: const [],
    startedAt: _created,
  ),
  params: const ActiveSessionLaunchParams(
    swapSides: false,
    answerIndex: 0,
    mixup: true,
    mixupMin: 1,
    mixupMax: 5,
    algorithm: MixupAlgorithm.scoring,
    groupId: 'group',
  ),
  testTitle: 'Test 21-40',
  updatedAt: _created,
);

TestGroupEntity _group(
  String title, {
  required int testCount,
  StudyProgressEntity progress = StudyProgressEntity.empty,
}) => TestGroupEntity(
  id: title,
  title: title,
  createdAt: _created,
  updatedAt: _created,
  testCount: testCount,
  progress: progress,
);

DateTime _daysAgo(int days) => DateTime.now().subtract(Duration(days: days));

/// Все подписи карточки группы: слабые, новые, «занимались …», без тестов.
final _groups = [
  _group(
    'Kanji',
    testCount: 10,
    progress: StudyProgressEntity(
      newCount: 20,
      learningCount: 40,
      masteredCount: 124,
      weakCount: 16,
      accuracy: 0.78,
      lastStudiedAt: _daysAgo(2),
    ),
  ),
  _group(
    'Lexica',
    testCount: 1,
    progress: StudyProgressEntity(
      learningCount: 30,
      masteredCount: 90,
      accuracy: 0.94,
      lastStudiedAt: _daysAgo(0),
    ),
  ),
  _group(
    'Grammatics',
    testCount: 3,
    progress: const StudyProgressEntity(newCount: 60),
  ),
  _group('Phrases', testCount: 0),
];

/// Волна прогресса бежит бесконечно, а `zolotoTest` ждёт `pumpAndSettle`:
/// тикеры выключены, анимации — в reduced-motion.
Widget _screen() => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: TickerMode(
      enabled: false,
      child: GroupsListView(viewModel: _MockViewModel(groups: _groups)),
    ),
  ),
);

/// Главный экран на английском и французском: длина строк в шапке, карточке
/// «Продолжить тест» и подписях групп.
void main() {
  for (final locale in goldenLocales) {
    Zoloto.zolotoTest(
      'groups_list_l10n_${locale.languageCode}',
      widgetBuilder: (context, tester, testCase) =>
          goldenLocalized(locale, _screen()),
      testHeight: const TestHeight.fixed(1100),
    );
  }
}
