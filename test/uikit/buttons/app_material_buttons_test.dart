import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/uikit/buttons/app_fab.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

const _pressedPill = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(8)),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool isReduced = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.dark(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: isReduced),
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

/// Форма, которой сейчас нарисована кнопка: её получает `Material` кнопки.
ShapeBorder? _shapeOf(WidgetTester tester, Type button) => tester
    .widget<Material>(
      find.descendant(of: find.byType(button), matching: find.byType(Material)),
    )
    .shape;

void main() {
  for (final variant in Karto4kiButtonVariant.values) {
    testWidgets('Karto4kiButton.${variant.name}: при зажатии «пилюля» '
        'сжимается до r8, после отпускания возвращается', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        Karto4kiButton(
          label: 'Настройки',
          variant: variant,
          onPressed: () => taps++,
        ),
      );
      final button = variant == Karto4kiButtonVariant.ghost
          ? TextButton
          : FilledButton;
      expect(_shapeOf(tester, button), const StadiumBorder());

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Настройки')),
      );
      // Нажатие засчитывается после паузы распознавания тапа.
      await tester.pump(kPressTimeout);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      // Середина морфинга: уже не «пилюля», ещё не конечная форма.
      expect(_shapeOf(tester, button), isNot(const StadiumBorder()));
      // Ripple по форме кнопки рисует её InkWell.
      expect(
        find.descendant(
          of: find.byType(button),
          matching: find.byType(InkWell),
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(_shapeOf(tester, button), _pressedPill);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(_shapeOf(tester, button), const StadiumBorder());
      expect(taps, 1);
    });
  }

  testWidgets('масштаб кнопки при зажатии не меняется', (tester) async {
    await _pump(
      tester,
      AppFilledButton(onPressed: () {}, child: const Text('Экспорт')),
    );
    final rest = tester.getSize(find.byType(FilledButton));

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Экспорт')),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(FilledButton)), rest);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('недоступная кнопка не морфится и не вызывает onPressed', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppFilledButton(onPressed: null, child: Text('Экспорт')),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Экспорт')),
    );
    await tester.pumpAndSettle();

    expect(_shapeOf(tester, FilledButton), const StadiumBorder());
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('кнопка в загрузке не морфится', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      Karto4kiButton(label: 'Вход', isLoading: true, onPressed: () => taps++),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Вход')),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(_shapeOf(tester, FilledButton), const StadiumBorder());
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 0);
  });

  testWidgets('reduced motion: форма меняется сразу, без пружины', (
    tester,
  ) async {
    await _pump(
      tester,
      AppTextButton(onPressed: () {}, child: const Text('Подробнее')),
      isReduced: true,
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Подробнее')),
    );
    await tester.pump(kPressTimeout);
    // Кадр без времени: пружина за него форму бы не довела.
    await tester.pump();

    expect(_shapeOf(tester, TextButton), _pressedPill);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_shapeOf(tester, TextButton), const StadiumBorder());
  });

  testWidgets('высота кнопки темы — 40, область нажатия не меньше 48', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      AppFilledButton(onPressed: () => taps++, child: const Text('Экспорт')),
    );

    final rect = tester.getRect(find.byType(FilledButton));
    expect(rect.height, greaterThanOrEqualTo(48));
    // Нажатие у самого края области 48, вне видимой «пилюли» 40.
    await tester.tapAt(Offset(rect.center.dx, rect.top + 2));
    expect(taps, 1);
  });

  testWidgets('кнопка внутри нажимаемой карточки не запускает нажатие '
      'карточки', (tester) async {
    var cardTaps = 0;
    var buttonTaps = 0;
    await _pump(
      tester,
      ShapePressable(
        onTap: () => cardTaps++,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppFilledButton(
            onPressed: () => buttonTaps++,
            child: const Text('Добавить'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();

    expect(buttonTaps, 1);
    expect(cardTaps, 0);
  });

  testWidgets('иконка-кнопка с контейнером: круг сжимается до r8', (
    tester,
  ) async {
    await _pump(
      tester,
      AppContainerIconButton(
        onPressed: () {},
        icon: const Icon(Icons.sync_rounded),
        style: IconButton.styleFrom(backgroundColor: Colors.grey),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.sync_rounded)),
    );
    await tester.pumpAndSettle();

    expect(_shapeOf(tester, IconButton), _pressedPill);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('FAB: скруглённый квадрат r28 сжимается до r14', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      AppFloatingActionButton(label: 'Создать', onPressed: () => taps++),
      isReduced: true,
    );
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(FloatingActionButton)),
    );
    await tester.pump();
    await tester.pump();

    expect(
      tester
          .widget<FloatingActionButton>(find.byType(FloatingActionButton))
          .shape,
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
