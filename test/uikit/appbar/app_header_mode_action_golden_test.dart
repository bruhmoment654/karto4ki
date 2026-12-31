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
                    : 'Группы тестов для обучения по карточкам',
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
}
