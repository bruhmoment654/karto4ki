import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/spacing/height.dart';

/// Неделя стрика: семь дней Пн..Вс, у каждого фигура Material 3 Expressive
/// и подпись дня под ней.
///
/// Обводок нет: состояние дня читается по форме, заливке и размеру фигуры.
/// - день с прохождением — залитая «печенька» с огоньком;
/// - сегодня с прохождением — крупная залитая «вспышка» с огоньком,
///   единственная вращающаяся фигура;
/// - сегодня без прохождения — крупная «печенька» в тоне выбора с контурным
///   огоньком: день ещё можно засчитать;
/// - пропущенный день — бледный круг с чертой;
/// - будущий день — маленький пустой круг.
///
/// [activity] и [dayLabels] должны быть длиной 7 (Пн..Вс).
class StreakWeekDays extends StatelessWidget {
  /// Высота ряда фигур: самая крупная фигура — сегодняшняя.
  static const _slotSize = 40.0;

  /// Активность по дням недели Пн..Вс (true — день засчитан).
  final List<bool> activity;

  /// Индекс сегодняшнего дня: 0 — понедельник, 6 — воскресенье.
  final int todayIndex;

  /// Короткие подписи дней Пн..Вс.
  final List<String> dayLabels;

  /// Описание недели для экранных читалок: фигуры дней сами не озвучиваются.
  final String semanticsLabel;

  const StreakWeekDays({
    required this.activity,
    required this.todayIndex,
    required this.dayLabels,
    required this.semanticsLabel,
    super.key,
  }) : assert(
         activity.length == 7 && dayLabels.length == 7,
         'activity и dayLabels должны быть длиной 7',
       ),
       assert(
         todayIndex >= 0 && todayIndex < 7,
         'todayIndex — индекс дня недели 0..6',
       );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      container: true,
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: _Day(status: _statusOf(i), label: dayLabels[i]),
            ),
        ],
      ),
    );
  }

  _DayStatus _statusOf(int index) {
    if (index > todayIndex) return _DayStatus.future;
    if (index == todayIndex) {
      return activity[index] ? _DayStatus.todayDone : _DayStatus.todayPending;
    }

    return activity[index] ? _DayStatus.done : _DayStatus.missed;
  }
}

enum _DayStatus { done, todayDone, todayPending, missed, future }

class _Day extends StatelessWidget {
  final _DayStatus status;
  final String label;

  const _Day({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isToday =
        status == _DayStatus.todayDone || status == _DayStatus.todayPending;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // На узкой карточке ячейка у́же фигуры — фигура ужимается.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox.square(
            dimension: StreakWeekDays._slotSize,
            child: Center(child: _DayShape(status: status)),
          ),
        ),
        const Height(6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          softWrap: false,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isToday ? cs.onSurface : cs.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _DayShape extends StatelessWidget {
  static const _size = 32.0;
  static const _todaySize = StreakWeekDays._slotSize;
  static const _futureSize = 24.0;

  final _DayStatus status;

  const _DayShape({required this.status});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return switch (status) {
      _DayStatus.done => ShapePlate(
        kind: ShapePlateKind.cookie7Sided,
        size: _size,
        color: cs.tertiary,
        child: Icon(
          Icons.local_fire_department,
          size: 18,
          color: cs.onTertiary,
        ),
      ),
      _DayStatus.todayDone => ShapePlate(
        kind: ShapePlateKind.softBurst,
        size: _todaySize,
        color: cs.tertiary,
        isRotating: true,
        child: Icon(
          Icons.local_fire_department,
          size: 20,
          color: cs.onTertiary,
        ),
      ),
      _DayStatus.todayPending => ShapePlate(
        kind: ShapePlateKind.cookie7Sided,
        size: _todaySize,
        // Тон выбора, а не tertiaryContainer: в монохроме и AMOLED тот почти
        // равен фону карточки, и плашка «сегодня» пропадает.
        color: cs.secondaryContainer,
        child: Icon(
          Icons.local_fire_department_outlined,
          size: 20,
          color: cs.onSecondaryContainer,
        ),
      ),
      _DayStatus.missed => ShapePlate(
        kind: ShapePlateKind.circle,
        size: _size,
        color: cs.surfaceContainerHighest,
        child: Icon(Icons.remove, size: 16, color: cs.onSurfaceVariant),
      ),
      _DayStatus.future => ShapePlate(
        kind: ShapePlateKind.circle,
        size: _futureSize,
        color: cs.surfaceContainerHigh,
        child: const SizedBox.shrink(),
      ),
    };
  }
}
