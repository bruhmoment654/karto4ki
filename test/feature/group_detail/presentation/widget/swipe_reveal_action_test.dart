import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/group_detail/presentation/widget/swipe_reveal_action.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';

/// Ширина кнопки вместе с зазором: дальше карточка не сдвигается.
const _revealExtent = 80.0;

void main() {
  late List<String> removed;
  late List<String> tapped;

  Future<void> pumpList(WidgetTester tester, {bool enabled = true}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SwipeRevealScope(
            child: ListView(
              children: [
                for (final id in ['a', 'b'])
                  SwipeRevealAction(
                    enabled: enabled,
                    icon: Icons.delete_outline_rounded,
                    actionLabel: 'Убрать',
                    borderRadius: BorderRadius.circular(16),
                    onActionPressed: () => removed.add(id),
                    child: GestureDetector(
                      key: ValueKey(id),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => tapped.add(id),
                      child: const SizedBox(height: 80, width: double.infinity),
                    ),
                  ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Finder card(String id) => find.byKey(ValueKey(id));

  Future<void> swipe(WidgetTester tester, String id, double dx) async {
    // У открытой карточки жесты перехватывает обёртка, а не сама карточка.
    await tester.drag(card(id), Offset(dx, 0), warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  setUp(() {
    removed = [];
    tapped = [];
  });

  testWidgets('смах влево показывает кнопку и не удаляет', (tester) async {
    await pumpList(tester);

    await swipe(tester, 'a', -300);

    expect(removed, isEmpty);
    expect(find.byKey(SwipeRevealAction.actionKey), findsOneWidget);
    // Карточка сдвинута ровно на ширину кнопки, а не унесена целиком.
    expect(tester.getTopLeft(card('a')).dx, -_revealExtent);
  });

  testWidgets('короткий смах не открывает кнопку', (tester) async {
    await pumpList(tester);

    await swipe(tester, 'a', -30);

    expect(find.byKey(SwipeRevealAction.actionKey), findsNothing);
    expect(tester.getTopLeft(card('a')).dx, 0);
  });

  testWidgets('нажатие на кнопку удаляет', (tester) async {
    await pumpList(tester);
    await swipe(tester, 'a', -300);

    await tester.tap(find.byKey(SwipeRevealAction.actionKey));
    await tester.pumpAndSettle();

    expect(removed, ['a']);
  });

  testWidgets('обратный смах прячет кнопку', (tester) async {
    await pumpList(tester);
    await swipe(tester, 'a', -300);

    await swipe(tester, 'a', 300);

    expect(find.byKey(SwipeRevealAction.actionKey), findsNothing);
    expect(tester.getTopLeft(card('a')).dx, 0);
    expect(removed, isEmpty);
  });

  testWidgets('тап по открытой карточке прячет кнопку, а не открывает её', (
    tester,
  ) async {
    await pumpList(tester);
    await swipe(tester, 'a', -300);

    await tester.tap(card('a'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byKey(SwipeRevealAction.actionKey), findsNothing);
    expect(tapped, isEmpty);

    await tester.tap(card('a'));
    expect(tapped, ['a']);
  });

  testWidgets('открытие другой карточки закрывает первую', (tester) async {
    await pumpList(tester);
    await swipe(tester, 'a', -300);

    await swipe(tester, 'b', -300);

    expect(find.byKey(SwipeRevealAction.actionKey), findsOneWidget);
    expect(tester.getTopLeft(card('a')).dx, 0);
    expect(tester.getTopLeft(card('b')).dx, -_revealExtent);
  });

  testWidgets('прокрутка списка закрывает открытую карточку', (tester) async {
    await pumpList(tester);
    await swipe(tester, 'a', -300);

    await tester.drag(find.byType(ListView), const Offset(0, -40));
    await tester.pumpAndSettle();

    expect(find.byKey(SwipeRevealAction.actionKey), findsNothing);
  });

  testWidgets('выключенная карточка не смахивается', (tester) async {
    await pumpList(tester, enabled: false);

    await swipe(tester, 'a', -300);

    expect(find.byKey(SwipeRevealAction.actionKey), findsNothing);
    expect(tester.getTopLeft(card('a')).dx, 0);
  });

  testWidgets('выключение закрывает открытую карточку', (tester) async {
    await pumpList(tester);
    await swipe(tester, 'a', -300);

    await pumpList(tester, enabled: false);
    await tester.pumpAndSettle();

    expect(find.byKey(SwipeRevealAction.actionKey), findsNothing);
    expect(tester.getTopLeft(card('a')).dx, 0);
  });

  testWidgets('кнопка растёт вместе со смещением, иконка не меняется', (
    tester,
  ) async {
    await pumpList(tester);
    final button = find.byKey(SwipeRevealAction.actionKey);
    final icon = find.byIcon(Icons.delete_outline_rounded);
    final iconRects = <Rect>{};

    final gesture = await tester.startGesture(tester.getCenter(card('a')));
    // Первые 20 пикселей уходят на распознавание смаха.
    await gesture.moveBy(const Offset(-20, 0));
    for (var offset = 4.0; offset <= _revealExtent; offset += 4) {
      await gesture.moveBy(const Offset(-4, 0));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(card('a')).dx, closeTo(-offset, 0.001));
      // Контейнер занимает открывшееся место без зазора у карточки.
      expect(
        tester.getSize(button).width,
        closeTo(math.max(0, offset - 8), 0.001),
      );
      expect(tester.getTopRight(button).dx, 800);
      if (icon.evaluate().isNotEmpty) {
        final rect = tester.getRect(icon);
        iconRects.add(
          Rect.fromLTWH(
            rect.left.roundToDouble(),
            rect.top.roundToDouble(),
            rect.width,
            rect.height,
          ),
        );
      }
    }
    await gesture.up();
    await tester.pumpAndSettle();
    iconRects.add(tester.getRect(icon));

    // Иконка одна и та же на всех смещениях: размер и место не менялись.
    expect(iconRects, hasLength(1));
    expect(iconRects.single.size, const Size.square(24));
    expect(iconRects.single.center.dx, 800 - 72 / 2);
    expect(find.byType(Opacity), findsNothing);
  });

  group('с нажимаемой карточкой', () {
    const restRadius = BorderRadius.all(Radius.circular(16));
    late BorderRadius radius;
    late int longPresses;

    Future<void> pumpCard(WidgetTester tester, {bool enabled = true}) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SwipeRevealScope(
              child: ListView(
                children: [
                  SwipeRevealAction(
                    enabled: enabled,
                    icon: Icons.delete_outline_rounded,
                    actionLabel: 'Убрать',
                    borderRadius: restRadius,
                    onActionPressed: () => removed.add('a'),
                    child: ShapePressable.builder(
                      onTap: () => tapped.add('a'),
                      onLongPress: () => longPresses++,
                      isEnabled: enabled,
                      borderRadius: restRadius,
                      builder: (context, borderRadius) {
                        radius = borderRadius;

                        return const SizedBox(
                          key: ValueKey('a'),
                          height: 80,
                          width: double.infinity,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    setUp(() => longPresses = 0);

    testWidgets('смах отменяет нажатие и возвращает форму карточки', (
      tester,
    ) async {
      await pumpCard(tester);

      final gesture = await tester.startGesture(tester.getCenter(card('a')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 50));
      // Карточка зажата: радиус уже ужимается.
      expect(radius, isNot(restRadius));

      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(-30, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byKey(SwipeRevealAction.actionKey), findsOneWidget);
      expect(tapped, isEmpty);
      expect(longPresses, 0);
      expect(radius, restRadius);
    });

    testWidgets('выключенная карточка не нажимается и не меняет форму', (
      tester,
    ) async {
      await pumpCard(tester, enabled: false);

      await tester.longPress(card('a'));
      await tester.pumpAndSettle();

      expect(tapped, isEmpty);
      expect(longPresses, 0);
      expect(radius, restRadius);
    });
  });
}
