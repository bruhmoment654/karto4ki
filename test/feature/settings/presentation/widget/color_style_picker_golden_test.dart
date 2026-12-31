import 'package:flutter/material.dart';
import 'package:quizzerg/feature/settings/presentation/widget/color_style_picker.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:zoloto/zoloto.dart';

import '../../../../util/golden_themes.dart';

/// Превью строится из палитры стиля с текущим акцентом: при смене оттенка
/// меняются полосы цветного стиля и точка акцента у всех.
Widget _pickers(BuildContext context) => ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final style in AppColorStyle.values) ...[
              ColorStylePicker(
                value: style,
                accent: AppTheme.defaultSeedColor,
                onChanged: (_) {},
              ),
              const Height(16),
            ],
            ColorStylePicker(
              value: AppColorStyle.colorful,
              accent: AppTheme.seedColorFromHue(150),
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );

Widget _themedPickers(ThemeData theme) => goldenThemed(
      theme,
      const Align(
        alignment: Alignment.topCenter,
        child: Builder(builder: _pickers),
      ),
    );

void main() {
  Zoloto.zolotoTest(
    'color_style_picker',
    widgetBuilder: (context, tester, testCase) => _pickers(context),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'color_style_picker_light',
    widgetBuilder: (context, tester, testCase) =>
        _themedPickers(GoldenThemes.light),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // В светлом монохроме тона выбранной и невыбранной плитки почти совпадают:
  // выбор обязан читаться по галочке.
  Zoloto.zolotoTest(
    'color_style_picker_light_monochrome',
    widgetBuilder: (context, tester, testCase) =>
        _themedPickers(GoldenThemes.lightMonochrome),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
