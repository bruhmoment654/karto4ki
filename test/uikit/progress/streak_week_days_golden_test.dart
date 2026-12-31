import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/content_card/content_card_type.dart';
import 'package:quizzerg/uikit/progress/streak_week_days.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/amoled_palette.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

const _labels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

/// Две недели на карточке закрывают все пять состояний дня: пройден,
/// пропущен, сегодня без прохождения, будущий — и сегодня с прохождением.
///
/// Вращение «сегодня» бесконечное, а `zolotoTest` ждёт `pumpAndSettle`:
/// в reduced-motion фигура стоит.
Widget _weeks({ThemeData? theme}) => Builder(
  builder: (context) {
    final content = MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: Builder(
        builder: (context) => ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ContentCard(
                  type: ContentCardType.large,
                  padding: const EdgeInsets.all(20),
                  child: StreakWeekDays(
                    activity: const [
                      true,
                      true,
                      false,
                      false,
                      false,
                      false,
                      false,
                    ],
                    todayIndex: 3,
                    dayLabels: _labels,
                    semanticsLabel: 'Дней с прохождением: 2 из 7',
                  ),
                ),
                const Height(12),
                ContentCard(
                  type: ContentCardType.large,
                  padding: const EdgeInsets.all(20),
                  child: StreakWeekDays(
                    activity: const [
                      false,
                      true,
                      true,
                      true,
                      true,
                      false,
                      false,
                    ],
                    todayIndex: 4,
                    dayLabels: _labels,
                    semanticsLabel: 'Дней с прохождением: 4 из 7',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return theme == null ? content : Theme(data: theme, child: content);
  },
);

void main() {
  // Тёмная цветная — тема конфигурации тестов.
  Zoloto.zolotoTest(
    'streak_week_days_dark',
    widgetBuilder: (context, tester, testCase) => _weeks(),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'streak_week_days_light',
    widgetBuilder: (context, tester, testCase) =>
        _weeks(theme: AppTheme.light()),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'streak_week_days_monochrome_light',
    widgetBuilder: (context, tester, testCase) =>
        _weeks(theme: AppTheme.light(palette: const MonochromePalette())),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'streak_week_days_monochrome_dark',
    widgetBuilder: (context, tester, testCase) =>
        _weeks(theme: AppTheme.dark(palette: const MonochromePalette())),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'streak_week_days_amoled',
    widgetBuilder: (context, tester, testCase) =>
        _weeks(theme: AppTheme.dark(palette: const AmoledPalette())),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
