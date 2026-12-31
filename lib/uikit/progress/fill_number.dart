import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';

/// Высокое число, которое само служит шкалой: глифы залиты снизу вверх
/// цветом [color] на долю [fraction], остальное — [trackColor]. Верх
/// заливки — бегущая волна, как у «воды» в `LiquidScoreRing`.
///
/// Рядом у базовой линии стоит низкий [suffix] (например «%») — как «AM»
/// возле высоких цифр. Он залит так же: на ту же долю высоты своих глифов.
///
/// При появлении заливка поднимается от нуля, число накручивается; ширина
/// сразу зарезервирована под конечное значение, а у однозначного числа —
/// как под двузначное, чтобы суффикс и подписи стояли на одном месте.
///
/// Волна бежит, пока виджет виден: вне активного `TickerMode` она стоит.
/// reduced-motion ([AppMotion.reduced]): сразу финал, граница — прямая.
class FillNumber extends StatefulWidget {
  /// Высота цифр и знака «%» Roboto Flex от базовой линии, в долях кегля.
  /// Уровень заливки считается от глифов, а не от строки: строка выше
  /// глифов, и 50 % по строке легло бы не посередине цифр.
  static const figureHeight = 0.712;

  /// Наименьшее число знакомест под число.
  static const minDigits = 2;

  /// Кегль суффикса в долях кегля числа, если [suffixFontSize] не задан.
  static const _suffixScale = 0.15;

  /// Зазор между числом и суффиксом.
  static const _suffixGap = 2.0;

  /// Амплитуда волны в долях высоты глифа: небольшая, уровень читается.
  static const _waveAmplitude = 0.045;

  /// У краёв шкалы волна сходит на нет: при 0 % её нет, при 100 % глифы
  /// залиты целиком.
  static const _waveEdge = 0.08;

  /// Один проход волны на длину волны — как у `LiquidScoreRing`.
  static const _driftPeriod = Duration(seconds: 3);

  final int value;

  /// Доля заливки, 0..1.
  final double fraction;

  /// Цвет заливки. Выбор цвета по значению — на стороне вызова.
  final Color color;

  /// Тон незалитой части глифов.
  final Color trackColor;

  /// Кегль числа.
  final double fontSize;
  final String? suffix;

  /// Кегль суффикса; по умолчанию — доля кегля числа.
  final double? suffixFontSize;

  /// Задержка перед стартом (для каскада с соседними числами).
  final Duration delay;

  /// Фаза волны 0..1. Задана — волна стоит в этой фазе (снимки, каталог);
  /// `null` — волна бежит.
  final double? wavePhase;

  /// `false` — граница заливки прямая и ничего не тикает. Для списков:
  /// бесконечная волна в каждой строке слишком дорога.
  final bool isWavy;

  /// `false` — число и заливка сразу конечные, без подъёма при появлении.
  /// Читается один раз, при первом показе.
  final bool isAnimated;
  final String? semanticsLabel;

  const FillNumber({
    required this.value,
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.fontSize,
    this.suffix,
    this.suffixFontSize,
    this.delay = Duration.zero,
    this.wavePhase,
    this.isWavy = true,
    this.isAnimated = true,
    this.semanticsLabel,
    super.key,
  });

  /// Процент в строке списка: небольшое число в конце строки, прямая
  /// граница заливки без волны (в списке десятки строк), слот под
  /// двузначное число и мелкий, но читаемый «%».
  ///
  /// Один вид для всех списков: статистика, группы, тесты группы.
  const FillNumber.list({
    required int percent,
    required this.color,
    required this.trackColor,
    this.isAnimated = true,
    this.semanticsLabel,
    super.key,
  }) : value = percent,
       fraction = percent / 100,
       fontSize = listFontSize,
       suffix = '%',
       suffixFontSize = _listSuffixFontSize,
       delay = Duration.zero,
       wavePhase = null,
       isWavy = false;

