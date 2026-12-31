import 'package:flutter/material.dart';

import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';

/// Переиспользуемая кнопка действия для диалогов.
///
/// По умолчанию закрывает диалог с [result]; свой обработчик — [onPressed].
/// Иерархию задаёт [variant]: «Отмена» — `ghost`, подтверждение —
/// `primary`, удаление и выход — `destructive`. В диалоге одно залитое
/// действие.
class AppDialogAction<T> extends StatelessWidget {
  final String label;
  final T? result;
  final Karto4kiButtonVariant variant;

  /// Вместо закрытия диалога с [result].
  final VoidCallback? onPressed;

  const AppDialogAction({
    required this.label,
    this.result,
    this.variant = Karto4kiButtonVariant.ghost,
    this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Karto4kiButton(
      label: label,
      variant: variant,
      onPressed: onPressed ?? () => Navigator.of(context).pop(result),
    );
  }
}
