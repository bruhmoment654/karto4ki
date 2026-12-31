import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';

double _widthOf(String text, {double wdth = 25}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: appDisplayType(
        size: 100,
        wdth: wdth,
        opsz: 144,
        weight: FontWeight.w600,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();

  return width;
}

void main() {
  test('шрифт загружен и узкий: цифра заметно у́же кегля', () {
    // Шрифт-заглушка тестов рисует каждый глиф квадратом в кегль (100).
    expect(_widthOf('0'), lessThan(50));
  });

  test('цифры равной ширины: накрутка числа не меняет ширину', () {
    final widths = [
      for (var digit = 0; digit <= 9; digit++) _widthOf('$digit'),
    ];

    expect(widths.toSet(), hasLength(1), reason: '$widths');
    expect(_widthOf('111'), _widthOf('888'));
  });

  test('ось ширины действует: wdth 25 у́же, чем wdth 100', () {
    expect(_widthOf('07 30'), lessThan(_widthOf('07 30', wdth: 100)));
  });
}
