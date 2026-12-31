import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/question_stats/domain/bloc/question_stats_bloc.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_sort.dart';
import 'package:quizzerg/feature/question_stats/presentation/question_stats_screen.dart';
import 'package:quizzerg/feature/question_stats/presentation/question_stats_view.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';

class _MockViewModel implements IQuestionStatsViewModel {
  _MockViewModel(QuestionStatsState state)
    : statsState = FakeStateStreamable(state);

  @override
  final StateStreamable<QuestionStatsState> statsState;

  @override
  final ScrollController scrollController = ScrollController();

  @override
  final TextEditingController searchController = TextEditingController();

  @override
  final ValueListenable<bool> showScrollToTop = ValueNotifier(false);

  @override
  void onRetryTap() {}

  @override
  Future<void> onSortTap() async {}

  @override
  void onSortOrderTap() {}

  @override
  void onScrollToTopTap() {}

  @override
  void onSearchChanged(String value) {}

  @override
  void onSearchCleared() {}

  @override
  void onGoHomePressed() {}
}

QuestionStatsState _loaded({required bool hasAnyStats, String query = ''}) =>
    QuestionStatsState.loaded(
      stats: const [],
      hasAnyStats: hasAnyStats,
      sort: QuestionStatsSort.values.first,
      order: SortOrder.values.first,
      searchQuery: query,
    );

/// Фигура пустого состояния морфится бесконечно, а `zolotoTest` ждёт
/// `pumpAndSettle`: в reduced-motion она стоит.
Widget _view(QuestionStatsState state, {ThemeData? theme}) => Builder(
  builder: (context) {
    final content = MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: QuestionStatsView(viewModel: _MockViewModel(state)),
    );

    return theme == null ? content : Theme(data: theme, child: content);
  },
);

void main() {
  final empty = _loaded(hasAnyStats: false);

  // Тёмная цветная — тема конфигурации тестов.
  Zoloto.zolotoTest(
    'question_stats_empty_dark',
    widgetBuilder: (context, tester, testCase) => _view(empty),
  );

  Zoloto.zolotoTest(
    'question_stats_empty_light',
    widgetBuilder: (context, tester, testCase) =>
        _view(empty, theme: AppTheme.light()),
  );

  Zoloto.zolotoTest(
    'question_stats_empty_monochrome_light',
    widgetBuilder: (context, tester, testCase) =>
        _view(empty, theme: AppTheme.light(palette: const MonochromePalette())),
  );

  Zoloto.zolotoTest(
    'question_stats_empty_monochrome_dark',
    widgetBuilder: (context, tester, testCase) =>
        _view(empty, theme: AppTheme.dark(palette: const MonochromePalette())),
  );

  Zoloto.zolotoTest(
    'question_stats_search_empty',
    widgetBuilder: (context, tester, testCase) =>
        _view(_loaded(hasAnyStats: true, query: 'serendipity')),
  );
}
