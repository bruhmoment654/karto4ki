import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/uikit/progress/streak_week_days.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

/// Ширина недели на карточке профиля экрана 360: поля экрана 16 и отступ
/// карточки 20 с каждой стороны.
const _pixel4WeekWidth = 360.0 - 2 * 16 - 2 * 20;

/// Ширина одной из семи пилюль с зазором 4 между ними.
const _pillWidth = (_pixel4WeekWidth - 6 * 4) / 7;

Future<void> _pump(
  WidgetTester tester, {
  required List<String> labels,
  required int todayIndex,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _pixel4WeekWidth,
            child: StreakWeekDays(
              activity: List.filled(7, true),
              todayIndex: todayIndex,
              dayLabels: labels,
              semanticsLabel: 'week',
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  const weeks = {
    'ru': ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
    'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  };

  /// По 4 от края пилюли с каждой стороны.
  const maxLabelWidth = _pillWidth - 8;

  for (final MapEntry(key: locale, value: labels) in weeks.entries) {
    testWidgets('$locale: подписи дней заглавные и на жирном весе «сегодня» '
        'не выходят за пилюлю экрана 360', (tester) async {
      for (var today = 0; today < 7; today++) {
        await _pump(tester, labels: labels, todayIndex: today);

        final label = find.text(labels[today].toUpperCase());
        expect(find.text(labels[today]), findsNothing);
        expect(
          tester
              .getSize(
                find.ancestor(of: label, matching: find.byType(FittedBox)),
              )
              .width,
          lessThanOrEqualTo(maxLabelWidth + 0.01),
          reason: labels[today],
        );
      }
    });
  }

  testWidgets('ru: две заглавные буквы входят в пилюлю в полный размер, '
      'без ужатия', (tester) async {
    final labels = weeks['ru']!;

    for (var today = 0; today < 7; today++) {
      await _pump(tester, labels: labels, todayIndex: today);

      expect(
        tester.getSize(find.text(labels[today].toUpperCase())).width,
        lessThanOrEqualTo(maxLabelWidth),
        reason: labels[today],
      );
    }
  });
}
