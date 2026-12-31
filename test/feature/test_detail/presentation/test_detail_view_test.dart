import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quizzerg/app/di/app_scope.dart';
import 'package:quizzerg/core/feature/core/failure.dart';
import 'package:quizzerg/core/shader/shader_handler.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiments.dart';
import 'package:quizzerg/feature/group_detail/presentation/widget/swipe_reveal_action.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/test_detail/domain/bloc/csv_import_bloc.dart';
import 'package:quizzerg/feature/test_detail/domain/bloc/test_detail_bloc.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_detail_screen.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_detail_view.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_type.dart';
import 'package:quizzerg/l10n/app_localizations.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/persistence/settings/i_settings_storage.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

import '../../../util/fake_state_streamable.dart';

class _ViewModel implements ITestDetailViewModel {
  _ViewModel(TestDetailState state)
    : testDetailState = FakeStateStreamable(state);

  final deleted = <String>[];
  final tapped = <String>[];
  int retryCount = 0;
  int startCount = 0;
  int backCount = 0;
  int editCount = 0;

  @override
  final StateStreamable<TestDetailState> testDetailState;

  @override
  final StateStreamable<CsvImportState> csvImportState =
      const FakeStateStreamable(CsvImportState());

  @override
  final ValueListenable<Set<String>> deletedCardIds = ValueNotifier(const {});

  @override
  final ValueNotifier<TestDetailTitleFont> titleFont = ValueNotifier(
    TestDetailTitleFont.current,
  );

  @override
  void onBackPressed() => backCount++;

  @override
  void onRetryPressed() => retryCount++;

  @override
  void onCardTapped(CardEntity card) => tapped.add(card.id);

  @override
  void onCardDeletePressed(CardEntity card) => deleted.add(card.id);

  @override
  void onStartTestPressed() => startCount++;

  @override
  void onAddCardPressed() {}

  @override
  void onEditTestPressed() => editCount++;

  @override
  void onImportCsvPressed() {}

  @override
  void onTestSettingsPressed() {}

  @override
  void onCsvFilesPickPressed() {}

  @override
  void onCsvFileRemovePressed(int index) {}

  @override
  void onCsvDelimiterChanged(String delimiter) {}
}

class _SettingsStorage implements ISettingsStorage {
  static const _settings = SettingsDto(shaderAnimationEnabled: false);

  @override
  SettingsDto get() => _settings;

  @override
  ValueListenable<SettingsDto> get listenable => ValueNotifier(_settings);

  @override
  void save(SettingsDto dto) {}
}

class _AppScope implements IAppScope {
  final _settings = _SettingsStorage();

  @override
  ISettingsStorage get settingsStorage => _settings;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Failure extends Failure {
  const _Failure();
}

const _topInset = 47.0;

/// Высота развёрнутой шапки без системного отступа при обычном шрифте.
const _expandedHeight = 152.0;

final _test = TestEntity(
  id: 'test',
  title: 'English B2',
  type: TestType.tinder,
  createdAt: DateTime(2024),
  updatedAt: DateTime(2024),
);

List<CardEntity> _cards(int count) => [
  for (var i = 1; i <= count; i++)
    CardEntity(
      id: '$i',
      testId: 'test',
      front: 'Word $i',
      answers: ['Слово $i'],
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
    ),
];

void main() {
  Future<_ViewModel> pumpView(
    WidgetTester tester,
    TestDetailState state, {
    double textScale = 1,
    TestDetailTitleFont titleFont = TestDetailTitleFont.current,
  }) async {
    final viewModel = _ViewModel(state)..titleFont.value = titleFont;
    await tester.pumpWidget(
      Provider<IAppScope>.value(
        value: _AppScope(),
        child: ShaderScope(
          handler: ShaderHandler.forTesting(),
          child: MaterialApp(
            theme: AppTheme.dark(),
            locale: const Locale('ru'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: const EdgeInsets.only(top: _topInset),
                textScaler: TextScaler.linear(textScale),
                // Каскад появления и фигуры состояний не нужны проверкам.
                disableAnimations: true,
              ),
              child: child!,
            ),
            home: TestDetailView(viewModel: viewModel),
          ),
        ),
      ),
    );
    await tester.pump();

    return viewModel;
  }

  TestDetailState loaded(int cardCount) =>
      TestDetailState.loaded(test: _test, cards: _cards(cardCount));

  double headerHeight(WidgetTester tester) =>
      tester.getSize(find.byType(AppBar)).height;