  /// Крупный процент, один на экран или карточку: с волной и «%» в долю
  /// кегля. Общий вид профиля, шапки результата и сводки группы; кегль —
  /// под высоту блока.
  const FillNumber.hero({
    required int percent,
    required this.color,
    required this.trackColor,
    this.fontSize = heroFontSize,
    this.delay = Duration.zero,
    this.wavePhase,
    this.semanticsLabel,
    super.key,
  }) : value = percent,
       fraction = percent / 100,
       suffix = '%',
       suffixFontSize = null,
       isWavy = true,
       isAnimated = true;

  /// Кегль числа в строке списка: высота двух строк текста.
  static const listFontSize = 56.0;

  /// «%» в списке крупнее доли по умолчанию: при малом числе он нечитаем.
  static const _listSuffixFontSize = 12.0;

  /// Кегль крупного процента по умолчанию.
  static const heroFontSize = 132.0;

  /// Ширина процента в строке списка — чтобы соседний текст посчитал своё
  /// место до вёрстки.
  static double listWidthOf(BuildContext context, {required int percent}) =>
      widthOf(
        context,
        value: percent,
        fontSize: listFontSize,
        suffix: '%',
        suffixFontSize: _listSuffixFontSize,
      );

  /// Ширина, которую займёт число [value] с [suffix] при кегле [fontSize]:
  /// чтобы соседний текст мог посчитать своё место до вёрстки.
  static double widthOf(
    BuildContext context, {
    required int value,
    required double fontSize,
    String? suffix,
    double? suffixFontSize,
  }) => _FillNumberLayout.of(
    context,
    value: value,
    fontSize: fontSize,
    suffix: suffix,
    suffixFontSize: suffixFontSize,
  ).size.width;

  @override
  State<FillNumber> createState() => _FillNumberState();
}

class _FillNumberState extends State<FillNumber> with TickerProviderStateMixin {
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: AppMotion.fill,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _rise,
    curve: AppMotion.emphasized,
  );
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: FillNumber._driftPeriod,
  );

  Timer? _delayTimer;
  bool _isStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isReduced = AppMotion.reduced(context);
    if (isReduced || (!widget.isAnimated && !_isStarted)) {
      _delayTimer?.cancel();
      _rise.value = 1;
      _isStarted = true;
      // Без подъёма, но с волной: она стартует сразу.
      if (isReduced || !widget.isWavy || widget.wavePhase != null) {
        _drift.stop();
      } else if (!_drift.isAnimating) {
        _drift.repeat();
      }

      return;
    }
    if (_isStarted) return;
    _isStarted = true;

    if (widget.delay == Duration.zero) {
      _start();
    } else {
      _delayTimer = Timer(widget.delay, _start);
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _rise.dispose();
    _drift.dispose();
    super.dispose();
  }

  void _start() {
    if (!mounted) return;
    _rise.forward();
    if (widget.isWavy && widget.wavePhase == null) _drift.repeat();
  }

  @override
  Widget build(BuildContext context) {
    final isReduced = AppMotion.reduced(context);
    final layout = _FillNumberLayout.of(
      context,
      value: widget.value,
      fontSize: widget.fontSize,
      suffix: widget.suffix,
      suffixFontSize: widget.suffixFontSize,
    );

    return Semantics(
      label: widget.semanticsLabel,
      container: widget.semanticsLabel != null,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: layout.size,
            painter: _FillNumberPainter(
              layout: layout,
              value: widget.value,
              fraction: widget.fraction.clamp(0, 1).toDouble(),
              color: widget.color,
              trackColor: widget.trackColor,
              progress: _progress,
              drift: _drift,
              wavePhase: widget.wavePhase,
              isWavy: widget.isWavy && !isReduced,
            ),
          ),
        ),
      ),
    );
  }
}

/// Геометрия блока: считается один раз на сборку, а не на кадр.
class _FillNumberLayout {
  final TextStyle numberStyle;
  final String? suffix;
  final TextStyle suffixStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;

