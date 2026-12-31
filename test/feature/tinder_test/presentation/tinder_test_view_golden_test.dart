import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/settings/domain/bloc/settings_bloc.dart';
import 'package:quizzerg/feature/tinder_test/domain/bloc/tinder_test_bloc.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/card_result.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/test_session.dart';
import 'package:quizzerg/feature/tinder_test/presentation/tinder_test_screen.dart';
import 'package:quizzerg/feature/tinder_test/presentation/tinder_test_view.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';

// --- Mocks ---

class _MockViewModel implements ITinderTestViewModel {
  _MockViewModel(TinderTestState state)
    : tinderState = FakeStateStreamable(state);

  @override
  final StateStreamable<TinderTestState> tinderState;

  @override
  final StateStreamable<SettingsState> settingsState =
      const FakeStateStreamable(SettingsState(settings: SettingsDto()));

  @override
  void onSwipeLeft(CardEntity card) {}

  @override
  void onSwipeRight(CardEntity card) {}

  @override
  void onRestartPressed() {}

  @override
  void onBackPressed() {}

  @override
  void onDiscardPressed() {}
}

// --- Test Data ---

final _created = DateTime(2026, 9);

const _cardsTotal = 30;

CardEntity _card(int index) => CardEntity(
  id: 'card-$index',
  testId: 'test',
  front: 'to cross',
  answers: const ['переходить'],
  createdAt: _created,
  updatedAt: _created,
);

/// Прохождение на карточке [answered] + 1: первые ответы верные, последний
/// из [incorrect] — ошибки.
TinderTestState _inProgress({required int answered, int incorrect = 0}) {
  final cards = [for (var i = 0; i < _cardsTotal; i++) _card(i)];

  return TinderTestState.inProgress(
    session: TestSession(
      testId: 'test',
      cards: cards,
      currentIndex: answered,
      results: [
        for (var i = 0; i < answered; i++)
          CardResult(
            cardId: cards[i].id,
            isCorrect: i < answered - incorrect,
            answeredAt: _created,
          ),
      ],
      startedAt: _created,
    ),
    currentCard: cards[answered],
  );
}

// --- Golden Tests ---

final _light = AppTheme.light();
final _monochrome = AppTheme.dark(palette: const MonochromePalette());

/// Reduced motion: фигура пустого состояния стоит, кадр снимается через
/// `pumpAndSettle`. [theme] — палитра вместо тёмной из конфигурации.
Widget _view(TinderTestState state, {ThemeData? theme}) => Builder(
  builder: (context) {
    final view = MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: TinderTestView(viewModel: _MockViewModel(state)),
    );

    return theme == null ? view : Theme(data: theme, child: view);
  },
);

void main() {
  // 1. Прохождение: пятая карточка, счётчики сторон, отмена доступна.
  Zoloto.zolotoTest(
    'tinder_test_in_progress',
    widgetBuilder: (context, tester, testCase) =>
        _view(_inProgress(answered: 4, incorrect: 1)),
  );

  // 2. Первая карточка в светлой теме: отменять нечего, кнопка выключена.
  Zoloto.zolotoTest(
    'tinder_test_in_progress_light',
    widgetBuilder: (context, tester, testCase) =>
        _view(_inProgress(answered: 0), theme: _light),
  );

  // 3. Монохром: стороны различимы, кольцо и кнопка не сливаются с фоном.
  Zoloto.zolotoTest(
    'tinder_test_in_progress_monochrome',
    widgetBuilder: (context, tester, testCase) =>
        _view(_inProgress(answered: 4, incorrect: 1), theme: _monochrome),
  );

  // 4. Загрузка: индикатор крутится бесконечно, а `zolotoTest` снимает
  // кадр через `pumpAndSettle` — тикеры выключены, фигура стоит.
  for (final (name, theme) in [
    ('tinder_test_loading', null),
    ('tinder_test_loading_light', _light),
  ]) {
    Zoloto.zolotoTest(
      name,
      widgetBuilder: (context, tester, testCase) => TickerMode(
        enabled: false,
        child: _view(const TinderTestState.loading(), theme: theme),
      ),
    );
  }

  // 5. В тесте нет карточек.
  Zoloto.zolotoTest(
    'tinder_test_empty',
    widgetBuilder: (context, tester, testCase) =>
        _view(const TinderTestState.empty()),
  );

  Zoloto.zolotoTest(
    'tinder_test_empty_light',
    widgetBuilder: (context, tester, testCase) =>
        _view(const TinderTestState.empty(), theme: _light),
  );

  // 6. Тест не загрузился: текст — из локализации, не из состояния.
  Zoloto.zolotoTest(
    'tinder_test_error',
    widgetBuilder: (context, tester, testCase) =>
        _view(const TinderTestState.error(message: 'raw')),
  );

  Zoloto.zolotoTest(
    'tinder_test_error_light',
    widgetBuilder: (context, tester, testCase) =>
        _view(const TinderTestState.error(message: 'raw'), theme: _light),
  );
}
