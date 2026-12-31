import 'package:flutter/material.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/buttons/app_button_group.dart';
import 'package:quizzerg/uikit/buttons/app_icon_button.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog.dart';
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
        title: Text(l10n.testSettingsTitle),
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
          AppTextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          AppFilledButton(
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
        AppIconButton(
          size: M3EIconButtonSize.xs,
          icon: Icons.remove_rounded,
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
        AppIconButton(
          size: M3EIconButtonSize.xs,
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
