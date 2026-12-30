import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_entity.dart';

/// Чистый калькулятор агрегированной статистики профиля.
///
/// Все вычисления детерминированы: текущая дата `today` передаётся аргументом
/// (а не берётся из `DateTime.now()`), чтобы покрыть логику тестами.
class ProfileStatsCalculator {
  const ProfileStatsCalculator._();

  /// Собирает [ProfileSummaryEntity] из посписочной статистики карточек
  /// [stats], набора активных дат [activeDates] и счётчиков групп/тестов.
  static ProfileSummaryEntity calculate({
    required List<QuestionStatsEntity> stats,
    required List<DateTime> activeDates,
    required DateTime today,
    required int groupsCount,
    required int testsCount,
  }) {
    var correctTotal = 0;
    var incorrectTotal = 0;
    var masteredCount = 0;
    var flawlessCount = 0;
    var weakCardsCount = 0;

    for (final stat in stats) {
      correctTotal += stat.totalCorrect;
      incorrectTotal += stat.totalIncorrect;

      if (stat.streak >= kMasteredThreshold) masteredCount++;
      if (stat.totalIncorrect == 0 && stat.totalShown > 0) flawlessCount++;
      if (stat.streak < kWeakThreshold) weakCardsCount++;
    }

    final answersTotal = correctTotal + incorrectTotal;
    final totalCards = stats.length;
    final activeDays = activeDates.map(_dayNumber).toSet();
    final todayNumber = _dayNumber(today);
    final todayWeekdayIndex = today.weekday - DateTime.monday;

    return ProfileSummaryEntity(
      answersTotal: answersTotal,
      correctTotal: correctTotal,
      accuracyPercent: _percent(correctTotal, answersTotal),
      totalCards: totalCards,
      masteredCount: masteredCount,
      masteredPercent: _percent(masteredCount, totalCards),
      flawlessCount: flawlessCount,
      flawlessPercent: _percent(flawlessCount, totalCards),
      weakCardsCount: weakCardsCount,
      currentStreak: _currentStreak(activeDays, todayNumber),
      bestStreak: _bestStreak(activeDays),
      activeDaysCount: activeDays.length,
      avgAnswersPerDay:
          activeDays.isEmpty ? 0 : answersTotal / activeDays.length,
      weekActivity: _weekActivity(
        activeDays,
        monday: todayNumber - todayWeekdayIndex,
      ),
      todayWeekdayIndex: todayWeekdayIndex,
      groupsCount: groupsCount,
      testsCount: testsCount,
    );
  }

  /// Текущая серия: если сегодня нет в множестве, допускаем вчерашний день
  /// (сегодняшний мог ещё не начаться). Затем шагаем назад, пока дни идут
  /// подряд.
  static int _currentStreak(Set<int> days, int today) {
    var cursor = today;
    if (!days.contains(cursor)) cursor--;

    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor--;
    }
    return streak;
  }

  /// Лучшая серия: максимум подряд идущих дней.
  static int _bestStreak(Set<int> days) {
    if (days.isEmpty) return 0;

    final sorted = days.toList()..sort();
    var best = 1;
    var current = 1;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i] - sorted[i - 1] == 1) {
        current++;
        if (current > best) best = current;
      } else {
        current = 1;
      }
    }
    return best;
  }

  /// Активность по дням недели, начинающейся в день [monday]: для каждого из
  /// 7 дней — есть ли он в множестве активных.
  static List<bool> _weekActivity(Set<int> days, {required int monday}) =>
      List<bool>.generate(7, (index) => days.contains(monday + index));

  /// Номер календарного дня в местном времени.
  ///
  /// Дни считаются по календарю, а не сдвигом на 24 часа: в сутки перевода
  /// часов местный день длится 23 или 25 часов, и `subtract(days: 1)` от
  /// полуночи попадал бы не в полночь соседнего дня.
  static int _dayNumber(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  static int _percent(int value, int total) =>
      total == 0 ? 0 : (value / total * 100).round();
}