  testWidgets('смах открывает кнопку удаления, удаляет только нажатие на неё', (
    tester,
  ) async {
    final viewModel = await pumpView(tester, loaded(3));

    await tester.drag(find.text('Word 2'), const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(viewModel.deleted, isEmpty);
    expect(find.text('Word 2'), findsOneWidget);

    await tester.tap(find.byKey(SwipeRevealAction.actionKey));
    await tester.pumpAndSettle();

    expect(viewModel.deleted, ['2']);
    expect(viewModel.tapped, isEmpty);
  });

  testWidgets('«Повторить» на экране ошибки перезапускает загрузку', (
    tester,
  ) async {
    final viewModel = await pumpView(
      tester,
      const TestDetailState.error(failure: _Failure()),
    );

    await tester.tap(find.text('Повторить'));
    await tester.tap(find.byTooltip('Назад'));

    expect(viewModel.retryCount, 1);
    expect(viewModel.backCount, 1);
  });

  testWidgets('системный отступ входит в высоту шапки один раз', (
    tester,
  ) async {
    await pumpView(tester, loaded(3));

    expect(headerHeight(tester), _topInset + _expandedHeight);
  });

  testWidgets('с крупным шрифтом шапка растёт и не переполняется', (
    tester,
  ) async {
    await pumpView(tester, loaded(3), textScale: 2);

    expect(headerHeight(tester), greaterThan(_topInset + _expandedHeight));
    expect(tester.takeException(), isNull);
  });

  testWidgets('в свёрнутой шапке остаются «назад», название и запуск', (
    tester,
  ) async {
    final viewModel = await pumpView(tester, loaded(20));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(headerHeight(tester), _topInset + kToolbarHeight);
    // Название одно: оно же переехало в строку кнопок.
    expect(find.text('English B2'), findsOneWidget);

    await tester.tap(find.byTooltip('Начать тест'));
    await tester.tap(find.byTooltip('Назад'));

    expect(viewModel.startCount, 1);
    expect(viewModel.backCount, 1);
  });

  group('эксперимент testDetailTitleFont', () {
    Finder title() => find.byKey(TestDetailView.titleKey);

    Rect backButtonRect(WidgetTester tester) => tester.getRect(
      find.ancestor(
        of: find.byTooltip('Назад'),
        matching: find.byType(IconButton),
      ),
    );

    for (final textScale in [1.0, 1.3, 2.0]) {
      testWidgets('высота шапки в A и B одинаковая, масштаб $textScale', (
        tester,
      ) async {
        final viewModel = await pumpView(
          tester,
          loaded(20),
          textScale: textScale,
        );
        final expandedA = headerHeight(tester);
        final subtitleA = tester.getRect(find.text('20 карточек'));

        viewModel.titleFont.value = TestDetailTitleFont.tall;
        await tester.pump();

        expect(headerHeight(tester), expandedA);
        // Подзаголовок остаётся на месте.
        expect(tester.getRect(find.text('20 карточек')), subtitleA);

        await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
        await tester.pumpAndSettle();
        final collapsedB = headerHeight(tester);

        viewModel.titleFont.value = TestDetailTitleFont.current;
        await tester.pump();

        expect(headerHeight(tester), collapsedB);
        expect(collapsedB, _topInset + kToolbarHeight);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'высокий заголовок не заезжает на область «назад», масштаб $textScale',
        (tester) async {
          await pumpView(
            tester,
            loaded(3),
            textScale: textScale,
            titleFont: TestDetailTitleFont.tall,
          );

          final back = backButtonRect(tester);
          final titleRect = tester.getRect(title());

          expect(back.size, const Size(48, 48));
          expect(titleRect.top, greaterThanOrEqualTo(back.bottom));
          // Заголовок занимает всё место вплоть до кнопки.
          expect(titleRect.top, closeTo(back.bottom, 1));
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('смена варианта перестраивает заголовок без перезапуска', (
      tester,
    ) async {
      final viewModel = await pumpView(tester, loaded(3));
      final currentStyle = tester.widget<Text>(title()).style;
      final currentHeight = tester.getSize(title()).height;

      viewModel.titleFont.value = TestDetailTitleFont.tall;
      await tester.pump();

      final tallStyle = tester.widget<Text>(title()).style;
      expect(tallStyle?.fontFamily, appDisplayFontFamily);
      expect(
        tallStyle?.fontVariations,
        contains(const FontVariation('wdth', 25)),
      );
      expect(tallStyle?.fontSize, greaterThan(currentStyle!.fontSize!));
      expect(tester.getSize(title()).height, greaterThan(currentHeight));

      viewModel.titleFont.value = TestDetailTitleFont.current;
      await tester.pump();

      expect(tester.widget<Text>(title()).style, currentStyle);
    });

    testWidgets('длинное название в B остаётся в одной строке', (tester) async {
      await pumpView(
        tester,
        TestDetailState.loaded(
          test: TestEntity(
            id: 'test',
            title: 'Неправильные глаголы английского языка, часть вторая',
            type: TestType.tinder,
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
          ),
          cards: _cards(3),
        ),
        titleFont: TestDetailTitleFont.tall,
      );

      expect(tester.widget<Text>(title()).maxLines, 1);
      expect(
        tester.getRect(title()).right,
        lessThanOrEqualTo(tester.getSize(find.byType(AppBar)).width),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('сворачивание шапки', () {
    const collapseRange = _expandedHeight - kToolbarHeight;
    const backButton = Rect.fromLTWH(4, _topInset + 4, 48, 48);

    Finder title() => find.byKey(TestDetailView.titleKey);

    Future<void> collapseTo(WidgetTester tester, double expansion) async {
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(collapseRange * (1 - expansion));
      await tester.pump();
    }

    for (final (titleFont, shownTitle, collapsedScale) in [
      (TestDetailTitleFont.current, 'English B2', 22 / 36),
      (TestDetailTitleFont.tall, 'ENGLISH B2', 32 / 52),
    ]) {
      testWidgets('${titleFont.name}: то же название едет в строку кнопок', (
        tester,
      ) async {
        await pumpView(tester, loaded(20), titleFont: titleFont);

        final expanded = tester.getRect(title());
        expect(expanded.left, 20);
        expect(find.text(shownTitle), findsOneWidget);
        expect(find.text('20 карточек'), findsOneWidget);

        await collapseTo(tester, 0.5);
        final half = tester.getRect(title());

        // На полпути: уже правее, но ещё не в строке кнопок и в полный
        // размер — уменьшается название во второй половине сворачивания.
        expect(half.left, inExclusiveRange(expanded.left, 56));
        expect(half.height, moreOrLessEquals(expanded.height, epsilon: 0.01));
        expect(
          half.center.dy,
          inExclusiveRange(_topInset + 28, expanded.center.dy),
        );
        expect(find.text(shownTitle), findsOneWidget);
        // Счётчик к этому времени погас и в строку кнопок не едет.
        expect(find.text('20 карточек'), findsNothing);

        await collapseTo(tester, 0);
        final collapsed = tester.getRect(title());

        expect(collapsed.left, closeTo(56, 0.01));
        expect(
          collapsed.center.dy,
          closeTo(_topInset + kToolbarHeight / 2, 0.01),
        );
        expect(
          collapsed.height / expanded.height,
          closeTo(collapsedScale, 0.01),
        );
        expect(collapsed.overlaps(backButton), isFalse);
        expect(find.text(shownTitle), findsOneWidget);
        expect(headerHeight(tester), _topInset + kToolbarHeight);
        expect(tester.takeException(), isNull);
      });

      for (final textScale in [1.0, 2.0]) {
        testWidgets(
          '${titleFont.name}: в полёте название едет по прямой и не '
          'выходит из шапки, масштаб $textScale',
          (tester) async {
            await pumpView(
              tester,
              loaded(20),
              titleFont: titleFont,
              textScale: textScale,
            );
            final range = headerHeight(tester) - _topInset - kToolbarHeight;
            final position = tester
                .state<ScrollableState>(find.byType(Scrollable).first)
                .position;

            // ignore: cascade_invocations
            position.jumpTo(0);
            await tester.pump();
            final start = tester.getRect(title()).bottomLeft;
            position.jumpTo(range);
            await tester.pump();
            final end = tester.getRect(title()).bottomLeft;

            var previousLeft = 0.0;
            for (var step = 0; step <= 48; step++) {
              position.jumpTo(range * step / 48);
              await tester.pump();
              final rect = tester.getRect(title());

              // Левый нижний угол — точка привязки масштаба — лежит на
              // отрезке между раскрытым и свёрнутым положением. Область
              // «назад» название по дороге задевает: так решил владелец.
              final onLine = Offset.lerp(start, end, step / 48)!;
              expect(
                (rect.bottomLeft - onLine).distance,
                lessThan(0.5),
                reason: 'шаг $step',
              );
              expect(
                rect.bottom,
                lessThanOrEqualTo(_topInset + headerHeight(tester) + 0.01),
                reason: 'шаг $step',
              );
              // Название едет только вправо, без возвратов.
              expect(rect.left, greaterThanOrEqualTo(previousLeft));
              previousLeft = rect.left;
            }
            expect(tester.takeException(), isNull);
          },
        );
      }

      testWidgets(
        '${titleFont.name}: название нажимается только в раскрытой шапке',
        (tester) async {
          final viewModel = await pumpView(
            tester,
            loaded(20),
            titleFont: titleFont,
          );

          await tester.tap(title());
          expect(viewModel.editCount, 1);
          expect(viewModel.startCount, 0);

          await collapseTo(tester, 0);
          await tester.tap(title(), warnIfMissed: false);

          expect(viewModel.editCount, 1);
          expect(viewModel.startCount, 0);
        },
      );

      testWidgets(
        '${titleFont.name}: длинное название помещается между «назад» и '
        'запуском',
        (tester) async {
          await pumpView(
            tester,
            TestDetailState.loaded(
              test: TestEntity(
                id: 'test',
                title:
                    'Неправильные глаголы английского языка, часть вторая '
                    'и ещё немного слов для длины',
                type: TestType.tinder,
                createdAt: DateTime(2024),
                updatedAt: DateTime(2024),
              ),
              cards: _cards(20),
            ),
            titleFont: titleFont,
          );
          final width = tester.getSize(find.byType(AppBar)).width;

          expect(tester.getRect(title()).right, lessThanOrEqualTo(width - 20));

          await collapseTo(tester, 0);

          expect(
            tester.getRect(title()).right,
            lessThanOrEqualTo(width - kToolbarHeight + 0.01),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
