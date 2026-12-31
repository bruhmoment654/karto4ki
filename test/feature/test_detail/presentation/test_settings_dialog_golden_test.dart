import 'package:flutter/material.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_settings_dialog.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:zoloto/zoloto.dart';

const _twoAnswers = ['кот', 'кошка'];
const _threeAnswers = ['быстрый', 'скорый', 'проворный'];

Widget _buildDialog(Widget dialog, {ThemeData? theme}) {
  final content = Builder(
    builder: (context) => ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.54),
        child: dialog,
      ),
    ),
  );

  return theme == null ? content : Theme(data: theme, child: content);
}

void main() {
  final cases = <String, TestSettingsDialog>{
    // Блок выбора варианта свёрнут.
    'test_settings_dialog_direct': const TestSettingsDialog(
      sidesMode: TestSidesMode.direct,
      answerIndex: 0,
      maxAnswerVariants: 3,
      exampleAnswers: _threeAnswers,
    ),
    'test_settings_dialog_swapped_two_variants': const TestSettingsDialog(
      sidesMode: TestSidesMode.swapped,
      answerIndex: 1,
      maxAnswerVariants: 2,
      exampleAnswers: _twoAnswers,
    ),
    'test_settings_dialog_swapped': const TestSettingsDialog(
      sidesMode: TestSidesMode.swapped,
      answerIndex: 1,
      maxAnswerVariants: 3,
      exampleAnswers: _threeAnswers,
    ),
    'test_settings_dialog_chaos': const TestSettingsDialog(
      sidesMode: TestSidesMode.chaos,
      answerIndex: 2,
      maxAnswerVariants: 3,
      exampleAnswers: _threeAnswers,
    ),
    // У всех карточек один вариант — блока нет.
    'test_settings_dialog_swapped_single_variant': const TestSettingsDialog(
      sidesMode: TestSidesMode.swapped,
      answerIndex: 0,
      maxAnswerVariants: 1,
    ),
  };

  for (final MapEntry(key: name, value: dialog) in cases.entries) {
    Zoloto.zolotoTest(
      name,
      widgetBuilder: (context, tester, testCase) => _buildDialog(dialog),
    );

    Zoloto.zolotoTest(
      '${name}_light',
      widgetBuilder: (context, tester, testCase) =>
          _buildDialog(dialog, theme: AppTheme.light()),
    );
  }
}
