import 'package:flutter/material.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/buttons/app_button_group.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/dialogs/app_dialog.dart';
import 'package:quizzerg/uikit/motion/app_animated_size.dart';
import 'package:quizzerg/uikit/motion/app_animated_switcher.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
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
  /// Ключ блока выбора варианта — для тестов.
  static const answerVariantBlockKey = ValueKey('test_settings_answer_variant');

  final TestSidesMode sidesMode;
  final int answerIndex;

  /// Наибольшее число вариантов ответа среди карточек теста. При одном
  /// варианте выбирать нечего — блока выбора нет.
  final int maxAnswerVariants;

  /// Варианты ответа карточки теста — для примера под выбором. Пусто —
  /// примера нет.
  final List<String> exampleAnswers;

  const TestSettingsDialog({
    required this.sidesMode,
    required this.answerIndex,
    required this.maxAnswerVariants,
    this.exampleAnswers = const [],
    super.key,
  });

  @override
  State<TestSettingsDialog> createState() => _TestSettingsDialogState();
}

class _TestSettingsDialogState extends State<TestSettingsDialog> {
  /// Высота группы кнопок ступени XS; от масштаба шрифта не зависит.
  static const _groupHeight = 32.0;

  late final ValueNotifier<TestSettingsResult> _settings = ValueNotifier(
    TestSettingsResult(
      sidesMode: widget.sidesMode,
      answerIndex: widget.answerIndex.clamp(0, _lastAnswerIndex),
    ),
  );

  int get _lastAnswerIndex =>
      widget.maxAnswerVariants > 1 ? widget.maxAnswerVariants - 1 : 0;

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  void _onSidesModeChanged(TestSidesMode mode) {
    // Вариант не сбрасывается: блок выбора сворачивается с прежним выбором
    // и с ним же раскрывается обратно.
    _settings.value = TestSettingsResult(
      sidesMode: mode,
      answerIndex: _settings.value.answerIndex,
    );
  }

  void _onAnswerIndexChanged(int index) {
    _settings.value = TestSettingsResult(
      sidesMode: _settings.value.sidesMode,
      answerIndex: index,
    );
  }

  void _onApplyPressed() {
    final settings = _settings.value;

    Navigator.of(context).pop(
      TestSettingsResult(
        sidesMode: settings.sidesMode,
        // Прямой порядок вариант ответа не выбирает — отдаём первый.
        answerIndex: settings.sidesMode == TestSidesMode.direct
            ? 0
            : settings.answerIndex,
      ),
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
              _groupHeight,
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
            // Подпись режима бывает в одну и в две строки — высота доезжает,
            // а не прыгает.
            AppAnimatedSize(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: double.infinity,
                child: AppAnimatedSwitcher(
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
              ),
            ),
            // Вариант для вопроса нужен везде, где есть перевёрнутые
            // карточки, — и в «Хаосе» тоже.
            if (widget.maxAnswerVariants > 1)
              _Reveal(
                key: TestSettingsDialog.answerVariantBlockKey,
                isRevealed: settings.sidesMode != TestSidesMode.direct,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _AnswerVariantSelector(
                    answerIndex: settings.answerIndex,
                    maxVariants: widget.maxAnswerVariants,
                    exampleAnswers: widget.exampleAnswers,
                    groupHeight: _groupHeight,
                    onChanged: _onAnswerIndexChanged,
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
            onPressed: _onApplyPressed,
            child: Text(l10n.testSettingsApply),
          ),
        ],
      ),
    );
  }
}

/// Раскрытие блока по высоте — приём `ExpandableSection` без шапки:
/// содержимое остаётся смонтированным и не мигает при сворачивании.
///
/// Свёрнутый блок исключён из семантики и фокуса. reduced-motion
/// ([AppMotion.reduced]): раскрывается без анимации.
class _Reveal extends StatelessWidget {
  final bool isRevealed;
  final Widget child;

  const _Reveal({required this.isRevealed, required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.topLeft,
        heightFactor: isRevealed ? 1 : 0,
        duration: AppMotion.reduced(context)
            ? Duration.zero
            : AppMotion.medium,
        curve: AppMotion.emphasized,
        child: ExcludeFocus(
          excluding: !isRevealed,
          child: ExcludeSemantics(excluding: !isRevealed, child: child),
        ),
      ),
    );
  }
}

/// Выбор варианта ответа, который у перевёрнутой карточки станет вопросом.
class _AnswerVariantSelector extends StatelessWidget {
  final int answerIndex;
  final int maxVariants;
  final List<String> exampleAnswers;
  final double groupHeight;
  final ValueChanged<int> onChanged;

  const _AnswerVariantSelector({
    required this.answerIndex,
    required this.maxVariants,
    required this.exampleAnswers,
    required this.groupHeight,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.testSettingsAnswerVariant, style: textTheme.titleMedium),
        const Height(4),
        Text(
          l10n.testSettingsAnswerVariantSubtitle,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const Height(8),
        Height(
          groupHeight,
          child: AppButtonGroup(
            items: [
              for (var i = 0; i < maxVariants; i++)
                AppButtonGroupItem(
                  label: l10n.testSettingsAnswerVariantOption('${i + 1}'),
                ),
            ],
            selectedIndex: answerIndex,
            onSelectedChanged: onChanged,
          ),
        ),
        if (exampleAnswers.length > 1) ...[
          const Height(12),
          _AnswerVariantExample(
            answers: exampleAnswers,
            answerIndex: answerIndex,
          ),
        ],
      ],
    );
  }
}

/// Пример на карточке теста: все варианты и тот, что станет вопросом.
class _AnswerVariantExample extends StatelessWidget {
  final List<String> answers;
  final int answerIndex;

  const _AnswerVariantExample({
    required this.answers,
    required this.answerIndex,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    // У карточки вариантов может быть меньше выбранного номера — тогда
    // вопросом становится её последний вариант.
    final question = answers[answerIndex.clamp(0, answers.length - 1)];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppDimens.radius12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                answers.join(' | '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const Height(4),
              Text(
                l10n.testSettingsAnswerVariantExample(question),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
