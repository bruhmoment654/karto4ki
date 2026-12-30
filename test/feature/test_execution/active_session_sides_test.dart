import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/test_execution/data/converter/active_test_session_converter.dart';
import 'package:quizzerg/feature/test_execution/data/dto/active_test_session_dto.dart';
import 'package:quizzerg/feature/tinder_test/domain/entity/card_sides.dart';

final _created = DateTime.utc(2026, 9);

CardEntity _card(List<String> answers) => CardEntity(
  id: '1',
  testId: 'test',
  front: 'cat',
  answers: answers,
  createdAt: _created,
  updatedAt: _created,
);

/// Сессия, как её сохраняла версия до признака стороны: при инверсии
/// карточка лежит уже перевёрнутой, поля `swappedCardIds` нет.
Map<String, dynamic> _legacySession({required bool swapSides}) => {
  'testId': 'test',
  'testTitle': 'Тест',
  'currentIndex': 0,
  'startedAt': _created.toIso8601String(),
  'updatedAt': _created.toIso8601String(),
  'cards': [
    {
      'id': '1',
      'testId': 'test',
      'front': swapSides ? 'кошка' : 'cat',
      'answers': swapSides ? ['cat', 'кот', 'киса'] : ['кот', 'кошка', 'киса'],
      'createdAt': _created.toIso8601String(),
      'updatedAt': _created.toIso8601String(),
      'isMixedIn': false,
    },
  ],
  'results': <Map<String, dynamic>>[],
  'launchParams': {
    'swapSides': swapSides,
    'answerIndex': 1,
    'mixup': false,
    'mixupMin': 1,
    'mixupMax': 5,
    'algorithm': 'classic',
  },
};

void main() {
  test('переворот обратим при любом варианте для вопроса', () {
    for (final answers in [
      ['кот'],
      ['кот', 'кошка'],
      ['кот', 'кошка', 'киса'],
    ]) {
      // Индекс больше числа вариантов прижимается к последнему.
      for (var index = 0; index < 4; index++) {
        final card = _card(answers);
        final swapped = CardSides.swap(card, answerIndex: index);

        expect(swapped.answers.first, 'cat');
        expect(swapped.answers, hasLength(answers.length));
        expect(CardSides.restore(swapped, answerIndex: index), card);
      }
    }
  });

  test('старая инвертированная сессия возвращается к оригиналу', () {
    final active = ActiveTestSessionConverter.fromDto(
      ActiveTestSessionDto.fromJson(_legacySession(swapSides: true)),
    );
    final session = active.session;

    expect(session.cards.single.front, 'cat');
    expect(session.cards.single.answers, ['кот', 'кошка', 'киса']);
    expect(session.swappedCardIds, {'1'});
    // На экране — то же, что видел пользователь до обновления.
    expect(session.currentShownCard!.front, 'кошка');
    expect(session.currentShownCard!.answers, ['cat', 'кот', 'киса']);
    expect(active.params.chaosSides, isFalse);
  });

  test('старая прямая сессия читается без переворота', () {
    final session = ActiveTestSessionConverter.fromDto(
      ActiveTestSessionDto.fromJson(_legacySession(swapSides: false)),
    ).session;

    expect(session.swappedCardIds, isEmpty);
    expect(session.currentShownCard, session.cards.single);
  });

  test('стороны и режим «Хаос» переживают сохранение', () {
    final active = ActiveTestSessionConverter.fromDto(
      ActiveTestSessionDto.fromJson(_legacySession(swapSides: false)),
    );
    final chaos = active.copyWith(
      session: active.session.copyWith(swappedCardIds: {'1'}, answerIndex: 1),
      params: active.params.copyWith(chaosSides: true),
    );

    final restored = ActiveTestSessionConverter.fromDto(
      ActiveTestSessionDto.fromJson(
        ActiveTestSessionConverter.toDto(chaos).toJson(),
      ),
    );

    expect(restored.session.swappedCardIds, {'1'});
    expect(restored.session.cards, chaos.session.cards);
    expect(restored.params.chaosSides, isTrue);
  });
}
