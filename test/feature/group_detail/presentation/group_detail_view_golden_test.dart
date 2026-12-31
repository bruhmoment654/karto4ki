import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/group_detail/domain/bloc/group_detail_bloc.dart';
import 'package:quizzerg/feature/group_detail/presentation/group_detail_screen.dart';
import 'package:quizzerg/feature/group_detail/presentation/group_detail_view.dart';
import 'package:quizzerg/feature/groups_list/domain/entity/test_group_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/study_progress_entity.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_type.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_locales.dart';
import '../../../util/static_gif_bundle.dart';

class _MockViewModel implements IGroupDetailViewModel {
  _MockViewModel(GroupDetailState state)
    : groupDetailState = FakeStateStreamable(state);

  @override
  final StateStreamable<GroupDetailState> groupDetailState;

  @override
  final ValueListenable<Set<String>> removedTestIds = ValueNotifier(const {});

  @override
  void onBackPressed() {}

  @override
  void onAddTestPressed() {}

  @override
  void onTestTapped(TestEntity test) {}

  @override
  void onTestLongPressed(TestEntity test) {}

  @override
  void onTestRemovePressed(TestEntity test) {}

  @override
  void onEditTitlePressed() {}

  @override
  void onSettingsPressed() {}

  @override
  void onReorderDonePressed() {}

  @override
  void onReorderCancelled() {}

  @override
  void onTestsReordered(List<String> testIds) {}
}

final _created = DateTime(2026, 9);

const _progress = StudyProgressEntity(
  newCount: 20,
  learningCount: 40,
  masteredCount: 124,
  weakCount: 16,
  accuracy: 0.78,
);

final _tests = [
  TestEntity(
    id: 'test-1',
    title: 'Test 1-20',
    type: TestType.tinder,
    createdAt: _created,
    updatedAt: _created,
    questionCount: 20,
    progress: const StudyProgressEntity(masteredCount: 20, accuracy: 0.96),
  ),
  TestEntity(
    id: 'test-2',
    title: 'Test 21-40',
    type: TestType.tinder,
    createdAt: _created,
    updatedAt: _created,
    questionCount: 20,
    progress: const StudyProgressEntity(
      newCount: 2,
      learningCount: 12,
      masteredCount: 3,
      weakCount: 3,
      accuracy: 0.72,
    ),
  ),
];

GroupDetailState _state({
  String title = 'Kanji',
  StudyProgressEntity progress = _progress,
  bool isReordering = false,
}) {
  final group = TestGroupEntity(
    id: 'group',
    title: title,
    createdAt: _created,
    updatedAt: _created,
    testCount: _tests.length,
    progress: progress,
  );

  return GroupDetailState.loaded(
    group: group,
    tests: _tests,
    allGroups: [group],
    groupIdsByTest: const {},
    isReordering: isReordering,
  );
}

/// Волна процента в шапке бежит бесконечно, а `zolotoTest` ждёт
/// `pumpAndSettle`: в reduced-motion она стоит, числа сразу конечные.
Widget _view(GroupDetailState state, {ThemeData? theme}) => Builder(
  builder: (context) {
    final content = MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      // GIF в шапке планирует кадры бесконечно — подменён заглушкой.
      child: withStaticGifs(GroupDetailView(viewModel: _MockViewModel(state))),
    );

    return theme == null ? content : Theme(data: theme, child: content);
  },
);

void main() {
  // С данными: тёмная цветная — тема конфигурации тестов.
  Zoloto.zolotoTest(
    'group_detail_view_dark',
    widgetBuilder: (context, tester, testCase) => _view(_state()),
  );

  Zoloto.zolotoTest(
    'group_detail_view_light',
    widgetBuilder: (context, tester, testCase) =>
        _view(_state(), theme: AppTheme.light()),
  );

  Zoloto.zolotoTest(
    'group_detail_view_monochrome',
    widgetBuilder: (context, tester, testCase) => _view(
      _state(),
      theme: AppTheme.dark(palette: const MonochromePalette()),
    ),
  );

  // Точности ещё нет: процента в шапке нет вовсе.
  Zoloto.zolotoTest(
    'group_detail_view_no_accuracy',
    widgetBuilder: (context, tester, testCase) =>
        _view(_state(progress: const StudyProgressEntity(newCount: 60))),
  );

  // Режим порядка: подсказка и «Готово», процент скрыт.
  Zoloto.zolotoTest(
    'group_detail_view_reordering',
    widgetBuilder: (context, tester, testCase) =>
        _view(_state(isReordering: true)),
  );

  // Длинное название обрезается, процент остаётся на месте.
  Zoloto.zolotoTest(
    'group_detail_view_long_title',
    widgetBuilder: (context, tester, testCase) => _view(
      _state(
        title: 'Японские иероглифы для экзамена JLPT N3 и повседневной речи',
        progress: const StudyProgressEntity(
          newCount: 1200,
          learningCount: 340,
          masteredCount: 2150,
          weakCount: 87,
          accuracy: 1,
        ),
      ),
    ),
  );

  for (final locale in goldenLocales) {
    Zoloto.zolotoTest(
      'group_detail_view_${locale.languageCode}',
      widgetBuilder: (context, tester, testCase) =>
          goldenLocalized(locale, _view(_state(title: 'Vocabulary B2'))),
    );
  }
}
