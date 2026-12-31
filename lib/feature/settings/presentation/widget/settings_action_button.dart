import 'package:flutter/material.dart';

import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/progress/app_wavy_circular_progress.dart';

/// Тональная кнопка действия в карточке настроек: пока действие идёт,
/// вместо иконки — лоадер, кнопка неактивна.
///
/// Не `Karto4kiButton`: он не принимает свой лоадер.
class SettingsActionButton extends StatelessWidget {
  static const _loaderSize = 20.0;

  final String label;
  final IconData icon;
  final bool isLoading;

  /// `null` — действие недоступно.
  final VoidCallback? onPressed;
  final bool isExpanded;

  const SettingsActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.isExpanded = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final button = AppFilledButton.tonalIcon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading
          ? AppWavyCircularProgress(
              size: _loaderSize,
              color: Theme.of(context).colorScheme.primary,
              trackColor: Colors.transparent,
            )
          : Icon(icon),
      label: Text(label),
    );

    if (!isExpanded) return button;

    return SizedBox(width: double.infinity, child: button);
  }
}
