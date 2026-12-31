import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/uikit/progress/fill_number.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';

const _fontSize = 200.0;
const _fill = Color(0xFFFF0000);
const _track = Color(0xFF0000FF);
const _key = ValueKey('fill-number');

TextStyle get _numberStyle => appDisplayType(
  size: _fontSize,
  wdth: 25,
  opsz: 144,
  weight: FontWeight.w600,
  height: 0.8,
);

/// Базовая линия числа от верха его бокса.
double _baselineOf(String text) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: _numberStyle),
    textDirection: TextDirection.ltr,
  )..layout();
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  painter.dispose();

  return baseline;
}

Future<void> _pump(
  WidgetTester tester, {
  required int value,
  required double fraction,
  bool isReduced = true,
  String? suffix,
  double? wavePhase,
}) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: isReduced),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        body: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: _key,
            child: FillNumber(
              value: value,
              fraction: fraction,
              color: _fill,
              trackColor: _track,
              fontSize: _fontSize,
              suffix: suffix,
              wavePhase: wavePhase,
            ),
          ),
        ),
      ),
    ),
  ),
);

/// Строки снимка, в которых есть пиксели заливки и трека:
/// (первая и последняя строка заливки, первая и последняя строка трека).
Future<({int? fillTop, int? fillBottom, int? trackTop, int? trackBottom})>
_inkRows(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_key));
  late ui.Image image;
  late ByteData bytes;
  await tester.runAsync(() async {
    image = await boundary.toImage();
    bytes = (await image.toByteData())!;
  });

  int? fillTop;
  int? fillBottom;
  int? trackTop;
  int? trackBottom;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final offset = (y * image.width + x) * 4;
      final red = bytes.getUint8(offset);
      final green = bytes.getUint8(offset + 1);
      final blue = bytes.getUint8(offset + 2);
      // Только чистые цвета: сглаженные края глифов не считаются.
      if (red > 240 && green < 15 && blue < 15) {
        fillTop ??= y;
        fillBottom = y;
      } else if (blue > 240 && green < 15 && red < 15) {
        trackTop ??= y;
        trackBottom = y;
      }
    }
  }
  image.dispose();

  return (
    fillTop: fillTop,
    fillBottom: fillBottom,
    trackTop: trackTop,
    trackBottom: trackBottom,
  );
}

