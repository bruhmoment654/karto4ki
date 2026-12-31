import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';

/// Высокое число, которое само служит шкалой: глифы залиты снизу вверх
/// цветом [color] на долю [fraction], остальное — [trackColor].
///
/// Рядом у базовой линии стоит низкий [suffix] обычным шрифтом (например
/// «%») — как «AM» возле высоких цифр.
///
/// При появлении заливка поднимается от нуля, число накручивается; ширина
/// сразу зарезервирована под конечное значение. reduced-motion
/// ([AppMotion.reduced]): сразу финал.
class FillNumber extends StatefulWidget {
  /// Высота цифр Roboto Flex от базовой линии, в долях кегля. Уровень
  /// заливки считается от цифр, а не от строки: строка выше глифов, и 50 %
  /// по строке легло бы не посередине цифр.
  static const figureHeight = 0.712;

  /// Зазор между числом и суффиксом.
  static const _suffixGap = 2.0;

  final int value;

  /// Доля заливки, 0..1.
  final double fraction;
  final Color color;
  final Color trackColor;

  /// Кегль числа.
  final double fontSize;
  final String? suffix;

  /// Стиль суффикса; цвет берётся из [color].
  final TextStyle? suffixStyle;

  /// Задержка перед стартом (для каскада с соседними числами).
  final Duration delay;
  final String? semanticsLabel;

  const FillNumber({
    required this.value,
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.fontSize,
    this.suffix,
    this.suffixStyle,
    this.delay = Duration.zero,
    this.semanticsLabel,
    super.key,
  });

  @override
  State<FillNumber> createState() => _FillNumberState();
}

class _FillNumberState extends State<FillNumber> {
  Timer? _delayTimer;
  late bool _isStarted = widget.delay == Duration.zero;

  @override
  void initState() {
    super.initState();
    if (!_isStarted) {
      _delayTimer = Timer(
        widget.delay,
        () => setState(() => _isStarted = true),
      );
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReduced = AppMotion.reduced(context);
    final suffix = widget.suffix;
    final textDirection = Directionality.of(context);
    // Крупное число растёт с системным шрифтом, но не безгранично: иначе
    // оно вытеснит соседние метрики.
    final textScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: 1.3);
    final numberStyle = appDisplayType(
      size: widget.fontSize,
      wdth: 25,
      opsz: 144,
      weight: FontWeight.w600,
      height: 0.8,
    );
    final suffixStyle = (widget.suffixStyle ?? const TextStyle()).copyWith(
      color: widget.color,
    );

    return Semantics(
      label: widget.semanticsLabel,
      container: widget.semanticsLabel != null,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: _isStarted || isReduced ? 1 : 0),
          duration: isReduced ? Duration.zero : AppMotion.fill,
          curve: AppMotion.emphasized,
          builder: (context, progress, _) => CustomPaint(
            painter: _FillNumberPainter(
              text: '${(widget.value * progress).round()}',
              // Место — под конечное значение: цифры равной ширины, и блок
              // не дёргается, пока число накручивается.
              finalText: '${widget.value}',
              fraction: widget.fraction.clamp(0, 1) * progress,
              color: widget.color,
              trackColor: widget.trackColor,
              numberStyle: numberStyle,
              suffix: suffix,
              suffixStyle: suffixStyle,
              textDirection: textDirection,
              textScaler: textScaler,
            ),
            size: _FillNumberPainter.sizeOf(
              finalText: '${widget.value}',
              numberStyle: numberStyle,
              suffix: suffix,
              suffixStyle: suffixStyle,
              textDirection: textDirection,
              textScaler: textScaler,
            ),
          ),
        ),
      ),
    );
  }
}

class _FillNumberPainter extends CustomPainter {
  final String text;
  final String finalText;
  final double fraction;
  final Color color;
  final Color trackColor;
  final TextStyle numberStyle;
  final String? suffix;
  final TextStyle suffixStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;

  const _FillNumberPainter({
    required this.text,
    required this.finalText,
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.numberStyle,
    required this.suffix,
    required this.suffixStyle,
    required this.textDirection,
    required this.textScaler,
  });

  static Size sizeOf({
    required String finalText,
    required TextStyle numberStyle,
    required String? suffix,
    required TextStyle suffixStyle,
    required TextDirection textDirection,
    required TextScaler textScaler,
  }) {
    final number = _layout(finalText, numberStyle, textDirection, textScaler);
    var width = number.width;
    if (suffix != null) {
      final suffixPainter = _layout(
        suffix,
        suffixStyle,
        textDirection,
        textScaler,
      );
      width += FillNumber._suffixGap + suffixPainter.width;
      suffixPainter.dispose();
    }
    final size = Size(width, number.height);
    number.dispose();

    return size;
  }

  static TextPainter _layout(
    String text,
    TextStyle style,
    TextDirection textDirection,
    TextScaler textScaler,
  ) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    // Геометрия — по конечному числу: базовая линия и ширина не зависят от
    // того, какая цифра сейчас показана.
    final reserved = _layout(finalText, numberStyle, textDirection, textScaler);
    final baseline = reserved.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    final numberWidth = reserved.width;
    final numberHeight = reserved.height;
    reserved.dispose();

    final figureTop =
        baseline -
        FillNumber.figureHeight * textScaler.scale(numberStyle.fontSize ?? 0);
    final level = baseline - (baseline - figureTop) * fraction;

    // Кисть живёт в координатах холста. Здесь холст — сам виджет, поэтому
    // уровень заливки стоит на цифрах и не уезжает при прокрутке.
    final Paint foreground;
    if (fraction <= 0) {
      foreground = Paint()..color = trackColor;
    } else if (fraction >= 1) {
      foreground = Paint()..color = color;
    } else {
      final stop = (level / numberHeight).clamp(0.0, 1.0);
      foreground = Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, numberHeight),
          [trackColor, trackColor, color, color],
          [0, stop, stop, 1],
        );
    }

    final number = _layout(
      text,
      numberStyle.copyWith(foreground: foreground),
      textDirection,
      textScaler,
    );
    // Пока число короче конечного, оно прижато к суффиксу.
    number.paint(canvas, Offset(numberWidth - number.width, 0));
    number.dispose();

    final suffix = this.suffix;
    if (suffix == null) return;

    final suffixPainter = _layout(
      suffix,
      suffixStyle,
      textDirection,
      textScaler,
    );
    final suffixBaseline = suffixPainter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    suffixPainter
      ..paint(
        canvas,
        Offset(numberWidth + FillNumber._suffixGap, baseline - suffixBaseline),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_FillNumberPainter oldDelegate) =>
      text != oldDelegate.text ||
      finalText != oldDelegate.finalText ||
      fraction != oldDelegate.fraction ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      numberStyle != oldDelegate.numberStyle ||
      suffix != oldDelegate.suffix ||
      suffixStyle != oldDelegate.suffixStyle ||
      textDirection != oldDelegate.textDirection ||
      textScaler != oldDelegate.textScaler;
}
