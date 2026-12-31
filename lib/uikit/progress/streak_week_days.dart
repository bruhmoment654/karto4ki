import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';

/// Неделя стрика: семь вертикальных «пилюль» Пн..Вс равной ширины. Значок
/// состояния и подпись дня высоким шрифтом лежат в одной пилюле вплотную.
///
/// Обводок нет: состояние дня читается по тону пилюли и заливке значка.
/// - день с прохождением — залитая пилюля, залитый огонёк;
/// - сегодня с прохождением — залитая пилюля, огонёк на светлой
///   «вспышке» (единственная вращающаяся фигура), подпись жирнее;
/// - сегодня без прохождения — пилюля в тоне выбора, контурный огонёк,
///   подпись жирнее: день ещё можно засчитать;
/// - пропущенный день — бледная пилюля с крестиком;
/// - будущий день — самая бледная пилюля с точкой на месте значка.
///
/// [activity] и [dayLabels] должны быть длиной 7 (Пн..Вс).
class StreakWeekDays extends StatelessWidget {
  static const _gap = 4.0;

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
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const Width(_gap),
            Expanded(
              child: _DayPill(status: _statusOf(i), label: dayLabels[i]),
            ),
          ],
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

/// Цвета и значок одного состояния дня.
typedef _DayLook = ({Color pill, Color content, FontWeight weight});

class _DayPill extends StatelessWidget {
  /// Слот значка одной высоты у всех состояний — подписи стоят на одной
  /// линии, и у будущего дня без значка тоже.
  static const _iconSlot = 28.0;
  static const _iconSize = 22.0;
  static const _dotSize = 6.0;

  final _DayStatus status;
  final String label;

  const _DayPill({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final look = _lookOf(Theme.of(context).colorScheme);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: look.pill,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: _iconSlot,
              child: Center(child: _icon(look)),
            ),
            // Заглавными: у строчной второй буквы («Вт») высота вдвое
            // меньше, и подпись перестаёт быть «высокой». Три буквы
            // («MON») в узкую пилюлю не входят — подпись ужимается.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  style: appDisplayType(
                    size: 24,
                    wdth: 35,
                    opsz: 72,
                    weight: look.weight,
                    height: 1,
                  ).copyWith(color: look.content),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _DayLook _lookOf(ColorScheme cs) => switch (status) {
    _DayStatus.done => (
      pill: cs.tertiary,
      content: cs.onTertiary,
      weight: FontWeight.w500,
    ),
    _DayStatus.todayDone => (
      pill: cs.tertiary,
      content: cs.onTertiary,
      weight: FontWeight.w800,
    ),
    // Тон выбора, а не tertiaryContainer: в монохроме и AMOLED тот почти
    // равен фону карточки.
    _DayStatus.todayPending => (
      pill: cs.secondaryContainer,
      content: cs.onSecondaryContainer,
      weight: FontWeight.w800,
    ),
    _DayStatus.missed => (
      pill: cs.surfaceContainerHighest,
      content: cs.onSurfaceVariant,
      weight: FontWeight.w500,
    ),
    _DayStatus.future => (
      pill: cs.surfaceContainerHigh,
      content: cs.onSurfaceVariant,
      weight: FontWeight.w500,
    ),
  };

  Widget _icon(_DayLook look) => switch (status) {
    _DayStatus.done => Icon(
      Icons.local_fire_department,
      size: _iconSize,
      color: look.content,
    ),
    // Заливка инвертирована: огонёк цвета пилюли на светлой «вспышке».
    _DayStatus.todayDone => ShapePlate(
      kind: ShapePlateKind.softBurst,
      size: _iconSlot,
      color: look.content,
      isRotating: true,
      child: Icon(Icons.local_fire_department, size: 18, color: look.pill),
    ),
    _DayStatus.todayPending => Icon(
      Icons.local_fire_department_outlined,
      size: _iconSize,
      color: look.content,
    ),
    _DayStatus.missed => Icon(
      Icons.close_rounded,
      size: 18,
      color: look.content,
    ),
    // Точка держит ту же структуру «значок + день», что у остальных дней.
    _DayStatus.future => ShapePlate(
      kind: ShapePlateKind.circle,
      size: _dotSize,
      color: look.content,
      child: const SizedBox.shrink(),
    ),
  };
}
