import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/progress/accuracy_color.dart';
import 'package:quizzerg/uikit/progress/fill_number.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:zoloto/zoloto.dart';

/// Числа 0, 5, 50, 89 и 100 % друг под другом: слот однозначного числа,
/// заливка «%» и волна на границе.
///
/// Фаза волны задана, поэтому она стоит и `pumpAndSettle` завершается.
Widget _numbers({ThemeData? theme}) => Builder(
  builder: (context) {
    final content = Builder(
      builder: (context) {
        final cs = Theme.of(context).colorScheme;

        return ColoredBox(
          color: cs.surfaceContainer,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final percent in const [0, 5, 50, 89, 100]) ...[
                  if (percent > 0) const Height(16),
                  FillNumber(
                    value: percent,
                    fraction: percent / 100,
                    color: accuracyColorOf(AppColors.of(context), percent),
                    trackColor: cs.outlineVariant,
                    fontSize: 132,
                    suffix: '%',
                    wavePhase: 0.2,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );

    return theme == null ? content : Theme(data: theme, child: content);
  },
);

void main() {
  // Тёмная цветная — тема конфигурации тестов.
  Zoloto.zolotoTest(
    'fill_number_dark',
    widgetBuilder: (context, tester, testCase) => _numbers(),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'fill_number_light',
    widgetBuilder: (context, tester, testCase) =>
        _numbers(theme: AppTheme.light()),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
