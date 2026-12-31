import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/fields/karto4ki_text_field.dart';
import 'package:quizzerg/uikit/spacing/height.dart';

import '../../util/palette_goldens.dart';

/// Состояния поля: пустое с подписью, заполненное (подпись всплыла и
/// остаётся внутри «пилюли»), с подсказкой и иконкой, многострочное,
/// с ошибкой и недоступное.
void main() {
  paletteGoldens(
    'karto4ki_text_field_states',
    (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Karto4kiTextField(labelText: 'Название'),
        const Height(16),
        Karto4kiTextField(
          labelText: 'Название',
          controller: TextEditingController(text: 'Японский N5'),
        ),
        const Height(16),
        const Karto4kiTextField(
          hintText: 'Поиск',
          prefixIcon: Icon(Icons.search_rounded),
        ),
        const Height(16),
        Karto4kiTextField(
          labelText: 'Описание',
          maxLines: 3,
          controller: TextEditingController(text: 'Кандзи и чтения'),
        ),
        const Height(16),
        Karto4kiTextField(
          labelText: 'Почта',
          errorText: 'Неверный формат',
          controller: TextEditingController(text: 'user@'),
        ),
        const Height(16),
        Karto4kiTextField(
          labelText: 'Недоступно',
          enabled: false,
          controller: TextEditingController(text: 'Значение'),
        ),
      ],
    ),
  );
}
