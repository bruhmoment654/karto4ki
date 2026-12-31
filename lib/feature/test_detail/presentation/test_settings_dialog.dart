import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart'
    show M3EIconButton, M3EIconButtonSize, M3EIconButtonVariant;

import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/buttons/app_button_group.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog.dart';
import 'package:quizzerg/uikit/m3e/m3e_scope.dart';
import 'package:quizzerg/uikit/motion/app_animated_size.dart';
import 'package:quizzerg/uikit/motion/app_animated_switcher.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// С какой стороны показывать вопросы теста.
enum TestSidesMode {
  /// Как в карточке: вопрос → ответ.
  direct,

  /// Все вопросы перевёрнуты: ответ → вопрос.
  swapped,

  /// Сторона выбирается случайно на каждый вопрос.
  chaos,
}

class TestSettingsResult {
  final TestSidesMode sidesMode;
  final int answerIndex;

  const TestSettingsResult({
    required this.sidesMode,
    required this.answerIndex,
  });
}

class TestSettingsDialog extends StatefulWidget {
  final TestSidesMode sidesMode;
  final int answerIndex;
  final int maxAnswerVariants;

  const TestSettingsDialog({
    required this.sidesMode,
    required this.answerIndex,
    required this.maxAnswerVariants,
    super.key,
  });

  @override
  State<TestSettingsDialog> createState() => _TestSettingsDialogState();
}

class _TestSettingsDialogState extends State<TestSettingsDialog> {
  /// Высота группы кнопок ступени XS; от масштаба шрифта не зависит.
  static const _sidesGroupHeight = 32.0;

  late final ValueNotifier<TestSettingsResult> _settings = ValueNotifier(
    TestSettingsResult(
      sidesMode: widget.sidesMode,
      answerIndex: widget.answerIndex,
    ),
  );

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  void _onSidesModeChanged(TestSidesMode mode) {
    _settings.value = TestSettingsResult(
      sidesMode: mode,
      // Прямой порядок вариант ответа не выбирает — сбрасываем на первый.
      answerIndex: mode == TestSidesMode.direct
          ? 0
          : _settings.value.answerIndex,
    );
  }

  void _onAnswerIndexChanged(int index) {
    _settings.value = TestSettingsResult(
      sidesMode: _settings.value.sidesMode,
      answerIndex: index,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return ValueListenableBuilder<TestSettingsResult>(
      valueListenable: _settings,
      builder: (context, settings, child) => AppDialog(
        title: Text(
          l10n.testSettingsTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.testSettingsSides, style: textTheme.titleMedium),
            const Height(8),
            // Высота задана явно: диалог меряет содержимое intrinsic-размерами,
            // а группа кнопок построена на LayoutBuilder и их не отдаёт.
            Height(
              _sidesGroupHeight,
              child: AppButtonGroup(
                items: [
                  AppButtonGroupItem(label: l10n.testSettingsSidesDirect),
                  AppButtonGroupItem(label: l10n.testSettingsSidesSwapped),
                  AppButtonGroupItem(label: l10n.testSettingsSidesChaos),
                ],
                selectedIndex: settings.sidesMode.index,
                onSelectedChanged: (index) =>
                    _onSidesModeChanged(TestSidesMode.values[index]),
              ),
            ),
            const Height(8),
            // Подпись режима и выбор варианта меняют высоту диалога — она
            // доезжает, а не прыгает.
            AppAnimatedSize(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppAnimatedSwitcher(
                      alignment: Alignment.topLeft,
                      transition: AppSwitcherTransition.slideUp,
                      child: Text(
                        switch (settings.sidesMode) {
                          TestSidesMode.direct =>
                            l10n.testSettingsSidesDirectSubtitle,
                          TestSidesMode.swapped =>
                            l10n.testSettingsSwapSidesSubtitle,
                          TestSidesMode.chaos =>
                            l10n.testSettingsSidesChaosSubtitle,
                        },
                        key: ValueKey(settings.sidesMode),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    // Вариант для вопроса нужен везде, где есть перевёрнутые
                    // карточки, — и в «Хаосе» тоже.
                    if (widget.maxAnswerVariants > 1 &&
                        settings.sidesMode != TestSidesMode.direct) ...[
                      const Height(12),
                      _AnswerIndexSelector(
                        answerIndex: settings.answerIndex,
                        maxVariants: widget.maxAnswerVariants,
                        onChanged: _onAnswerIndexChanged,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(settings),
            child: Text(l10n.testSettingsApply),
          ),
        ],
      ),
    );
  }
}

class _AnswerIndexSelector extends StatelessWidget {
  final int answerIndex;
  final int maxVariants;
  final ValueChanged<int> onChanged;

  const _AnswerIndexSelector({
    required this.answerIndex,
    required this.maxVariants,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.testSettingsAnswerVariant,
            style: textTheme.titleMedium,
          ),
        ),
        const Width(16),
        _StepperButton(
          icon: Icons.remove_rounded,
          variant: M3EIconButtonVariant.tonal,
          tooltip: context.l10n.testSettingsAnswerVariantPrevious,
          onPressed: answerIndex > 0 ? () => onChanged(answerIndex - 1) : null,
        ),
        // Ширина фиксирована: число меняется, кнопки не должны ездить.
        Width(
          32,
          child: Text(
            '${answerIndex + 1}',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        _StepperButton(
          icon: Icons.add_rounded,
          variant: M3EIconButtonVariant.filled,
          tooltip: context.l10n.testSettingsAnswerVariantNext,
          onPressed: answerIndex < maxVariants - 1
              ? () => onChanged(answerIndex + 1)
              : null,
        ),
      ],
    );
  }
}

/// Кнопка шага: иконка-кнопка M3E ступени XS (контейнер 32, иконка 20).
class _StepperButton extends StatelessWidget {
  /// Область нажатия ступени XS.
  static const _hitSize = 48.0;

  final IconData icon;
  final M3EIconButtonVariant variant;
  final String tooltip;
  final VoidCallback? onPressed;

  const _StepperButton({
    required this.icon,
    required this.variant,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Размер задан явно: диалог меряет содержимое intrinsic-размерами, а
    // кнопка пакета построена на LayoutBuilder и их не отдаёт.
    return SizedBox.square(
      dimension: _hitSize,
      child: M3EScope(
        child: M3EIconButton(
          icon: Icon(icon),
          variant: variant,
          size: M3EIconButtonSize.xs,
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
