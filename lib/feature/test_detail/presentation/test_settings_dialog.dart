import 'package:flutter/material.dart';

import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog.dart';
import 'package:quizzerg/uikit/spacing/height.dart';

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
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<TestSidesMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: TestSidesMode.direct,
                    label: Text(l10n.testSettingsSidesDirect),
                  ),
                  ButtonSegment(
                    value: TestSidesMode.swapped,
                    label: Text(l10n.testSettingsSidesSwapped),
                  ),
                  ButtonSegment(
                    value: TestSidesMode.chaos,
                    label: Text(l10n.testSettingsSidesChaos),
                  ),
                ],
                selected: {settings.sidesMode},
                onSelectionChanged: (selection) =>
                    _onSidesModeChanged(selection.first),
              ),
            ),
            const Height(8),
            Text(
              switch (settings.sidesMode) {
                TestSidesMode.direct => l10n.testSettingsSidesDirectSubtitle,
                TestSidesMode.swapped => l10n.testSettingsSwapSidesSubtitle,
                TestSidesMode.chaos => l10n.testSettingsSidesChaosSubtitle,
              },
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            AnimatedCrossFade(
              firstChild: widget.maxAnswerVariants > 1
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _AnswerIndexSelector(
                        answerIndex: settings.answerIndex,
                        maxVariants: widget.maxAnswerVariants,
                        onChanged: _onAnswerIndexChanged,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
              secondChild: const SizedBox(width: double.infinity),
              // Вариант для вопроса нужен везде, где есть перевёрнутые
              // карточки, — и в «Хаосе» тоже.
              crossFadeState: settings.sidesMode == TestSidesMode.direct
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              sizeCurve: Curves.fastEaseInToSlowEaseOut,
              duration: const Duration(milliseconds: 200),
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
        const SizedBox(width: 16),
        _StepperButton(
          icon: Icons.remove,
          filled: false,
          onPressed: answerIndex > 0 ? () => onChanged(answerIndex - 1) : null,
        ),
        SizedBox(
          width: 40,
          child: Text(
            '${answerIndex + 1}',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        _StepperButton(
          icon: Icons.add,
          filled: true,
          onPressed: answerIndex < maxVariants - 1
              ? () => onChanged(answerIndex + 1)
              : null,
        ),
      ],
    );
  }
}

/// Круглая кнопка шага для степпера выбора варианта ответа.
class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final VoidCallback? onPressed;

  const _StepperButton({
    required this.icon,
    required this.filled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;

    final background =
        filled ? colorScheme.primary : colorScheme.surfaceContainerHighest;
    final foreground =
        filled ? colorScheme.onPrimary : colorScheme.onSurfaceVariant;

    return Material(
      color: enabled ? background : background.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: enabled ? foreground : foreground.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
