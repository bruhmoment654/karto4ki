import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/uikit/snackbars/snack_controller.dart';

void main() {
  Future<BuildContext> pumpHost(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: disableAnimations),
          child: child!,
        ),
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    return tester.element(find.byType(SizedBox).last);
  }

  double top(WidgetTester tester) => tester.getTopLeft(find.text('Готово')).dy;

  testWidgets('снек выезжает снизу и так же уезжает', (tester) async {
    final context = await pumpHost(tester);
    final screenBottom = tester.getSize(find.byType(Scaffold)).height;

    SnackController.show(context, 'Готово');
    await tester.pump();
    final start = top(tester);
    // Штатный снек к этому моменту уже стоит на месте: его переход — 250 мс.
    await tester.pump(const Duration(milliseconds: 300));
    final middle = top(tester);
    await tester.pumpAndSettle();
    final rest = top(tester);

    expect(start, greaterThanOrEqualTo(screenBottom));
    expect(middle, lessThan(start));
    expect(middle, greaterThan(rest));

    SnackController.hide(context);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(top(tester), greaterThan(rest));

    await tester.pumpAndSettle();
    expect(find.text('Готово'), findsNothing);
  });

  testWidgets('снек с отменой тоже выезжает снизу', (tester) async {
    final context = await pumpHost(tester);

    SnackController.showUndo(context, 'Готово', undoLabel: 'Отменить');
    await tester.pump();
    final start = top(tester);
    await tester.pumpAndSettle();

    expect(top(tester), lessThan(start));
    expect(find.text('Отменить'), findsOneWidget);
  });

  testWidgets('при отключённых анимациях снек стоит на месте', (tester) async {
    final context = await pumpHost(tester, disableAnimations: true);

    SnackController.show(context, 'Готово');
    await tester.pump();
    final start = top(tester);
    await tester.pumpAndSettle();

    expect(top(tester), start);
  });
}
