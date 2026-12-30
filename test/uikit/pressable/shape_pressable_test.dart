import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

const _cardKey = ValueKey('card');
const _restRadius = 28.0;

void main() {
  late int taps;
  late int longPresses;
  late int innerTaps;

  setUp(() {
    taps = 0;
    longPresses = 0;
    innerTaps = 0;
  });

  Widget app({bool isEnabled = true, bool hasLongPress = false}) => MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(
      body: Center(
        child: ShapePressable.builder(
          onTap: () => taps++,
          onLongPress: hasLongPress ? () => longPresses++ : null,
          isEnabled: isEnabled,
          borderRadius: BorderRadius.circular(_restRadius),
          builder: (context, borderRadius) => Container(
            key: _cardKey,
            width: 240,
            height: 120,
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Colors.indigo,
              borderRadius: borderRadius,
            ),
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => innerTaps++,
            ),
          ),
        ),
      ),
    ),
  );

  double cardRadius(WidgetTester tester) {
    final container = tester.widget<Container>(find.byKey(_cardKey));
    final decoration = container.decoration! as BoxDecoration;

    return (decoration.borderRadius! as BorderRadius).topLeft.x;
  }

  double rippleClipRadius(WidgetTester tester) {
    final clip = tester.widget<ClipRRect>(
      find.descendant(
        of: find.byType(ShapePressable),
        matching: find.byType(ClipRRect),
      ),
    );

    return (clip.borderRadius as BorderRadius).topLeft.x;
  }

  bool isStateLayerShown(WidgetTester tester) {
    final layer = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(ShapePressable),
        matching: find.byType(AnimatedOpacity),
      ),
    );

    return layer.opacity > 0;
  }

  Offset cardBody(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_cardKey)) + const Offset(40, 60);

  testWidgets('при зажатии радиус уменьшается, после отпускания возвращается', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    expect(cardRadius(tester), _restRadius);
    expect(isStateLayerShown(tester), isFalse);

    final gesture = await tester.startGesture(cardBody(tester));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(cardRadius(tester), _restRadius / 2);
    expect(rippleClipRadius(tester), cardRadius(tester));
    expect(isStateLayerShown(tester), isTrue);
    expect(tester.getSize(find.byKey(_cardKey)), const Size(240, 120));

    await gesture.up();
    await tester.pumpAndSettle();

    expect(cardRadius(tester), _restRadius);
    expect(isStateLayerShown(tester), isFalse);
    expect(taps, 1);
  });

  testWidgets('быстрый тап вызывает onTap и успевает показать морфинг', (
    tester,
  ) async {
    await tester.pumpWidget(app());

    await tester.tapAt(cardBody(tester));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(taps, 1);
    expect(cardRadius(tester), lessThan(_restRadius));

    await tester.pumpAndSettle();
    expect(cardRadius(tester), _restRadius);
  });

  testWidgets('долгое нажатие вызывает onLongPress, а не onTap', (
    tester,
  ) async {
    await tester.pumpWidget(app(hasLongPress: true));

    await tester.longPressAt(cardBody(tester));
    await tester.pumpAndSettle();

    expect(longPresses, 1);
    expect(taps, 0);
    expect(cardRadius(tester), _restRadius);
  });

  testWidgets('вложенная кнопка — отдельная цель и не нажимает контейнер', (
    tester,
  ) async {
    await tester.pumpWidget(app());

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(IconButton)),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(cardRadius(tester), _restRadius);
    expect(isStateLayerShown(tester), isFalse);

    await gesture.up();
    await tester.pumpAndSettle();

    expect(innerTaps, 1);
    expect(taps, 0);
  });

  testWidgets('перетаскивание отменяет нажатие без onTap', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: ListView(
            children: [
              ShapePressable.builder(
                onTap: () => taps++,
                borderRadius: BorderRadius.circular(_restRadius),
                builder: (context, borderRadius) => Container(
                  key: _cardKey,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.indigo,
                    borderRadius: borderRadius,
                  ),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(cardBody(tester));
    await tester.pump(const Duration(milliseconds: 150));
    await gesture.moveBy(const Offset(0, -80));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(taps, 0);
    expect(cardRadius(tester), _restRadius);
    expect(isStateLayerShown(tester), isFalse);
  });

  testWidgets('выключенный не реагирует на нажатие', (tester) async {
    await tester.pumpWidget(app(isEnabled: false));

    final gesture = await tester.startGesture(cardBody(tester));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(cardRadius(tester), _restRadius);

    await gesture.up();
    await tester.pumpAndSettle();

    expect(taps, 0);
  });
}
