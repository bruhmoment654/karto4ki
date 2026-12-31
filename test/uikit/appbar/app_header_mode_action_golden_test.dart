import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/uikit/appbar/app_header_mode_action.dart';
import 'package:quizzerg/uikit/appbar/app_page_header.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:zoloto/zoloto.dart';

Widget _action({required bool isEditing, required IconData icon}) =>
    AppHeaderModeAction(
      isEditing: isEditing,
      doneTooltip: 'Сохранить порядок',
      onDonePressed: () {},
      idle: AppHeaderIconAction(
        icon: icon,
        tooltip: 'Действие',
        onPressed: () {},
      ),
    );

/// Шапка в обычном режиме и в режиме порядка.
///
/// Шапки с «назад» здесь нет: в ней анимированная картинка, с которой
/// снимок не дожидается покоя. Действие в обеих шапках — один и тот же
/// виджет.
Widget _headers({ThemeData? theme}) => Builder(
  builder: (context) {
    final content = Builder(
      builder: (context) => ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final isEditing in [false, true])
              AppPageHeader(
                title: 'Мои группы',
                subtitle: isEditing
                    ? 'Перетащите, чтобы изменить порядок'
                    : null,
                action: _action(
                  isEditing: isEditing,
                  icon: Icons.swap_vert_rounded,
                ),
              ),
          ],
        ),
      ),
    );

    return theme == null ? content : Theme(data: theme, child: content);
  },
);

void main() {
  Zoloto.zolotoTest(
    'app_header_mode_action_dark',
    widgetBuilder: (context, tester, testCase) => _headers(),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'app_header_mode_action_light',
    widgetBuilder: (context, tester, testCase) =>
        _headers(theme: AppTheme.light()),
    testHeight: const TestHeight$BasedOnContent(),
  );

  testWidgets('«Готово» — 52×40, обычное действие — 40×40', (tester) async {
    Future<Size> sizeOf({required bool isEditing}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: _action(isEditing: isEditing, icon: Icons.tune_rounded),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Контейнер кнопки; область нажатия вокруг него — 48.
      return tester.getSize(
        find.descendant(
          of: find.byType(AppHeaderModeAction),
          matching: find.byType(TapRegion),
        ),
      );
    }

    expect(await sizeOf(isEditing: false), const Size(40, 40));
    expect(await sizeOf(isEditing: true), const Size(52, 40));
  });

  testWidgets('подсказка режима раздвигает шапку плавно, а не рывком', (
    tester,
  ) async {
    Future<void> pumpHeader({required bool isEditing}) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          // Как на экране: шапка лежит в прокручиваемом списке и сама
          // выбирает высоту.
          body: SingleChildScrollView(
            child: AppPageHeader(
              title: 'Мои группы',
              subtitle: isEditing ? 'Перетащите, чтобы изменить порядок' : null,
              action: _action(
                isEditing: isEditing,
                icon: Icons.swap_vert_rounded,
              ),
            ),
          ),
        ),
      ),
    );
    double height() => tester.getSize(find.byType(AppPageHeader)).height;

    await pumpHeader(isEditing: false);
    await tester.pumpAndSettle();
    final collapsed = height();

    await pumpHeader(isEditing: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final opening = height();
    await tester.pumpAndSettle();
    final expanded = height();

    expect(expanded, greaterThan(collapsed));
    expect(opening, greaterThan(collapsed));
    expect(opening, lessThan(expanded));

    await pumpHeader(isEditing: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final closing = height();
    await tester.pumpAndSettle();

    expect(closing, lessThan(expanded));
    expect(closing, greaterThan(collapsed));
    expect(height(), collapsed);
  });
}
