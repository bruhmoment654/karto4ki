import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/spacing/height.dart';

/// Неделя стрика: семь дней Пн..Вс, у каждого фигура Material 3 Expressive
/// и подпись дня под ней.
///
/// Состояние дня читается по форме и заливке, а не только по цвету:
/// - день с прохождением — залитая «печенька» с огоньком;
/// - сегодня с прохождением — крупная залитая «вспышка» с огоньком;
/// - сегодня без прохождения — кольцо с контурным огоньком: день ещё можно
///   засчитать;
/// - пропущенный день — бледный круг с чертой;
/// - будущий день — пустой контур.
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
    final labelColor = switch (status) {
      _DayStatus.future => cs.onSurfaceVariant.withValues(alpha: 0.6),
      _DayStatus.missed => cs.onSurfaceVariant,
      _ => cs.onSurface,
    };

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
            color: labelColor,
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
      _DayStatus.todayPending => _Ring(
        size: _todaySize,
        color: cs.tertiary,
        width: 2,
        child: Icon(
          Icons.local_fire_department_outlined,
          size: 20,
          color: cs.tertiary,
        ),
      ),
      _DayStatus.missed => ShapePlate(
        kind: ShapePlateKind.circle,
        size: _size,
        color: cs.surfaceContainerHighest,
        child: Icon(Icons.remove, size: 16, color: cs.onSurfaceVariant),
      ),
      _DayStatus.future => _Ring(
        size: _size,
        color: cs.outlineVariant,
        width: 1.5,
      ),
    };
  }
}

/// Круг-контур без заливки.
class _Ring extends StatelessWidget {
  final double size;
  final Color color;
  final double width;
  final Widget? child;

  const _Ring({
    required this.size,
    required this.color,
    required this.width,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: width),
      ),
      child: child,
    );
  }
}
