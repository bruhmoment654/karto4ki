import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/feature/profile/domain/profile_stats_calculator.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_entity.dart';

QuestionStatsEntity _stat({
  int streak = 0,
  int totalCorrect = 0,
  int totalIncorrect = 0,
  int totalShown = 0,
}) {
  return QuestionStatsEntity(
    id: 0,
    questionKey: 'k',
    frontText: 'front',
    backText: 'back',
    streak: streak,
    totalCorrect: totalCorrect,
    totalIncorrect: totalIncorrect,
    totalShown: totalShown,
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
  );
}

void main() {
  group('ProfileStatsCalculator.calculate', () {
    final today = DateTime(2026, 6, 5); // пятница

    test('пустые данные → нули', () {
      final summary = ProfileStatsCalculator.calculate(
        stats: const [],
        activeDates: const [],
        today: today,
        groupsCount: 0,
        testsCount: 0,
      );

      expect(summary.answersTotal, 0);
      expect(summary.accuracyPercent, 0);
      expect(summary.totalCards, 0);
      expect(summary.masteredPercent, 0);
      expect(summary.flawlessPercent, 0);
      expect(summary.weakCardsCount, 0);
      expect(summary.currentStreak, 0);
      expect(summary.bestStreak, 0);
      expect(summary.activeDaysCount, 0);
      expect(summary.avgAnswersPerDay, 0);
      expect(summary.weekActivity, List.filled(7, false));
    });

    group('агрегаты', () {
      final summary = ProfileStatsCalculator.calculate(
        stats: [
          _stat(
              streak: 5, totalCorrect: 10, totalShown: 10), // mastered+flawless
          _stat(streak: 3, totalCorrect: 4, totalIncorrect: 1, totalShown: 5),
          _stat(totalCorrect: 1, totalIncorrect: 1, totalShown: 2),
          _stat(streak: -2, totalIncorrect: 3, totalShown: 3),
        ],
        activeDates: const [],
        today: today,
        groupsCount: 3,
        testsCount: 19,
      );

      test('точность', () {
        // верных 15 из 20 → 75%
        expect(summary.correctTotal, 15);
        expect(summary.answersTotal, 20);
        expect(summary.accuracyPercent, 75);
      });

      test('изучено (streak >= 3)', () {
        expect(summary.masteredCount, 2);
        expect(summary.masteredPercent, 50);
      });

      test('без ошибок (incorrect == 0 && shown > 0)', () {
        expect(summary.flawlessCount, 1);
        expect(summary.flawlessPercent, 25);
      });

      test('слабые (streak < 0)', () {
        expect(summary.weakCardsCount, 1);
      });

      test('счётчики групп/тестов', () {
        expect(summary.groupsCount, 3);
        expect(summary.testsCount, 19);
      });
    });

    group('currentStreak', () {
      ProfileSummaryEntity calcWithDates(List<DateTime> dates) =>
          ProfileStatsCalculator.calculate(
            stats: const [],
            activeDates: dates,
            today: today,
            groupsCount: 0,
            testsCount: 0,
          );

      test('сегодня + предыдущие подряд', () {
        final summary = calcWithDates([
          DateTime(2026, 6, 3),
          DateTime(2026, 6, 4),
          DateTime(2026, 6, 5),
        ]);
        expect(summary.currentStreak, 3);
      });

      test('сегодня нет, но вчера есть → серия от вчера', () {
        final summary = calcWithDates([
          DateTime(2026, 6, 3),
          DateTime(2026, 6, 4),
        ]);
        expect(summary.currentStreak, 2);
      });

      test('ни сегодня, ни вчера → 0', () {
        final summary = calcWithDates([
          DateTime(2026, 6),
          DateTime(2026, 6, 2),
        ]);
        expect(summary.currentStreak, 0);
      });

      test('разрыв обрывает текущую серию', () {
        final summary = calcWithDates([
          DateTime(2026, 6),
          DateTime(2026, 6, 4),
          DateTime(2026, 6, 5),
        ]);
        expect(summary.currentStreak, 2);
      });

      test('нормализация времени суток', () {
        final summary = calcWithDates([
          DateTime(2026, 6, 5, 23, 59),
          DateTime(2026, 6, 4, 0, 1),
        ]);
        expect(summary.currentStreak, 2);
      });
    });

    group('bestStreak', () {
      test('самая длинная серия подряд', () {
        final summary = ProfileStatsCalculator.calculate(
          stats: const [],
          activeDates: [
            DateTime(2026, 5),
            DateTime(2026, 5, 2),
            DateTime(2026, 5, 3), // серия 3
            DateTime(2026, 5, 10),
            DateTime(2026, 5, 11), // серия 2
          ],
          today: today,
          groupsCount: 0,
          testsCount: 0,
        );
        expect(summary.bestStreak, 3);
      });

      test('один день → 1', () {
        final summary = ProfileStatsCalculator.calculate(
          stats: const [],
          activeDates: [DateTime(2026, 5)],
          today: today,
          groupsCount: 0,
          testsCount: 0,
        );
        expect(summary.bestStreak, 1);
      });
    });

    group('неделя и среднее', () {
      test('weekActivity мапит дни текущей недели Пн..Вс', () {
        // неделя today (пт 2026-06-05): Пн 1 .. Вс 7 июня
        final summary = ProfileStatsCalculator.calculate(
          stats: const [],
          activeDates: [
            DateTime(2026, 6), // Пн
            DateTime(2026, 6, 5), // Пт
            DateTime(2026, 5, 25), // прошлая неделя — не в счёт
          ],
          today: today,
          groupsCount: 0,
          testsCount: 0,
        );
        expect(
          summary.weekActivity,
          [true, false, false, false, true, false, false],
        );
      });

      // Таблица: «сегодня» → активные даты → неделя Пн..Вс, индекс
      // сегодняшнего дня, текущая серия.
      final cases = <(String, DateTime, List<DateTime>, List<bool>, int, int)>[
        (
          'понедельник: неделя начинается сегодня, вчерашнее воскресенье — '
              'прошлая неделя, но серию продолжает',
          DateTime(2026, 6, 8, 9),
          [DateTime(2026, 6, 6), DateTime(2026, 6, 7), DateTime(2026, 6, 8)],
          [true, false, false, false, false, false, false],
          0,
          3,
        ),
        (
          'воскресенье: неделя заканчивается сегодня',
          DateTime(2026, 6, 7, 21),
          [DateTime(2026, 6), DateTime(2026, 6, 7), DateTime(2026, 6, 8)],
          [true, false, false, false, false, false, true],
          6,
          1,
        ),
        (
          'первая минута понедельника: ответ в 23:59 воскресенья остался '
              'в прошлой неделе',
          DateTime(2026, 6, 8, 0, 0, 30),
          [DateTime(2026, 6, 7, 23, 59)],
          List.filled(7, false),
          0,
          1,
        ),
        (
          'последняя минута воскресенья: ответ в 00:01 понедельника этой '
              'недели засчитан',
          DateTime(2026, 6, 7, 23, 59, 59),
          [DateTime(2026, 6, 1, 0, 1)],
          [true, false, false, false, false, false, false],
          6,
          0,
        ),
        (
          'неделя через границу года',
          DateTime(2027, 1, 1, 12),
          [DateTime(2026, 12, 28), DateTime(2026, 12, 31), DateTime(2027)],
          [true, false, false, true, true, false, false],
          4,
          2,
        ),
        (
          'неделя перевода часов (последнее воскресенье марта в Европе)',
          DateTime(2026, 3, 30, 0, 30),
          [
            DateTime(2026, 3, 27),
            DateTime(2026, 3, 28),
            DateTime(2026, 3, 29),
            DateTime(2026, 3, 30),
          ],
          [true, false, false, false, false, false, false],
          0,
          4,
        ),
      ];

      for (final (name, now, dates, week, todayIndex, streak) in cases) {
        test(name, () {
          final summary = ProfileStatsCalculator.calculate(
            stats: const [],
            activeDates: dates,
            today: now,
            groupsCount: 0,
            testsCount: 0,
          );

          expect(summary.weekActivity, week);
          expect(summary.todayWeekdayIndex, todayIndex);
          expect(summary.currentStreak, streak);
          expect(summary.bestStreak, greaterThanOrEqualTo(streak));
        });
      }

      test('avgAnswersPerDay = ответы / дни активности', () {
        final summary = ProfileStatsCalculator.calculate(
          stats: [
            _stat(totalCorrect: 6, totalIncorrect: 4, totalShown: 10),
          ],
          activeDates: [
            DateTime(2026, 6, 4),
            DateTime(2026, 6, 5),
          ],
          today: today,
          groupsCount: 0,
          testsCount: 0,
        );
        expect(summary.activeDaysCount, 2);
        expect(summary.avgAnswersPerDay, 5.0);
      });
    });
  });
}
