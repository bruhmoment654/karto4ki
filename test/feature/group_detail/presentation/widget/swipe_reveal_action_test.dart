import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/group_detail/presentation/widget/swipe_reveal_action.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';

/// Ширина кнопки вместе с зазором: дальше карточка не сдвигается.
const _revealExtent = 80.0;

/// Доля ширины кнопки, на которую иконка отстаёт, пока кнопка закрыта.
const _parallaxFactor = 0.3;

void main() {
  late List<String> removed;
  late List<String> tapped;

  Future<void> pumpList(
    WidgetTester tester, {
    bool enabled = true,
    bool disableAnimations = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: disableAnimations),
          child: child!,
        ),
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

  testWidgets('контейнер кнопки обрезает иконку, иконка едет с параллаксом', (
    tester,
  ) async {
    await pumpList(tester);
    final button = find.byKey(SwipeRevealAction.actionKey);
    final icon = find.byIcon(Icons.delete_outline_rounded);
    // Ширина кнопки без зазора — 72: 1 пиксель, 25 %, 50 % и 100 %.
    const widths = [1.0, 18.0, 36.0, 72.0];
    final iconRects = <Rect>[];

    final gesture = await tester.startGesture(tester.getCenter(card('a')));
    // Первые 20 пикселей уходят на распознавание смаха, ещё 8 — зазор
    // между карточкой и кнопкой.
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-8, 0));
    var opened = 0.0;
    for (final width in widths) {
      await gesture.moveBy(Offset(opened - width, 0));
      opened = width;
      await tester.pump();

      expect(tester.takeException(), isNull);
      // Видимая часть кнопки — ровно открывшееся место у правого края.
      expect(tester.getSize(button).width, closeTo(width, 0.001));
      expect(tester.getTopRight(button).dx, 800);
      // Иконка в дереве при любом смещении.
      expect(icon, findsOneWidget);
      iconRects.add(tester.getRect(icon));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    iconRects.add(tester.getRect(icon));

    // Иконка не сжимается и едет к центру кнопки медленнее края контейнера:
    // отстаёт от своего места на долю оставшегося пути.
    const restCenter = 800 - 72 / 2;
    final progresses = [for (final width in widths) (width + 8) / 80, 1.0];
    for (final (index, rect) in iconRects.indexed) {
      expect(rect.size, const Size.square(24));
      expect(
        rect.center.dx,
        closeTo(
          restCenter + (1 - progresses[index]) * 72 * _parallaxFactor,
          0.001,
        ),
      );
      expect(rect.center.dy, closeTo(iconRects.last.center.dy, 0.001));
    }
    expect(iconRects.last.center.dx, closeTo(restCenter, 0.001));
    // Обрезает её форма контейнера, а не прозрачность или масштаб.
    expect(
      find.descendant(of: button, matching: find.byType(ClipRRect)),
      findsWidgets,
    );
    expect(
      find.descendant(of: button, matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testWidgets('на половине пути иконка сдвинута на половину параллакса', (
    tester,
  ) async {
    await pumpList(tester);
    final icon = find.byIcon(Icons.delete_outline_rounded);

    final gesture = await tester.startGesture(tester.getCenter(card('a')));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-_revealExtent / 2, 0));
    await tester.pump();
    final halfway = tester.getCenter(icon).dx;
    await gesture.up();
    await tester.pumpAndSettle();
    final rest = tester.getCenter(icon).dx;

    expect(rest, closeTo(800 - 72 / 2, 0.001));
    expect(halfway - rest, closeTo(0.5 * 72 * _parallaxFactor, 0.001));
  });

  testWidgets('при отключённых анимациях иконка стоит на месте', (
    tester,
  ) async {
    await pumpList(tester, disableAnimations: true);
    final icon = find.byIcon(Icons.delete_outline_rounded);

    final gesture = await tester.startGesture(tester.getCenter(card('a')));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-_revealExtent / 2, 0));
    await tester.pump();

    expect(tester.getCenter(icon).dx, closeTo(800 - 72 / 2, 0.001));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('кнопка нажимается только полностью открытой', (tester) async {
    await pumpList(tester);

    final gesture = await tester.startGesture(tester.getCenter(card('a')));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    await tester.tapAt(const Offset(790, 40));
    await tester.pump();
    expect(removed, isEmpty);

    await gesture.up();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SwipeRevealAction.actionKey));
    await tester.pumpAndSettle();
    expect(removed, ['a']);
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
