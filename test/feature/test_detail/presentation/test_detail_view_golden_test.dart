import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quizzerg/app/di/app_scope.dart';
import 'package:quizzerg/core/feature/core/failure.dart';
import 'package:quizzerg/core/shader/shader_handler.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiments.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/test_detail/domain/bloc/csv_import_bloc.dart';
import 'package:quizzerg/feature/test_detail/domain/bloc/test_detail_bloc.dart';
import 'package:quizzerg/feature/test_detail/presentation/csv_import_dialog.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_detail_screen.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_detail_view.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_settings_dialog.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_type.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/persistence/settings/i_settings_storage.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';

// --- Mocks ---

class _MockViewModel implements ITestDetailViewModel {
  _MockViewModel(
    TestDetailState state, {
    CsvImportState csvImport = const CsvImportState(),
    TestDetailTitleFont titleFont = TestDetailTitleFont.current,
  })  : testDetailState = FakeStateStreamable(state),
        csvImportState = FakeStateStreamable(csvImport),
        titleFont = ValueNotifier(titleFont);

  @override
  final ValueListenable<TestDetailTitleFont> titleFont;

  @override
  final StateStreamable<TestDetailState> testDetailState;

  @override
  final StateStreamable<CsvImportState> csvImportState;

  @override
  void onCsvFilesPickPressed() {}

  @override
  void onCsvFileRemovePressed(int index) {}

  @override
  void onCsvDelimiterChanged(String delimiter) {}

  @override
  void onBackPressed() {}

  @override
  void onRetryPressed() {}

  @override
  void onAddCardPressed() {}

  @override
  void onCardTapped(CardEntity card) {}

  @override
  void onCardDeletePressed(CardEntity card) {}

  @override
  ValueListenable<Set<String>> get deletedCardIds => ValueNotifier(const {});

  @override
  void onEditTestPressed() {}

  @override
  void onStartTestPressed() {}

  @override
  void onImportCsvPressed() {}

  @override
  void onTestSettingsPressed() {}
}

class _MockSettingsStorage implements ISettingsStorage {
  static const _settings = SettingsDto(shaderAnimationEnabled: false);

  @override
  SettingsDto get() => _settings;

  @override
  ValueListenable<SettingsDto> get listenable => ValueNotifier(_settings);

  @override
  void save(SettingsDto dto) {}
}

class _MockAppScope implements IAppScope {
  final _settings = _MockSettingsStorage();

  @override
  ISettingsStorage get settingsStorage => _settings;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
        '${invocation.memberName} is not implemented in _MockAppScope',
      );
}

class _TestFailure extends Failure {
  const _TestFailure({super.message});
}

// --- Test Data ---

final _appScope = _MockAppScope();

final _testEntity = TestEntity(
  id: '1',
  title: 'English B2',
  type: TestType.tinder,
  createdAt: DateTime(2024),
  updatedAt: DateTime(2024),
);

final _longTitleTest = TestEntity(
  id: '1',
  title: 'Неправильные глаголы английского языка',
  type: TestType.tinder,
  createdAt: DateTime(2024),
  updatedAt: DateTime(2024),
);

final _sampleCards = [
  CardEntity(
    id: '1',
    testId: '1',
    front: 'Apple',
    answers: ['Яблоко'],
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
  ),
  CardEntity(
    id: '2',
    testId: '1',
    front: 'Serendipity',
    answers: ['Счастливая случайность'],
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
  ),
  CardEntity(
    id: '3',
    testId: '1',
    front: 'Ephemeral',
    answers: ['Мимолётный', 'недолговечный'],
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
  ),
];

/// Длинный список: шапка сворачивается при прокрутке.
final _manyCards = [
  for (var i = 1; i <= 14; i++)
    CardEntity(
      id: '$i',
      testId: '1',
      front: 'Word $i',
      answers: ['Слово $i'],
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
    ),
];

// --- Dependencies Wrapper ---

