import 'package:flutter/material.dart';
import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/feature/profile/presentation/widget/profile_stats_card.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

ProfileSummaryEntity _summary(int accuracyPercent, {int answersTotal = 278}) =>
    ProfileSummaryEntity(
      answersTotal: answersTotal,
      correctTotal: (answersTotal * accuracyPercent / 100).round(),
      accuracyPercent: accuracyPercent,
      totalCards: 200,
      masteredCount: 142,
      masteredPercent: 71,
      flawlessCount: 120,
      flawlessPercent: 60,
      weakCardsCount: 14,
      currentStreak: 12,
      bestStreak: 21,
      activeDaysCount: 34,
      avgAnswersPerDay: 8.2,
      weekActivity: const [true, true, false, true, true, false, false],
      todayWeekdayIndex: 4,
      groupsCount: 3,
      testsCount: 19,
    );

/// Карточка при точности 0, 50, 89 и 100 %: граница заливки должна
/// проходить по цифрам на этой высоте.
///
/// Заливка и числа анимируются, а `zolotoTest` ждёт `pumpAndSettle`:
/// в reduced-motion они сразу на финальных значениях.
Widget _cards({ThemeData? theme}) => Builder(
  builder: (context) {
    final content = MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: Builder(
        builder: (context) => ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final percent in const [0, 50, 89, 100]) ...[
                  if (percent > 0) const Height(12),
                  ProfileStatsCard(summary: _summary(percent), onTap: () {}),
                ],
                // Большое число ответов: «всего» ужимается, а не обрезается.
                const Height(12),
                ProfileStatsCard(
                  summary: _summary(89, answersTotal: 12345),
                  onTap: () {},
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
    'profile_stats_card_dark',
    widgetBuilder: (context, tester, testCase) => _cards(),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'profile_stats_card_light',
    widgetBuilder: (context, tester, testCase) =>
        _cards(theme: AppTheme.light()),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'profile_stats_card_monochrome_light',
    widgetBuilder: (context, tester, testCase) =>
        _cards(theme: AppTheme.light(palette: const MonochromePalette())),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'profile_stats_card_monochrome_dark',
    widgetBuilder: (context, tester, testCase) =>
        _cards(theme: AppTheme.dark(palette: const MonochromePalette())),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
