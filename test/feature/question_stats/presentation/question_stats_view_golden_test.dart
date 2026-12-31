import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/question_stats/domain/bloc/question_stats_bloc.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_sort.dart';
import 'package:quizzerg/feature/question_stats/presentation/question_stats_screen.dart';
import 'package:quizzerg/feature/question_stats/presentation/question_stats_view.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_locales.dart';

class _MockViewModel implements IQuestionStatsViewModel {
  _MockViewModel(QuestionStatsState state, {Set<String> expanded = const {}})
    : statsState = FakeStateStreamable(state),
      expandedQuestionKeys = ValueNotifier(expanded);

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

  @override
  final ValueNotifier<Set<String>> expandedQuestionKeys;

  @override
  void onQuestionExpandToggled(String questionKey) {}

  @override
  bool takeFillAnimation(String questionKey) => true;
}

QuestionStatsEntity _stat(
  int id,
  String front,
  String back, {
  required int correct,
  required int incorrect,
  int streak = 0,
}) => QuestionStatsEntity(
  id: id,
  questionKey: 'question-$id',
  frontText: front,
  backText: back,
  streak: streak,
  totalCorrect: correct,
  totalIncorrect: incorrect,
  totalShown: correct + incorrect,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

const _longFront =
    'To be on the same wavelength with somebody about something important';
const _longBack =
    'быть на одной волне с кем-либо, понимать друг друга с полуслова, '
    'сходиться во взглядах';

/// Короткие и длинные тексты вперемешку; точность 0, 5, 50, 89 и 100 %.
/// Вторая длинная карточка раскрыта.
final _stats = [
  _stat(1, 'apple', 'яблоко', correct: 0, incorrect: 12, streak: -3),
  _stat(2, _longFront, _longBack, correct: 1, incorrect: 19),
  _stat(3, 'cat', 'кот | кошка', correct: 10, incorrect: 10, streak: 1),
  _stat(4, 'Serendipity $_longFront', _longBack, correct: 89, incorrect: 11),
  _stat(5, 'window', 'окно', correct: 24, incorrect: 0, streak: 7),
];

QuestionStatsState _loaded({
  required bool hasAnyStats,
  String query = '',
  List<QuestionStatsEntity> stats = const [],
}) => QuestionStatsState.loaded(
  stats: stats,
  hasAnyStats: hasAnyStats,
  sort: QuestionStatsSort.values.first,
  order: SortOrder.values.first,
  searchQuery: query,
);

/// Фигура пустого состояния морфится бесконечно, а `zolotoTest` ждёт
/// `pumpAndSettle`: в reduced-motion она стоит.
Widget _view(
  QuestionStatsState state, {
  ThemeData? theme,
  Set<String> expanded = const {},
}) => Builder(
  builder: (context) {
    final content = MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: QuestionStatsView(
        viewModel: _MockViewModel(state, expanded: expanded),
      ),
    );

    return theme == null ? content : Theme(data: theme, child: content);
  },
);

void main() {
  final empty = _loaded(hasAnyStats: false);
  final withData = _loaded(hasAnyStats: true, stats: _stats);
  const expanded = {'question-4'};

  // Список с данными: тёмная цветная — тема конфигурации тестов.
  Zoloto.zolotoTest(
    'question_stats_list_dark',
    widgetBuilder: (context, tester, testCase) =>
        _view(withData, expanded: expanded),
  );

  // Английский и французский: подписи раскрытой строки и сортировки.
  for (final locale in goldenLocales) {
    Zoloto.zolotoTest(
      'question_stats_list_l10n_${locale.languageCode}',
      widgetBuilder: (context, tester, testCase) =>
          goldenLocalized(locale, _view(withData, expanded: expanded)),
    );
  }

  Zoloto.zolotoTest(
    'question_stats_list_light',
    widgetBuilder: (context, tester, testCase) =>
        _view(withData, theme: AppTheme.light(), expanded: expanded),
  );

  Zoloto.zolotoTest(
    'question_stats_list_monochrome_light',
    widgetBuilder: (context, tester, testCase) => _view(
      withData,
      theme: AppTheme.light(palette: const MonochromePalette()),
      expanded: expanded,
    ),
  );

  Zoloto.zolotoTest(
    'question_stats_list_monochrome_dark',
    widgetBuilder: (context, tester, testCase) => _view(
      withData,
      theme: AppTheme.dark(palette: const MonochromePalette()),
      expanded: expanded,
    ),
  );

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