Widget _buildView({
  required TestDetailState state,
  bool disableAnimations = false,
  bool freezeTickers = false,
  ThemeData? theme,
  TestDetailTitleFont titleFont = TestDetailTitleFont.current,
}) {
  Widget view = Provider<IAppScope>.value(
    value: _appScope,
    child: ShaderScope(
      handler: ShaderHandler.forTesting(),
      child: TestDetailView(
        viewModel: _MockViewModel(state, titleFont: titleFont),
      ),
    ),
  );
  // Индикатор загрузки крутится бесконечно, и pumpAndSettle зависает;
  // с выключенными тикерами он стоит на первом кадре.
  if (freezeTickers) view = TickerMode(enabled: false, child: view);
  if (theme != null) view = Theme(data: theme, child: view);
  if (!disableAnimations) return view;

  // Фигура пустого состояния крутится бесконечно, и pumpAndSettle зависает;
  // при reduced motion она стоит.
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: view,
    ),
  );
}

/// Диалог на фоне экрана, как его показывает `showDialog`.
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

Widget _importDialog({List<String> files = const []}) => CsvImportDialog(
      viewModel: _MockViewModel(
        const TestDetailState.loading(),
        csvImport: CsvImportState(files: files),
      ),
    );

// --- Golden Tests ---

