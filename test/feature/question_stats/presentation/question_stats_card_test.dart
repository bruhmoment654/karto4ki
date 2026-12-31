import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/question_stats/domain/bloc/question_stats_bloc.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_sort.dart';
import 'package:quizzerg/feature/question_stats/presentation/question_stats_screen.dart';
import 'package:quizzerg/feature/question_stats/presentation/question_stats_view.dart';
import 'package:quizzerg/l10n/app_localizations.dart';
import 'package:quizzerg/uikit/progress/fill_number.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

import '../../../util/fake_state_streamable.dart';

const _shortKey = 'question-1';
const _longKey = 'question-2';
const _longFront =
    'To be on the same wavelength with somebody about something important';
const _chevron = Icons.keyboard_arrow_down_rounded;

/// Модель с настоящим переключением раскрытия — как у экрана.
class _ViewModel implements IQuestionStatsViewModel {
  _ViewModel(QuestionStatsState state)
    : statsState = FakeStateStreamable(state);

  final toggled = <String>[];

  @override
  final StateStreamable<QuestionStatsState> statsState;

  @override
  final ScrollController scrollController = ScrollController();

  @override
  final TextEditingController searchController = TextEditingController();

  @override
  final ValueListenable<bool> showScrollToTop = ValueNotifier(false);

  @override
  final ValueNotifier<Set<String>> expandedQuestionKeys = ValueNotifier(
    const {},
  );

  @override
  void onQuestionExpandToggled(String questionKey) {
    toggled.add(questionKey);
    final keys = expandedQuestionKeys.value;
    expandedQuestionKeys.value = keys.contains(questionKey)
        ? ({...keys}..remove(questionKey))
        : {...keys, questionKey};
  }

  @override
  bool takeFillAnimation(String questionKey) => true;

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

QuestionStatsEntity _stat(int id, String front, String back) =>
    QuestionStatsEntity(
      id: id,
      questionKey: 'question-$id',
      frontText: front,
      backText: back,
      streak: 2,
      totalCorrect: 89,
      totalIncorrect: 11,
      totalShown: 100,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

Future<_ViewModel> _pump(WidgetTester tester) async {
  final viewModel = _ViewModel(
    QuestionStatsState.loaded(
      stats: [
        _stat(1, 'apple', 'яблоко'),
        _stat(2, _longFront, 'быть на одной волне'),
      ],
      hasAnyStats: true,
      sort: QuestionStatsSort.values.first,
      order: SortOrder.values.first,
      searchQuery: '',
    ),
  );
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('ru', 'RU'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child ?? const SizedBox.shrink(),
      ),
      home: QuestionStatsView(viewModel: viewModel),
    ),
  );
  await tester.pump();

  return viewModel;
}

void main() {
  testWidgets('короткий текст: карточка не нажимается, шеврона нет', (
    tester,
  ) async {
    final viewModel = await _pump(tester);
    final card = find.byKey(const ValueKey(_shortKey));

    expect(
      find.descendant(of: card, matching: find.byIcon(_chevron)),
      findsNothing,
    );

    await tester.tap(find.text('apple'));
    await tester.pump();

    expect(viewModel.toggled, isEmpty);
  });

  testWidgets('длинный текст: карточка раскрывается и сворачивается по '
      'нажатию', (tester) async {
    final viewModel = await _pump(tester);
    final card = find.byKey(const ValueKey(_longKey));
    final front = find.text(_longFront);

    expect(
      find.descendant(of: card, matching: find.byIcon(_chevron)),
      findsOneWidget,
    );
    final collapsedHeight = tester.getSize(card).height;
    final oneLine = tester.getSize(front).height;

    await tester.tap(front);
    await tester.pump();

    expect(viewModel.toggled, [_longKey]);
    expect(tester.getSize(front).height, greaterThan(oneLine * 1.5));
    expect(tester.getSize(card).height, greaterThan(collapsedHeight));

    await tester.tap(front);
    await tester.pump();

    expect(viewModel.toggled, [_longKey, _longKey]);
    expect(tester.getSize(front).height, oneLine);
    expect(tester.getSize(card).height, collapsedHeight);
  });

  testWidgets('число стоит в конце строки и при раскрытии остаётся сверху '
      'того же размера', (tester) async {
    await _pump(tester);
    final card = find.byKey(const ValueKey(_longKey));
    final number = find.descendant(of: card, matching: find.byType(FillNumber));
    final front = find.text(_longFront);

    final cardRect = tester.getRect(card);
    final collapsed = tester.getRect(number);
    expect(collapsed.left, greaterThan(tester.getRect(front).right));
    // Правый край числа — у правого отступа карточки.
    expect(cardRect.right - collapsed.right, 16);

    await tester.tap(front);
    await tester.pump();

    final expandedRect = tester.getRect(number);
    expect(expandedRect.size, collapsed.size);
    expect(expandedRect.top - tester.getRect(card).top, 16);
  });

  testWidgets('числа у всех строк стоят в одну колонку', (tester) async {
    await _pump(tester);
    final numbers = tester
        .widgetList<FillNumber>(find.byType(FillNumber))
        .toList();
    final lefts = [
      for (final element in find.byType(FillNumber).evaluate())
        tester.getRect(find.byWidget(element.widget)).left,
    ];

    expect(numbers, hasLength(2));
    expect(lefts.toSet(), hasLength(1));
    // В списке волна выключена.
    expect(numbers.every((number) => !number.isWavy), isTrue);
  });

  testWidgets('раскрытая карточка сообщает состояние чтецу экрана', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final front = find.text(_longFront);

    await tester.tap(front);
    await tester.pump();

    expect(
      tester.getSemantics(find.byKey(const ValueKey(_longKey))),
      isSemantics(isExpanded: true),
    );
    handle.dispose();
  });
}
