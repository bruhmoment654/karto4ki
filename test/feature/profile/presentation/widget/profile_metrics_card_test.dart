import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/feature/profile/presentation/widget/profile_metrics_card.dart';
import 'package:quizzerg/l10n/app_localizations.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

ProfileSummaryEntity _summary({
  int totalCards = 200,
  int weakCardsCount = 14,
  int activeDaysCount = 34,
  double avgAnswersPerDay = 8.2,
}) => ProfileSummaryEntity(
  answersTotal: 278,
  correctTotal: 247,
  accuracyPercent: 89,
  totalCards: totalCards,
  masteredCount: 142,
  masteredPercent: 71,
  flawlessCount: 120,
  flawlessPercent: 60,
  weakCardsCount: weakCardsCount,
  currentStreak: 12,
  bestStreak: 21,
  activeDaysCount: activeDaysCount,
  avgAnswersPerDay: avgAnswersPerDay,
  weekActivity: const [true, true, false, true, true, false, false],
  todayWeekdayIndex: 4,
  groupsCount: 3,
  testsCount: 19,
);

/// Карточка шириной [width]. Анимации отключены: числа сразу конечные.
Future<void> _pump(
  WidgetTester tester, {
  required double width,
  ProfileSummaryEntity? summary,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = const Size(1000, 1400)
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
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: ProfileMetricsCard(summary: summary ?? _summary()),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Сколько плиток стоит в первом ряду: у них общая верхняя граница.
int _tilesInFirstRow(WidgetTester tester, List<String> numbers) {
  final tops = [
    for (final number in numbers) tester.getTopLeft(find.text(number)).dy,
  ];

  return tops.where((top) => (top - tops.first).abs() < 1).length;
}

void main() {
  // Дробное число — по правилам локали: в русской десятичная запятая.
  const numbers = ['200', '14', '34', '8,2'];

  testWidgets('на обычной ширине четыре плитки стоят в один ряд', (
    tester,
  ) async {
    await _pump(tester, width: 390 - 32);

    expect(_tilesInFirstRow(tester, numbers), 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('на узкой ширине плитки уходят в сетку 2×2', (tester) async {
    await _pump(tester, width: 280);

    expect(_tilesInFirstRow(tester, numbers), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('большие числа уводят плитки в сетку 2×2', (tester) async {
    await _pump(
      tester,
      width: 390 - 32,
      summary: _summary(totalCards: 1234567, avgAnswersPerDay: 1234.5),
    );

    expect(_tilesInFirstRow(tester, ['1234567', '14', '34', '1234,5']), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('увеличенный системный шрифт 1.3 уводит плитки в сетку 2×2 '
      'без переполнения', (tester) async {
    await _pump(tester, width: 390 - 32, textScale: 1.3);

    expect(_tilesInFirstRow(tester, numbers), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('раскладка не зависит от накрутки: с анимацией ряд тот же '
      'с первого кадра', (tester) async {
    tester.view
      ..physicalSize = const Size(1000, 1400)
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
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 390 - 32,
              child: ProfileMetricsCard(summary: _summary()),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // На первом кадре числа ещё нули, а подписи уже стоят в один ряд.
    final labelTops = [
      for (final label in ['карточек', 'слабые', 'в день'])
        tester.getTopLeft(find.text(label)).dy,
    ];
    expect(labelTops.toSet(), hasLength(1));

    await tester.pumpAndSettle();
    expect(_tilesInFirstRow(tester, numbers), 4);
  });
}
