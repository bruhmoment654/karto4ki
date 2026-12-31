import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/dialogs/app_action_sheet.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog_action.dart';
import 'package:quizzerg/uikit/spacing/height.dart';

import '../../util/palette_goldens.dart';

/// Иерархия действий диалога: «Отмена» текстовая, подтверждение залитое,
/// разрушающее — на `errorContainer`. Ниже — шторка действий на слое
/// `surfaceContainerHigh`, как её красит тема.
void main() {
  paletteGoldens('app_dialog_actions', (context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppDialog(
          title: Text('Сбросить прогресс?'),
          content: Text('Статистика по карточкам начнётся заново.'),
          actions: [
            AppDialogAction<bool>(label: 'Отмена', result: false),
            AppDialogAction<bool>(
              label: 'Сбросить',
              result: true,
              variant: Karto4kiButtonVariant.primary,
            ),
          ],
        ),
        const AppDialog(
          title: Text('Удалить группу?'),
          content: Text('Группа и её тесты будут удалены.'),
          actions: [
            AppDialogAction<bool>(label: 'Отмена', result: false),
            AppDialogAction<bool>(
              label: 'Удалить',
              result: true,
              variant: Karto4kiButtonVariant.destructive,
            ),
          ],
        ),
        const Height(16),
        Material(
          color: theme.bottomSheetTheme.modalBackgroundColor,
          shape: theme.bottomSheetTheme.shape,
          clipBehavior: Clip.antiAlias,
          child: const Padding(
            padding: EdgeInsets.only(top: 24),
            child: AppActionSheet<int>(
              title: 'Японский N5',
              subtitle: '120 карточек',
              buttons: [
                AppActionSheetButton(
                  icon: Icons.play_arrow_rounded,
                  label: 'Начать',
                  value: 0,
                ),
                AppActionSheetButton(
                  icon: Icons.shuffle_rounded,
                  label: 'Смешать',
                  value: 1,
                  isTonal: true,
                ),
              ],
              items: [
                AppActionSheetItem(
                  icon: Icons.edit_rounded,
                  label: 'Переименовать',
                  value: 2,
                ),
                AppActionSheetItem(
                  icon: Icons.delete_rounded,
                  label: 'Удалить',
                  value: 3,
                  isDestructive: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  });
}