  /// Ширина слота числа: под все знакоместа.
  late final double numberWidth;
  late final double height;

  /// Базовая линия числа от верха блока.
  late final double baseline;
  late final double suffixWidth;
  late final double suffixBaseline;

  factory _FillNumberLayout.of(
    BuildContext context, {
    required int value,
    required double fontSize,
    required String? suffix,
    required double? suffixFontSize,
  }) {
    final suffixSize = suffixFontSize ?? fontSize * FillNumber._suffixScale;

    return _FillNumberLayout(
      digits: math.max('$value'.length, FillNumber.minDigits),
      numberStyle: appDisplayType(
        size: fontSize,
        wdth: 25,
        opsz: 144,
        weight: FontWeight.w600,
        height: 0.8,
      ),
      suffix: suffix,
      // Суффикс — тот же шрифт обычной ширины: высота его глифов известна,
      // и уровень заливки ложится на ту же долю, что у цифр.
      suffixStyle: appDisplayType(
        size: suffixSize,
        wdth: 100,
        opsz: suffixSize.clamp(8, 144),
        weight: FontWeight.w700,
        height: 1,
      ),
      textDirection: Directionality.of(context),
      // Крупное число растёт с системным шрифтом, но не безгранично: иначе
      // оно вытеснит соседние метрики.
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
    );
  }

  _FillNumberLayout({
    required int digits,
    required this.numberStyle,
    required this.suffix,
    required this.suffixStyle,
    required this.textDirection,
    required this.textScaler,
  }) {
    // Цифры равной ширины: слот из нулей подходит любому числу той же
    // длины.
    final slot = painterOf('0' * digits, numberStyle);
    numberWidth = slot.width;
    height = slot.height;
    baseline = slot.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    slot.dispose();

    final suffix = this.suffix;
    if (suffix == null) {
      suffixWidth = 0;
      suffixBaseline = 0;
    } else {
      final painter = painterOf(suffix, suffixStyle);
      suffixWidth = painter.width;
      suffixBaseline = painter.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      painter.dispose();
    }
  }

  Size get size => Size(
    numberWidth + (suffix == null ? 0 : FillNumber._suffixGap + suffixWidth),
    height,
  );

  /// Высота глифов числа и суффикса в пикселях.
  double get numberFigure => _figureOf(numberStyle);
  double get suffixFigure => _figureOf(suffixStyle);

  TextPainter painterOf(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();

  double _figureOf(TextStyle style) =>
      FillNumber.figureHeight * textScaler.scale(style.fontSize ?? 0);
}

class _FillNumberPainter extends CustomPainter {
  final _FillNumberLayout layout;
  final int value;
  final double fraction;
  final Color color;
  final Color trackColor;
  final Animation<double> progress;
  final Animation<double> drift;
  final double? wavePhase;
  final bool isWavy;

  _FillNumberPainter({
    required this.layout,
    required this.value,
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.progress,
    required this.drift,
    required this.wavePhase,
    required this.isWavy,
  }) : super(repaint: Listenable.merge([progress, drift]));

