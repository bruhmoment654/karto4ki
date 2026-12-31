import 'package:flutter/widgets.dart';

/// Семейство высокого узкого шрифта — Roboto Flex (variable: оси `wght`,
/// `wdth`, `opsz`).
const appDisplayFontFamily = 'RobotoFlex';

/// Стиль высокого узкого шрифта для крупных цифр и коротких меток.
///
/// Единственный источник таких стилей: в виджетах `fontFamily` и
/// `fontVariations` руками не пишутся. Основной текст приложения остаётся
/// на шрифте темы.
///
/// [wdth] — ось ширины (25 — самый узкий), [opsz] — оптический размер.
/// Вес идёт через [weight]: ось `wght` Flutter выставляет сам. Цвет
/// добавляется через `copyWith`.
///
/// Цифры Roboto Flex равноширинные, поэтому число, которое накручивается,
/// не меняет ширину.
TextStyle appDisplayType({
  required double size,
  required double wdth,
  required double opsz,
  required FontWeight weight,
  double? height,
}) => TextStyle(
  fontFamily: appDisplayFontFamily,
  fontSize: size,
  fontWeight: weight,
  height: height,
  letterSpacing: 0,
  // Высота строки делится поровну сверху и снизу: с height < 1 глифы не
  // сползают, и подпись встаёт вплотную к числу.
  leadingDistribution: TextLeadingDistribution.even,
  fontVariations: [FontVariation('wdth', wdth), FontVariation('opsz', opsz)],
);