void main() {
  // 1. Loading state
  Zoloto.zolotoTest(
    'test_detail_loading',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: const TestDetailState.loading(),
      freezeTickers: true,
    ),
  );

  Zoloto.zolotoTest(
    'test_detail_loading_light',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: const TestDetailState.loading(),
      freezeTickers: true,
      theme: AppTheme.light(),
    ),
  );

  // 2. Error state
  Zoloto.zolotoTest(
    'test_detail_error',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: const TestDetailState.error(
        failure: _TestFailure(message: 'Test not found'),
      ),
      disableAnimations: true,
    ),
  );

  Zoloto.zolotoTest(
    'test_detail_error_light',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: const TestDetailState.error(
        failure: _TestFailure(message: 'Test not found'),
      ),
      disableAnimations: true,
      theme: AppTheme.light(),
    ),
  );

  // 3. Loaded — empty card list
  Zoloto.zolotoTest(
    'test_detail_loaded_empty',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: TestDetailState.loaded(
        test: _testEntity,
        cards: const [],
      ),
      disableAnimations: true,
    ),
  );

  Zoloto.zolotoTest(
    'test_detail_loaded_empty_light',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: TestDetailState.loaded(
        test: _testEntity,
        cards: const [],
      ),
      disableAnimations: true,
      theme: AppTheme.light(),
    ),
  );

  // 4. Loaded — with cards
  Zoloto.zolotoTest(
    'test_detail_loaded_with_cards',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: TestDetailState.loaded(
        test: _testEntity,
        cards: _sampleCards,
      ),
    ),
  );

  Zoloto.zolotoTest(
    'test_detail_loaded_with_cards_light',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: TestDetailState.loaded(
        test: _testEntity,
        cards: _sampleCards,
      ),
      theme: AppTheme.light(),
    ),
  );

  Zoloto.zolotoTest(
    'test_detail_loaded_with_cards_monochrome',
    widgetBuilder: (context, tester, testCase) => _buildView(
      state: TestDetailState.loaded(
        test: _testEntity,
        cards: _sampleCards,
      ),
      theme: AppTheme.dark(palette: const MonochromePalette()),
    ),
  );

  // Эксперимент testDetailTitleFont: шапка в вариантах A (current) и
  // B (tall), короткое и длинное название. A с коротким названием — снимки
  // test_detail_loaded_with_cards выше.
  for (final (name, titleFont, test, theme) in [
    ('title_tall', TestDetailTitleFont.tall, _testEntity, null),
    (
      'title_tall_light',
      TestDetailTitleFont.tall,
      _testEntity,
      AppTheme.light(),
    ),
    ('title_current_long', TestDetailTitleFont.current, _longTitleTest, null),
    (
      'title_current_long_light',
      TestDetailTitleFont.current,
      _longTitleTest,
      AppTheme.light(),
    ),
    ('title_tall_long', TestDetailTitleFont.tall, _longTitleTest, null),
    (
      'title_tall_long_light',
      TestDetailTitleFont.tall,
      _longTitleTest,
      AppTheme.light(),
    ),
  ]) {
    Zoloto.zolotoTest(
      'test_detail_$name',
      widgetBuilder: (context, tester, testCase) => _buildView(
        state: TestDetailState.loaded(test: test, cards: _sampleCards),
        titleFont: titleFont,
        theme: theme,
      ),
    );
  }

  // 5. Loaded — list scrolled, header collapsed to the toolbar
  for (final (name, theme) in [
    ('test_detail_loaded_collapsed', null),
    ('test_detail_loaded_collapsed_light', AppTheme.light()),
  ]) {
    Zoloto.zolotoTest(
      name,
      widgetBuilder: (context, tester, testCase) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .jumpTo(240);
        });

        return _buildView(
          state: TestDetailState.loaded(
            test: _testEntity,
            cards: _manyCards,
          ),
          disableAnimations: true,
          theme: theme,
        );
      },
    );
  }

  // Сворачивание шапки: то же название едет в строку кнопок. Две точки —
  // полпути и свёрнутая; раскрытая шапка — снимки test_detail_title_* и
  // test_detail_loaded_with_cards выше. Высота шапки без системного отступа —
  // 152, строки кнопок — 56.
  for (final (variant, titleFont) in [
    ('current', TestDetailTitleFont.current),
    ('tall', TestDetailTitleFont.tall),
  ]) {
    for (final (length, test) in [
      ('', _testEntity),
      ('_long', _longTitleTest),
    ]) {
      for (final (point, offset) in [('half', 48.0), ('collapsed', 96.0)]) {
        Zoloto.zolotoTest(
          'test_detail_title_$variant${length}_$point',
          widgetBuilder: (context, tester, testCase) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              tester
                  .state<ScrollableState>(find.byType(Scrollable).first)
                  .position
                  .jumpTo(offset);
            });

            return _buildView(
              state: TestDetailState.loaded(test: test, cards: _manyCards),
              disableAnimations: true,
              titleFont: titleFont,
            );
          },
        );
      }
    }
  }

  // 6. Test settings dialog
  Zoloto.zolotoTest(
    'test_settings_dialog_direct',
    widgetBuilder: (context, tester, testCase) => _buildDialog(
      const TestSettingsDialog(
        sidesMode: TestSidesMode.direct,
        answerIndex: 0,
        maxAnswerVariants: 3,
      ),
    ),
  );

  Zoloto.zolotoTest(
    'test_settings_dialog_swapped',
    widgetBuilder: (context, tester, testCase) => _buildDialog(
      const TestSettingsDialog(
        sidesMode: TestSidesMode.swapped,
        answerIndex: 0,
        maxAnswerVariants: 3,
      ),
    ),
  );

  Zoloto.zolotoTest(
    'test_settings_dialog_swapped_light',
    widgetBuilder: (context, tester, testCase) => _buildDialog(
      const TestSettingsDialog(
        sidesMode: TestSidesMode.swapped,
        answerIndex: 1,
        maxAnswerVariants: 3,
      ),
      theme: AppTheme.light(),
    ),
  );

  // 7. CSV import dialog
  Zoloto.zolotoTest(
    'csv_import_dialog_empty',
    widgetBuilder: (context, tester, testCase) =>
        _buildDialog(_importDialog()),
  );

  Zoloto.zolotoTest(
    'csv_import_dialog_empty_light',
    widgetBuilder: (context, tester, testCase) =>
        _buildDialog(_importDialog(), theme: AppTheme.light()),
  );

  Zoloto.zolotoTest(
    'csv_import_dialog_files',
    widgetBuilder: (context, tester, testCase) => _buildDialog(
      _importDialog(
        files: const ['/docs/kanji_1-20.csv', '/docs/english_b2_verbs.tsv'],
      ),
    ),
  );

  Zoloto.zolotoTest(
    'csv_import_dialog_files_monochrome',
    widgetBuilder: (context, tester, testCase) => _buildDialog(
      _importDialog(
        files: const ['/docs/kanji_1-20.csv', '/docs/english_b2_verbs.tsv'],
      ),
      theme: AppTheme.dark(palette: const MonochromePalette()),
    ),
  );
}