void main() {
  testWidgets('высота цифр шрифта совпадает с константой figureHeight', (
    tester,
  ) async {
    // «17» — цифры с плоским верхом и низом, без выноса за линии.
    await _pump(tester, value: 17, fraction: 1);
    final rows = await _inkRows(tester);
    final baseline = _baselineOf('17');

    expect(rows.fillBottom! + 1, closeTo(baseline, 2));
    expect(
      (baseline - rows.fillTop!) / _fontSize,
      closeTo(FillNumber.figureHeight, 0.012),
    );
  });

  for (final percent in [1, 50, 89]) {
    testWidgets('при $percent % граница заливки стоит на $percent % высоты '
        'цифр', (tester) async {
      await _pump(tester, value: 17, fraction: percent / 100);
      final rows = await _inkRows(tester);
      final baseline = _baselineOf('17');
      final expected =
          baseline - FillNumber.figureHeight * _fontSize * percent / 100;

      // Граница чёткая: заливка начинается сразу под треком.
      expect(rows.fillTop, closeTo(expected, 2));
      expect(rows.trackBottom! + 1, closeTo(expected, 2));
    });
  }

  testWidgets('при 0 % заливки нет, при 100 % нет трека', (tester) async {
    await _pump(tester, value: 80, fraction: 0);
    var rows = await _inkRows(tester);
    expect(rows.fillTop, isNull);
    expect(rows.trackTop, isNotNull);

    await _pump(tester, value: 80, fraction: 1);
    rows = await _inkRows(tester);
    expect(rows.trackTop, isNull);
    expect(rows.fillTop, isNotNull);
  });

  testWidgets('с анимацией заливка поднимается от нуля до значения, '
      'ширина блока не меняется', (tester) async {
    await _pump(tester, value: 17, fraction: 0.5, isReduced: false);
    final widthAtStart = tester.getSize(find.byType(FillNumber)).width;
    expect((await _inkRows(tester)).fillTop, isNull);

    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getSize(find.byType(FillNumber)).width, widthAtStart);

    // Волна бежит бесконечно, поэтому не pumpAndSettle, а время подъёма.
    await tester.pump(const Duration(seconds: 2));
    final rows = await _inkRows(tester);
    const figure = FillNumber.figureHeight * _fontSize;
    final level = _baselineOf('17') - figure * 0.5;

    // Граница колышется вокруг уровня не дальше амплитуды волны.
    expect(rows.fillTop, closeTo(level, figure * 0.05 + 2));
    expect(rows.trackBottom, closeTo(level, figure * 0.05 + 2));
    expect(tester.getSize(find.byType(FillNumber)).width, widthAtStart);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('волна не тикает, когда виджет не виден (TickerMode выключен)', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TickerMode(
          enabled: false,
          child: FillNumber(
            value: 50,
            fraction: 0.5,
            color: _fill,
            trackColor: _track,
            fontSize: 100,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('с заданной фазой волна стоит: после подъёма анимаций нет', (
    tester,
  ) async {
    await _pump(
      tester,
      value: 17,
      fraction: 0.5,
      isReduced: false,
      wavePhase: 0.25,
    );
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('однозначное число занимает слот двузначного, трёхзначное '
      'шире', (tester) async {
    await _pump(tester, value: 0, fraction: 0, suffix: '%');
    final oneDigit = tester.getSize(find.byType(FillNumber)).width;

    await _pump(tester, value: 89, fraction: 0.89, suffix: '%');
    final twoDigits = tester.getSize(find.byType(FillNumber)).width;

    await _pump(tester, value: 100, fraction: 1, suffix: '%');
    final threeDigits = tester.getSize(find.byType(FillNumber)).width;

    expect(oneDigit, twoDigits);
    expect(threeDigits, greaterThan(twoDigits));
  });

  testWidgets('суффикс залит на ту же долю высоты своих глифов', (
    tester,
  ) async {
    // Число без заливаемых пикселей не бывает, поэтому меряем один суффикс:
    // у числа «1» при 50 % граница известна, всё, что правее слота числа, —
    // суффикс.
    await _pump(tester, value: 11, fraction: 0.5, suffix: '%');
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_key),
    );
    late ui.Image image;
    late ByteData bytes;
    await tester.runAsync(() async {
      image = await boundary.toImage();
      bytes = (await image.toByteData())!;
    });

    await _pump(tester, value: 11, fraction: 0.5);
    final numberWidth = tester.getSize(find.byType(FillNumber)).width.ceil();

    int? fillTop;
    int? fillBottom;
    int? trackTop;
    for (var y = 0; y < image.height; y++) {
      for (var x = numberWidth; x < image.width; x++) {
        final offset = (y * image.width + x) * 4;
        final red = bytes.getUint8(offset);
        final green = bytes.getUint8(offset + 1);
        final blue = bytes.getUint8(offset + 2);
        if (red > 240 && green < 15 && blue < 15) {
          fillTop ??= y;
          fillBottom = y;
        } else if (blue > 240 && green < 15 && red < 15) {
          trackTop ??= y;
        }
      }
    }
    image.dispose();

    // Верх пустой части, граница и низ заливки: граница — посередине.
    expect(trackTop, isNotNull);
    expect(fillTop, isNotNull);
    final middle = (trackTop! + fillBottom! + 1) / 2;
    expect(fillTop, closeTo(middle, 3));
  });

  testWidgets('reduced motion: финальная заливка на первом же кадре', (
    tester,
  ) async {
    await _pump(tester, value: 17, fraction: 0.5);
    final rows = await _inkRows(tester);
    final expected =
        _baselineOf('17') - FillNumber.figureHeight * _fontSize * 0.5;

    expect(rows.fillTop, closeTo(expected, 2));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('семантика отдаёт подпись целиком', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FillNumber(
            value: 89,
            fraction: 0.89,
            color: _fill,
            trackColor: _track,
            fontSize: 100,
            suffix: '%',
            semanticsLabel: 'Точность 89 %',
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Точность 89 %'), findsOneWidget);
  });
}
