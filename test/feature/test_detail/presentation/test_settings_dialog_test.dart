import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_settings_dialog.dart';
import 'package:quizzerg/l10n/app_localizations.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

void main() {
  /// Открывает диалог кнопкой и возвращает держатель его результата.
  Future<List<TestSettingsResult?>> openDialog(
    WidgetTester tester, {
    required TestSidesMode sidesMode,
    required int maxAnswerVariants,
    int answerIndex = 0,
    List<String> exampleAnswers = const [],
  }) async {
    final results = <TestSettingsResult?>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              results.add(
                await showDialog<TestSettingsResult>(
                  context: context,
                  builder: (_) => TestSettingsDialog(
                    sidesMode: sidesMode,
                    answerIndex: answerIndex,
                    maxAnswerVariants: maxAnswerVariants,
                    exampleAnswers: exampleAnswers,
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    return results;
  }

  double blockHeight(WidgetTester tester) => tester
      .getSize(find.byKey(TestSettingsDialog.answerVariantBlockKey))
      .height;

  Future<void> tapAndSettle(WidgetTester tester, String text) async {
    // Группа кнопок пакета держит подпись дважды — годится любая.
    await tester.tap(find.text(text).hitTestable().first);
    await tester.pumpAndSettle();
  }

  testWidgets('блок варианта раскрывается на «Инверсии» и сворачивается на '
      '«Оригинале»', (tester) async {
    await openDialog(
      tester,
      sidesMode: TestSidesMode.direct,
      maxAnswerVariants: 3,
    );
    expect(blockHeight(tester), 0);

    await tester.tap(find.text('Инверсия').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final midway = blockHeight(tester);
    await tester.pumpAndSettle();
    final expanded = blockHeight(tester);

    // Высота доезжает, а не появляется сразу.
    expect(midway, greaterThan(0));
    expect(midway, lessThan(expanded));
    expect(find.text('3-й').hitTestable(), findsWidgets);

    await tapAndSettle(tester, 'Оригинал');
    expect(blockHeight(tester), 0);
    expect(find.text('3-й').hitTestable(), findsNothing);
  });

  testWidgets('в «Хаосе» блок варианта тоже раскрыт', (tester) async {
    await openDialog(
      tester,
      sidesMode: TestSidesMode.direct,
      maxAnswerVariants: 2,
    );

    await tapAndSettle(tester, 'Хаос');

    expect(blockHeight(tester), greaterThan(0));
    expect(find.text('2-й').hitTestable(), findsWidgets);
    expect(find.text('3-й'), findsNothing);
  });

  testWidgets('при одном варианте ответа блока нет', (tester) async {
    await openDialog(
      tester,
      sidesMode: TestSidesMode.swapped,
      maxAnswerVariants: 1,
    );

    expect(find.byKey(TestSettingsDialog.answerVariantBlockKey), findsNothing);
    expect(find.text('1-й'), findsNothing);
  });

  testWidgets('выбранный вариант доходит до результата диалога', (
    tester,
  ) async {
    final results = await openDialog(
      tester,
      sidesMode: TestSidesMode.direct,
      maxAnswerVariants: 3,
      exampleAnswers: const ['быстрый', 'скорый', 'проворный'],
    );

    await tapAndSettle(tester, 'Инверсия');
    await tapAndSettle(tester, '2-й');
    expect(find.text('Вопросом станет: скорый'), findsOneWidget);

    await tapAndSettle(tester, 'Применить');

    expect(results.single?.sidesMode, TestSidesMode.swapped);
    expect(results.single?.answerIndex, 1);
  });

  testWidgets('«Оригинал» отдаёт первый вариант, даже если был выбран другой', (
    tester,
  ) async {
    final results = await openDialog(
      tester,
      sidesMode: TestSidesMode.swapped,
      answerIndex: 2,
      maxAnswerVariants: 3,
    );

    await tapAndSettle(tester, 'Оригинал');
    await tapAndSettle(tester, 'Применить');

    expect(results.single?.sidesMode, TestSidesMode.direct);
    expect(results.single?.answerIndex, 0);
  });

  testWidgets('при отключённых анимациях блок раскрывается сразу', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await openDialog(
      tester,
      sidesMode: TestSidesMode.direct,
      maxAnswerVariants: 3,
    );

    await tester.tap(find.text('Инверсия').first);
    await tester.pump();
    await tester.pump();
    final immediate = blockHeight(tester);
    await tester.pumpAndSettle();

    expect(immediate, greaterThan(0));
    expect(immediate, blockHeight(tester));
  });
}
