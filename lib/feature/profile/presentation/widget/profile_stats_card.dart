import 'package:flutter/material.dart';
import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/content_card/content_card_type.dart';
import 'package:quizzerg/uikit/motion/count_up_text.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/progress/accuracy_color.dart';
import 'package:quizzerg/uikit/progress/fill_number.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';

/// Карточка «Статистика» в профиле: главная метрика «Точность» — высокое
/// число с заливкой — и две метрики строками («Изучено», «Без ошибок»).
/// Тап открывает таб статистики.
class ProfileStatsCard extends StatelessWidget {
  static const _heroGap = 16.0;

  /// Ширина, при которой названия метрик в строках не обрезаются.
  static const _rowsMinWidth = 178.0;

  final ProfileSummaryEntity summary;
  final VoidCallback onTap;

  const ProfileStatsCard({
    required this.summary,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final l10n = context.l10n;

    return ShapePressable.builder(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radius28),
      builder: (context, borderRadius) => ContentCard(
        borderRadius: borderRadius,
        type: ContentCardType.large,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const _Header(),
            const Height(18),
            LayoutBuilder(
              builder: (context, constraints) => Row(
                // Метрики прижаты к верху блока точности, свободное место
                // остаётся под ними.
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AccuracyHero(
                    // На узком экране число ужимается, чтобы названия
                    // метрик справа не обрезались.
                    maxWidth: (constraints.maxWidth -
                            _heroGap -
                            _rowsMinWidth -
                            _AccuracyHero.padding * 2)
                        .clamp(0, double.infinity),
                    percent: summary.accuracyPercent,
                    label: l10n.profileRingAccuracy,
                    sub: '${summary.correctTotal}/${summary.answersTotal}',
                  ),
                  const Width(_heroGap),
                  Expanded(
                    child: Column(
                      children: [
                        _MetricRow(
                          shape: ShapePlateKind.pentagon,
                          icon: Icons.school,
                          color: cs.primary,
                          label: l10n.profileRingMastered,
                          sub: '${summary.masteredCount}/${summary.totalCards}',
                          percent: summary.masteredPercent,
                          delay: const Duration(milliseconds: 340),
                        ),
                        const Height(14),
                        _MetricRow(
                          shape: ShapePlateKind.cookie7Sided,
                          icon: Icons.verified,
                          color: colors.warning,
                          label: l10n.profileRingFlawless,
                          sub: '${summary.flawlessCount}/${summary.totalCards}',
                          percent: summary.flawlessPercent,
                          delay: const Duration(milliseconds: 460),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(Icons.insights, size: 22, color: cs.primary),
        const Width(10),
        Expanded(
          child: Text(
            context.l10n.profileStatsCardTitle,
            style: textTheme.titleMedium,
          ),
        ),
        Text(
          context.l10n.profileStatsCardMore,
          style: textTheme.labelLarge?.copyWith(color: cs.primary),
        ),
        Icon(Icons.chevron_right, size: 20, color: cs.primary),
      ],
    );
  }
}

/// Главная метрика на вложенной карточке: высокое число, залитое снизу на
/// долю точности, низкий «%» у базовой линии и подписи под ним.
class _AccuracyHero extends StatelessWidget {
  static const _delay = Duration(milliseconds: 140);

  /// Цифры высотой с кольцо, которое стояло здесь раньше. На узком экране
  /// число ужимается по доступной ширине.
  static const _fontSize = 132.0;

  /// Отступ вложенной карточки.
  static const padding = 12.0;

  /// Предел ширины числа; подписи под ним не ужимаются.
  final double maxWidth;
  final int percent;
  final String label;
  final String sub;

  const _AccuracyHero({
    required this.maxWidth,
    required this.percent,
    required this.label,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final secondaryColor = cs.onSurfaceVariant;

    // Вложенная карточка: на шаг светлее родительской, без обводки.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        // Радиус родителя 28 минус его отступ 20.
        borderRadius: BorderRadius.circular(AppDimens.radius8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: FillNumber(
                  value: percent,
                  fraction: percent / 100,
                  color: accuracyColorOf(AppColors.of(context), percent),
                  // Пустая часть цифр должна читаться как цифра: тон на шаг
                  // заметнее, чем у пустого трека полос.
                  trackColor: cs.outlineVariant,
                  fontSize: _fontSize,
                  suffix: '%',
                  delay: _delay,
                  semanticsLabel: context.l10n.profileAccuracySemantics(percent),
                ),
              ),
            ),
            const Height(4),
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: secondaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              sub,
              style: textTheme.bodySmall?.copyWith(
                color: secondaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Второстепенная метрика: плашка-фигура, название, «n/всего» и процент.
class _MetricRow extends StatelessWidget {
  static const _plateSize = 40.0;

  /// Фиксированная ширина под «100%», чтобы строка не дёргалась во время
  /// накрутки числа.
  static const _percentWidth = 42.0;

  final ShapePlateKind shape;
  final IconData icon;
  final Color color;
  final String label;
  final String sub;
  final int percent;
  final Duration delay;

  const _MetricRow({
    required this.shape,
    required this.icon,
    required this.color,
    required this.label,
    required this.sub,
    required this.percent,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        ShapePlate(
          kind: shape,
          size: _plateSize,
          color: color.withValues(alpha: 0.22),
          child: Icon(icon, size: 18, color: color),
        ),
        const Width(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Height(2),
              Text(
                sub,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: _percentWidth,
          child: Align(
            alignment: Alignment.centerRight,
            child: CountUpText(
              value: percent,
              suffix: '%',
              delay: delay,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
