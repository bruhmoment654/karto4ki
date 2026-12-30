import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/groups_list/presentation/widget/reorder_drag_handle.dart';
import 'package:quizzerg/feature/groups_list/presentation/widget/reorderable_cards_sliver.dart';
import 'package:quizzerg/l10n/app_localizations.dart';

/// Сколько раз создавалось состояние карточки с данным id.
final _initCounts = <String, int>{};

class _Card extends StatefulWidget {
  final String id;
  final int stableIndex;
  final Widget? dragHandle;

  const _Card({
    required this.id,
    required this.stableIndex,
    required this.dragHandle,
  });

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  @override
  void initState() {
    super.initState();
    _initCounts.update(widget.id, (count) => count + 1, ifAbsent: () => 1);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: Row(
        children: [
          Expanded(child: Text('${widget.id}:${widget.stableIndex}')),
          ?widget.dragHandle,
        ],
      ),
    );
  }
}

void main() {
  late List<String> ids;

  Future<void> pumpList(WidgetTester tester, {required bool isReordering}) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              ReorderableCardsSliver(
                ids: ids,
                isReordering: isReordering,
                spacing: 16,
                onReordered: (reordered) => ids = reordered,
                itemBuilder: (context, slot) => _Card(
                  id: ids[slot.index],
                  stableIndex: slot.stableIndex,
                  dragHandle: slot.dragHandle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Finder handle(int index) => find.byType(ReorderDragHandle).at(index);

  setUp(() {
    ids = ['a', 'b', 'c'];
    _initCounts.clear();
  });

  testWidgets('захват, перенос и отпускание не пересоздают карточку', (
    tester,
  ) async {
    await pumpList(tester, isReordering: false);
    await tester.pumpAndSettle();
    await pumpList(tester, isReordering: true);
    await tester.pumpAndSettle();
    final state = tester.state(find.byType(_Card).first);

    final gesture = await tester.startGesture(tester.getCenter(handle(0)));
    await tester.pump();
    // Карточка уже в оверлее — и это тот же элемент.
    expect(find.byType(_Card), findsNWidgets(3));
    expect(tester.state(find.widgetWithText(_Card, 'a:0')), same(state));

    for (var i = 0; i < 6; i++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();
    await pumpList(tester, isReordering: true);
    await tester.pumpAndSettle();

    expect(ids, ['b', 'a', 'c']);
    expect(tester.state(find.widgetWithText(_Card, 'a:0')), same(state));
    expect(_initCounts, {'a': 1, 'b': 1, 'c': 1});
  });

  testWidgets('в режиме позиция для цвета не меняется, после — по порядку', (
    tester,
  ) async {
    await pumpList(tester, isReordering: true);
    await tester.pumpAndSettle();

    ids = ['c', 'a', 'b'];
    await pumpList(tester, isReordering: true);
    await tester.pumpAndSettle();
    expect(find.text('c:2'), findsOneWidget);
    expect(find.text('a:0'), findsOneWidget);
    expect(find.text('b:1'), findsOneWidget);

    await pumpList(tester, isReordering: false);
    await tester.pumpAndSettle();
    expect(find.text('c:0'), findsOneWidget);
    expect(find.text('a:1'), findsOneWidget);
    expect(find.text('b:2'), findsOneWidget);
  });
}
