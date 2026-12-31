import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/motion/count_up_text.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';

/// Плитки метрик: высокое число по центру и жирная подпись вплотную под
/// ним, на поверхности на шаг светлее карточки.
///
/// Плитки стоят в один ряд, если их содержимое помещается по ширине, иначе —
/// по две в ряд. Раскладка считается по конечным значениям, поэтому не
/// меняется, пока числа накручиваются.
///
/// Ставится в карточку r28 с отступом [gap]: радиус плитки — 28 минус
/// отступ.
class MetricTiles extends StatelessWidget {
  /// Зазор между плитками и отступ карточки вокруг них.
  static const gap = 8.0;

  final List<MetricTileData> tiles;

  const MetricTiles({required this.tiles, super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => _MetricTileGrid(
        tiles: tiles,
        perRow: _fitsInOneRow(context, tiles, constraints.maxWidth)
            ? tiles.length
            : 2,
      ),
    );
  }

  /// Хватает ли [maxWidth] на один ряд плиток равной ширины.
  ///
  /// Ширина плитки — по самому широкому содержимому среди всех: число
  /// целиком и самое длинное слово подписи при текущем масштабе шрифта.
  static bool _fitsInOneRow(
    BuildContext context,
    List<MetricTileData> tiles,
    double maxWidth,
  ) {
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final numberStyle = _Metric.numberStyle();
    final labelStyle = _Metric.labelStyle(context);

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
    final rowWidth = tileWidth * tiles.length + gap * (tiles.length - 1);

    return rowWidth <= maxWidth;
  }
}

/// Значение метрики: целое [value] накручивается при появлении, дробное
/// передаётся готовой строкой [text].
class MetricTileData {
  final String label;
  final int? value;
  final String? text;

  const MetricTileData({required this.label, this.value, this.text})
    : assert(
        (value == null) != (text == null),
        'нужно ровно одно из value и text',
      );

  /// Конечный вид числа — по нему считается раскладка.
  String get number => text ?? '$value';
}

/// Плитки равной ширины и высоты по [perRow] в ряду.
class _MetricTileGrid extends StatelessWidget {
  final List<MetricTileData> tiles;
  final int perRow;

  const _MetricTileGrid({required this.tiles, required this.perRow});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var start = 0; start < tiles.length; start += perRow) ...[
          if (start > 0) const Height(MetricTiles.gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, tile)
                    in tiles.skip(start).take(perRow).indexed) ...[
                  if (index > 0) const Width(MetricTiles.gap),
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

  final MetricTileData data;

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

  final MetricTileData data;

  const _Metric({required this.data});

  static TextStyle numberStyle() => appDisplayType(
    size: 48,
    wdth: 25,
    opsz: 144,
    weight: FontWeight.w600,
    height: 0.9,
  );

  // Жирные: рядом с высокими цифрами обычный вес подписи теряется.
  // Вес задан здесь же, где стиль меряется для раскладки плиток.
  static TextStyle? labelStyle(BuildContext context) => Theme.of(
    context,
  ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final value = data.value;
    final style = numberStyle().copyWith(color: cs.onSurface);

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
          style: labelStyle(context)?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
