import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/dropdown/app_dropdown.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/switch/app_switch.dart';

import '../../util/palette_goldens.dart';

/// Компоненты, которым контур заменён тоном в теме: свитч, сегменты,
/// OutlinedButton, чип — и варианты [Karto4kiButton]. Ничего не должно
/// сливаться с фоном ни в одной палитре.
void main() {
  paletteGoldens(
    'tonal_components',
    (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppSwitch(value: false, onChanged: (_) {}),
            const SizedBox(width: 16),
            AppSwitch(value: true, onChanged: (_) {}),
            const SizedBox(width: 16),
            const AppSwitch(value: false, onChanged: null),
            const SizedBox(width: 16),
            const AppSwitch(value: true, onChanged: null),
          ],
        ),
        const Height(16),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('Прямой')),
              ButtonSegment(value: 1, label: Text('Обратный')),
              ButtonSegment(value: 2, label: Text('Хаос')),
            ],
            selected: const {1},
            onSelectionChanged: (_) {},
          ),
        ),
        const Height(16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.attach_file_rounded),
              label: const Text('Добавить файлы'),
            ),
            ActionChip(label: const Text('Сбросить'), onPressed: () {}),
          ],
        ),
        const Height(16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final variant in [
              Karto4kiButtonVariant.primary,
              Karto4kiButtonVariant.secondary,
              Karto4kiButtonVariant.accent,
              Karto4kiButtonVariant.ghost,
              Karto4kiButtonVariant.destructive,
              Karto4kiButtonVariant.success,
            ])
              Karto4kiButton(
                label: variant.name,
                variant: variant,
                onPressed: () {},
              ),
          ],
        ),
        const Height(16),
        const ContentCard(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: AppDropdown(
            title: 'Коэффициенты серии',
            leading: Icon(Icons.local_fire_department_rounded),
            child: Text('Содержимое'),
          ),
        ),
      ],
    ),
  );
}
