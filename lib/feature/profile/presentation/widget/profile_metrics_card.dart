import 'package:flutter/material.dart';
import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/content_card/content_card_type.dart';
import 'package:quizzerg/uikit/motion/count_up_text.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';

/// Сводные числа профиля высоким шрифтом: главное «всего» лежит прямо на
/// карточке, под ним четыре второстепенные плитки.
///
/// Плитки стоят в один ряд, если их содержимое помещается по ширине, иначе —
/// сеткой 2×2. Раскладка считается по конечным значениям, поэтому не
/// меняется, пока числа накручиваются.
class ProfileMetricsCard extends StatelessWidget {
  static const _gap = 8.0;

  final ProfileSummaryEntity summary;

  const ProfileMetricsCard({required this.summary, super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      _MetricData(label: l10n.profileMetricCards, value: summary.totalCards),
      _MetricData(label: l10n.profileMetricWeak, value: summary.weakCardsCount),
      _MetricData(
        label: l10n.profileMetricActiveDays,
        value: summary.activeDaysCount,
      ),
      _MetricData(
        label: l10n.profileMetricAvgPerDay,
        text: summary.avgAnswersPerDay.toStringAsFixed(1),
      ),
    ];

    return ContentCard(
      type: ContentCardType.large,
      padding: const EdgeInsets.all(_gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: _Metric(
              data: _MetricData(
                label: l10n.profileMetricAnswers,
                value: summary.answersTotal,
              ),
              isPrimary: true,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => _MetricTiles(
              tiles: tiles,
              perRow: _fitsInOneRow(context, tiles, constraints.maxWidth)
                  ? tiles.length
                  : 2,
            ),
          ),
        ],
      ),
    );
  }

  /// Хватает ли [maxWidth] на один ряд плиток равной ширины.
  ///
  /// Ширина плитки — по самому широкому содержимому среди всех: число
  /// целиком и самое длинное слово подписи при текущем масштабе шрифта.
  static bool _fitsInOneRow(
    BuildContext context,
    List<_MetricData> tiles,
    double maxWidth,
  ) {
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final numberStyle = _Metric.numberStyle(isPrimary: false);
    final labelStyle = _Metric.labelStyle(context, isPrimary: false);

    double widthOf(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();

      return width;
    }

    var contentWidth = 0.0;
    for (final tile in tiles) {
      final words = tile.label.split(RegExp(r'\s+'));
      // Подпись занимает не больше двух строк: три слова в узкую плитку
      // не уложить.
      if (words.length > _Metric.labelMaxLines) return false;

      for (final (text, style) in [
        (tile.number, numberStyle),
        for (final word in words) (word, labelStyle),
      ]) {
        final width = widthOf(text, style);
        if (width > contentWidth) contentWidth = width;
      }
    }

    final tileWidth = contentWidth.ceilToDouble() + _MetricTile.paddingX * 2;
    final rowWidth = tileWidth * tiles.length + _gap * (tiles.length - 1);

    return rowWidth <= maxWidth;
  }
}

/// Значение метрики: целое [value] накручивается при появлении, дробное
/// передаётся готовой строкой [text].
class _MetricData {
  final String label;
  final int? value;
  final String? text;

  const _MetricData({required this.label, this.value, this.text})
    : assert(
        (value == null) != (text == null),
        'нужно ровно одно из value и text',
      );

  /// Конечный вид числа — по нему считается раскладка.
  String get number => text ?? '$value';
}

/// Плитки равной ширины и высоты по [perRow] в ряду.
class _MetricTiles extends StatelessWidget {
  final List<_MetricData> tiles;
  final int perRow;

  const _MetricTiles({required this.tiles, required this.perRow});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var start = 0; start < tiles.length; start += perRow) ...[
          if (start > 0) const Height(ProfileMetricsCard._gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, tile)
                    in tiles.skip(start).take(perRow).indexed) ...[
                  if (index > 0) const Width(ProfileMetricsCard._gap),
                  Expanded(child: _MetricTile(data: tile)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Второстепенная метрика на тональной плитке.
class _MetricTile extends StatelessWidget {
  static const paddingX = 8.0;

  final _MetricData data;

  const _MetricTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        // Радиус карточки 28 минус её отступ 8.
        borderRadius: BorderRadius.circular(AppDimens.radius20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: paddingX, vertical: 16),
        child: _Metric(data: data),
      ),
    );
  }
}

/// Число высоким шрифтом и подпись вплотную под ним, по центру.
class _Metric extends StatelessWidget {
  static const labelMaxLines = 2;

  final _MetricData data;
  final bool isPrimary;

  const _Metric({required this.data, this.isPrimary = false});

  /// Главное число заметно крупнее остальных четырёх.
  static TextStyle numberStyle({required bool isPrimary}) => appDisplayType(
    size: isPrimary ? 80 : 48,
    wdth: 25,
    opsz: 144,
    weight: FontWeight.w600,
    height: 0.9,
  );

  static TextStyle? labelStyle(
    BuildContext context, {
    required bool isPrimary,
  }) {
    final textTheme = Theme.of(context).textTheme;

    // Жирные: рядом с высокими цифрами обычный вес подписи теряется.
    // Вес задан здесь же, где стиль меряется для раскладки плиток.
    return (isPrimary ? textTheme.labelLarge : textTheme.labelMedium)
        ?.copyWith(fontWeight: FontWeight.w700);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final value = data.value;
    final style = numberStyle(
      isPrimary: isPrimary,
    ).copyWith(color: isPrimary ? cs.primary : cs.onSurface);

    return Column(
      children: [
        // Очень длинное число ужимается, а не обрезается.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: value != null
              ? CountUpText(value: value, style: style)
              : Text(data.number, style: style),
        ),
        Text(
          data.label,
          maxLines: labelMaxLines,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: labelStyle(
            context,
            isPrimary: isPrimary,
          )?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