  @override
  void paint(Canvas canvas, Size size) {
    final filled = fraction * progress.value;
    final phase = wavePhase ?? drift.value;
    final text = '${(value * progress.value).round()}';

    // Конечное число короче слота (однозначное): оно стоит у левого края,
    // суффикс — сразу за ним, запас слота остаётся справа. Число, которое
    // только накручивается до двузначного, прижато к суффиксу, чтобы тот не
    // прыгал.
    final target = layout.painterOf('$value', layout.numberStyle);
    final targetWidth = target.width;
    target.dispose();
    final isShort = targetWidth < layout.numberWidth;
    final probe = layout.painterOf(text, layout.numberStyle);
    final numberLeft = isShort ? 0.0 : layout.numberWidth - probe.width;
    probe.dispose();
    final suffixLeft = isShort ? targetWidth : layout.numberWidth;

    _paintRun(
      canvas,
      text: text,
      style: layout.numberStyle,
      origin: Offset(numberLeft, 0),
      baseline: layout.baseline,
      figure: layout.numberFigure,
      filled: filled,
      phase: phase,
    );

    final suffix = layout.suffix;
    if (suffix == null) return;

    _paintRun(
      canvas,
      text: suffix,
      style: layout.suffixStyle,
      origin: Offset(
        suffixLeft + FillNumber._suffixGap,
        layout.baseline - layout.suffixBaseline,
      ),
      baseline: layout.baseline,
      figure: layout.suffixFigure,
      filled: filled,
      phase: phase,
    );
  }

  /// Рисует текст дважды: залитую часть под волной и приглушённую над ней.
  ///
  /// Кисть-градиент дала бы только прямую границу, поэтому заливка
  /// обрезается контуром волны; сами цвета по-прежнему лежат в глифах.
  void _paintRun(
    Canvas canvas, {
    required String text,
    required TextStyle style,
    required Offset origin,
    required double baseline,
    required double figure,
    required double filled,
    required double phase,
  }) {
    void paintText(Color textColor) {
      layout.painterOf(text, style.copyWith(color: textColor))
        ..paint(canvas, origin)
        ..dispose();
    }

    if (filled <= 0) return paintText(trackColor);
    if (filled >= 1) return paintText(color);

    // Запас вокруг блока: глифы выходят за строку высотой меньше кегля.
    final bounds = Rect.fromLTRB(
      -figure,
      baseline - figure * 2,
      layout.size.width + figure,
      baseline + figure,
    );
    final below = _belowWave(
      bounds: bounds,
      level: baseline - figure * filled,
      amplitude: isWavy
          ? figure *
                FillNumber._waveAmplitude *
                math.min(1, math.min(filled, 1 - filled) / FillNumber._waveEdge)
          : 0,
      // Длина волны — от кегля числа: у числа и суффикса одна волна.
      waveLength: layout.textScaler.scale(layout.numberStyle.fontSize ?? 1),
      phase: phase,
    );
    final above = Path.combine(
      PathOperation.difference,
      Path()..addRect(bounds),
      below,
    );

    canvas
      ..save()
      ..clipPath(below);
    paintText(color);
    canvas
      ..restore()
      ..save()
      ..clipPath(above);
    paintText(trackColor);
    canvas.restore();
  }

  /// Область под границей заливки: синусоида на уровне [level], бегущая по
  /// горизонтали; при нулевой амплитуде — прямая.
  Path _belowWave({
    required Rect bounds,
    required double level,
    required double amplitude,
    required double waveLength,
    required double phase,
  }) {
    if (amplitude <= 0) {
      return Path()..addRect(
        Rect.fromLTRB(bounds.left, level, bounds.right, bounds.bottom),
      );
    }

    final path = Path()..moveTo(bounds.left, bounds.bottom);
    for (var x = bounds.left; x <= bounds.right; x += 1) {
      path.lineTo(
        x,
        level + amplitude * math.sin((x / waveLength + phase) * 2 * math.pi),
      );
    }

    return path
      ..lineTo(bounds.right, bounds.bottom)
      ..close();
  }

  @override
  bool shouldRepaint(_FillNumberPainter oldDelegate) =>
      value != oldDelegate.value ||
      fraction != oldDelegate.fraction ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      wavePhase != oldDelegate.wavePhase ||
      isWavy != oldDelegate.isWavy ||
      layout.size != oldDelegate.layout.size ||
      layout.numberStyle != oldDelegate.layout.numberStyle ||
      layout.suffix != oldDelegate.layout.suffix ||
      layout.suffixStyle != oldDelegate.layout.suffixStyle ||
      layout.textScaler != oldDelegate.layout.textScaler;
}
