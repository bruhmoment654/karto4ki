import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/empty_state/app_empty_state.dart';

import '../../util/palette_goldens.dart';

/// Фигура пустого состояния заметна на фоне экрана в каждой палитре;
/// главное действие — ступень M (56), подписи кнопок — `labelLarge`.
void main() {
  paletteGoldens(
    'app_empty_state',
    (context) => Padding(
      padding: const EdgeInsets.only(top: 40),
      child: AppEmptyState(
        title: 'Пока нет карточек',
        message: 'Добавьте первую карточку или импортируйте CSV.',
        primaryLabel: 'Добавить карточку',
        onPrimaryPressed: () {},
        secondaryLabel: 'Импорт из CSV',
        secondaryIcon: Icons.upload_file_rounded,
        onSecondaryPressed: () {},
      ),
    ),
  );
}
