import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('ru'),
  ];

  /// No description provided for @navigationMain.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navigationMain;

  /// No description provided for @navigationProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get navigationProfile;

  /// No description provided for @tinderTestAppBarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тест'**
  String get tinderTestAppBarTitle;

  /// No description provided for @tinderTestEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'В тесте нет карточек'**
  String get tinderTestEmptyTitle;

  /// No description provided for @tinderTestEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте карточки, чтобы начать тест'**
  String get tinderTestEmptySubtitle;

  /// No description provided for @tinderTestBackButton.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get tinderTestBackButton;

  /// No description provided for @tinderTestErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить тест'**
  String get tinderTestErrorTitle;

  /// No description provided for @tinderTestErrorMessage.
  ///
  /// In ru, this message translates to:
  /// **'Вернитесь назад и откройте тест ещё раз'**
  String get tinderTestErrorMessage;

  /// No description provided for @tinderTestProgressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Карточка {current} из {total}'**
  String tinderTestProgressLabel(int current, int total);

  /// No description provided for @tinderTestTapToShowAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы перевернуть'**
  String get tinderTestTapToShowAnswer;

  /// No description provided for @tinderTestUnknownBadge.
  ///
  /// In ru, this message translates to:
  /// **'НЕ ЗНАЮ'**
  String get tinderTestUnknownBadge;

  /// No description provided for @tinderTestKnownBadge.
  ///
  /// In ru, this message translates to:
  /// **'ЗНАЮ'**
  String get tinderTestKnownBadge;

  /// No description provided for @tinderTestUndoTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Отменить последний ответ'**
  String get tinderTestUndoTooltip;

  /// No description provided for @tinderTestSwipeUnknownHint.
  ///
  /// In ru, this message translates to:
  /// **'Не знаю'**
  String get tinderTestSwipeUnknownHint;

  /// No description provided for @tinderTestSwipeKnownHint.
  ///
  /// In ru, this message translates to:
  /// **'Знаю'**
  String get tinderTestSwipeKnownHint;

  /// No description provided for @tinderTestResultsRestartButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get tinderTestResultsRestartButton;

  /// No description provided for @tinderTestResultsDoneButton.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get tinderTestResultsDoneButton;

  /// No description provided for @tinderTestResultsAppBarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Результат'**
  String get tinderTestResultsAppBarTitle;

  /// No description provided for @tinderTestResultsPercentSemantics.
  ///
  /// In ru, this message translates to:
  /// **'Результат {percent} %'**
  String tinderTestResultsPercentSemantics(int percent);

  /// No description provided for @tinderTestResultsTitleGreat.
  ///
  /// In ru, this message translates to:
  /// **'Отличный результат!'**
  String get tinderTestResultsTitleGreat;

  /// No description provided for @tinderTestResultsTitleGood.
  ///
  /// In ru, this message translates to:
  /// **'Хорошая работа!'**
  String get tinderTestResultsTitleGood;

  /// No description provided for @tinderTestResultsTitleRetry.
  ///
  /// In ru, this message translates to:
  /// **'Есть над чем поработать'**
  String get tinderTestResultsTitleRetry;

  /// No description provided for @tinderTestResultsDeltaUp.
  ///
  /// In ru, this message translates to:
  /// **'+{delta}% к прошлому разу'**
  String tinderTestResultsDeltaUp(int delta);

  /// No description provided for @tinderTestResultsDeltaDown.
  ///
  /// In ru, this message translates to:
  /// **'−{delta}% от прошлого раза'**
  String tinderTestResultsDeltaDown(int delta);

  /// No description provided for @tinderTestResultsDeltaSame.
  ///
  /// In ru, this message translates to:
  /// **'Как в прошлый раз'**
  String get tinderTestResultsDeltaSame;

  /// No description provided for @tinderTestResultsFirstAttempt.
  ///
  /// In ru, this message translates to:
  /// **'Первое прохождение'**
  String get tinderTestResultsFirstAttempt;

  /// No description provided for @tinderTestResultsRecentAttempts.
  ///
  /// In ru, this message translates to:
  /// **'Последние прохождения'**
  String get tinderTestResultsRecentAttempts;

  /// No description provided for @tinderTestResultsAttemptsCount.
  ///
  /// In ru, this message translates to:
  /// **'{shown} из {total}'**
  String tinderTestResultsAttemptsCount(int shown, int total);

  /// No description provided for @tinderTestResultsAttemptNow.
  ///
  /// In ru, this message translates to:
  /// **'сейчас'**
  String get tinderTestResultsAttemptNow;

  /// No description provided for @tinderTestResultsDynamicsPlaceholderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Динамика появится позже'**
  String get tinderTestResultsDynamicsPlaceholderTitle;

  /// No description provided for @tinderTestResultsDynamicsPlaceholderSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Пройдите тест ещё раз — сравним результат с этим прохождением'**
  String get tinderTestResultsDynamicsPlaceholderSubtitle;

  /// No description provided for @tinderTestResultsByQuestion.
  ///
  /// In ru, this message translates to:
  /// **'По вопросам'**
  String get tinderTestResultsByQuestion;

  /// No description provided for @tinderTestResultsFilterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get tinderTestResultsFilterAll;

  /// No description provided for @tinderTestResultsFilterMistakes.
  ///
  /// In ru, this message translates to:
  /// **'Ошибки'**
  String get tinderTestResultsFilterMistakes;

  /// No description provided for @tinderTestResultsAnswerKnow.
  ///
  /// In ru, this message translates to:
  /// **'Знаю'**
  String get tinderTestResultsAnswerKnow;

  /// No description provided for @tinderTestResultsAnswerDontKnow.
  ///
  /// In ru, this message translates to:
  /// **'Не знаю'**
  String get tinderTestResultsAnswerDontKnow;

  /// No description provided for @tinderTestResultsTrendFirstCorrect.
  ///
  /// In ru, this message translates to:
  /// **'Впервые верно'**
  String get tinderTestResultsTrendFirstCorrect;

  /// No description provided for @tinderTestResultsTrendFixed.
  ///
  /// In ru, this message translates to:
  /// **'Исправлено'**
  String get tinderTestResultsTrendFixed;

  /// No description provided for @tinderTestResultsTrendForgot.
  ///
  /// In ru, this message translates to:
  /// **'Забыто'**
  String get tinderTestResultsTrendForgot;

  /// No description provided for @tinderTestResultsTrendRepeatedMistake.
  ///
  /// In ru, this message translates to:
  /// **'Снова ошибка'**
  String get tinderTestResultsTrendRepeatedMistake;

  /// No description provided for @tinderTestResultsTrendStable.
  ///
  /// In ru, this message translates to:
  /// **'Стабильно'**
  String get tinderTestResultsTrendStable;

  /// No description provided for @testsListAppBarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тесты'**
  String get testsListAppBarTitle;

  /// No description provided for @testsListErrorMessage.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка: {message}'**
  String testsListErrorMessage(String message);

  /// No description provided for @testsListUnknownError.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестная ошибка'**
  String get testsListUnknownError;

  /// No description provided for @testsListRetryButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get testsListRetryButton;

  /// No description provided for @testsListEmptyMessage.
  ///
  /// In ru, this message translates to:
  /// **'Нет тестов.\nНажмите + чтобы создать первый тест.'**
  String get testsListEmptyMessage;

  /// No description provided for @testsListDeleteDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить тест?'**
  String get testsListDeleteDialogTitle;

  /// No description provided for @testsListDeleteDialogMessage.
  ///
  /// In ru, this message translates to:
  /// **'Вы уверены, что хотите удалить \"{title}\"?'**
  String testsListDeleteDialogMessage(String title);

  /// No description provided for @testsListDeleteDialogCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get testsListDeleteDialogCancel;

  /// No description provided for @testsListDeleteDialogConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get testsListDeleteDialogConfirm;

  /// No description provided for @testsListNewTestNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите название теста'**
  String get testsListNewTestNameHint;

  /// No description provided for @testsListNewTestDescriptionHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите описание (необязательно)'**
  String get testsListNewTestDescriptionHint;

  /// No description provided for @testDetailLoadingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка...'**
  String get testDetailLoadingTitle;

  /// No description provided for @testDetailEditTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать тест'**
  String get testDetailEditTooltip;

  /// No description provided for @testDetailRetryButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get testDetailRetryButton;

  /// No description provided for @testDetailErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть тест'**
  String get testDetailErrorTitle;

  /// No description provided for @testDetailErrorDescription.
  ///
  /// In ru, this message translates to:
  /// **'Попробуйте ещё раз. Если не поможет, вернитесь назад и откройте тест заново.'**
  String get testDetailErrorDescription;

  /// No description provided for @testDetailStartButton.
  ///
  /// In ru, this message translates to:
  /// **'Начать тест'**
  String get testDetailStartButton;

  /// No description provided for @testDetailCardsSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карточки'**
  String get testDetailCardsSectionTitle;

  /// No description provided for @testDetailImportShortButton.
  ///
  /// In ru, this message translates to:
  /// **'Импорт'**
  String get testDetailImportShortButton;

  /// No description provided for @testDetailDeleteCardAction.
  ///
  /// In ru, this message translates to:
  /// **'Удалить карточку'**
  String get testDetailDeleteCardAction;

  /// No description provided for @testDetailCardsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Нет карточек} one{{count} карточка} few{{count} карточки} many{{count} карточек} other{{count} карточек}}'**
  String testDetailCardsCount(int count);

  /// No description provided for @testDetailEmptyCardsTitle.
  ///
  /// In ru, this message translates to:
  /// **'В тесте нет карточек'**
  String get testDetailEmptyCardsTitle;

  /// No description provided for @testDetailEmptyCardsMessage.
  ///
  /// In ru, this message translates to:
  /// **'Карточка — это вопрос и ответ к нему. Добавьте первую вручную или загрузите сразу несколько из файла.'**
  String get testDetailEmptyCardsMessage;

  /// No description provided for @testDetailEmptyAddCardButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить карточку'**
  String get testDetailEmptyAddCardButton;

  /// No description provided for @testDetailCardDeletedSnack.
  ///
  /// In ru, this message translates to:
  /// **'Карточка удалена'**
  String get testDetailCardDeletedSnack;

  /// No description provided for @testDetailSettingsButton.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get testDetailSettingsButton;

  /// No description provided for @testDetailSwapSides.
  ///
  /// In ru, this message translates to:
  /// **'Поменять стороны местами'**
  String get testDetailSwapSides;

  /// No description provided for @commonCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get commonSave;

  /// No description provided for @commonCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get commonCreate;

  /// No description provided for @commonUndo.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get commonUndo;

  /// No description provided for @commonReorderDone.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить порядок'**
  String get commonReorderDone;

  /// No description provided for @commonReorderHint.
  ///
  /// In ru, this message translates to:
  /// **'Перетащите, чтобы изменить порядок'**
  String get commonReorderHint;

  /// No description provided for @commonReorderHandle.
  ///
  /// In ru, this message translates to:
  /// **'Перетащить'**
  String get commonReorderHandle;

  /// No description provided for @actionSheetAccuracy.
  ///
  /// In ru, this message translates to:
  /// **'точность {percent}%'**
  String actionSheetAccuracy(int percent);

  /// No description provided for @testDetailNewCardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая карточка'**
  String get testDetailNewCardTitle;

  /// No description provided for @testDetailEditCardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать карточку'**
  String get testDetailEditCardTitle;

  /// No description provided for @testDetailEditTestTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать тест'**
  String get testDetailEditTestTitle;

  /// No description provided for @testDetailCardFrontLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос'**
  String get testDetailCardFrontLabel;

  /// No description provided for @testDetailCardFrontHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите вопрос'**
  String get testDetailCardFrontHint;

  /// No description provided for @testDetailCardBackLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ответ'**
  String get testDetailCardBackLabel;

  /// No description provided for @testDetailCardBackHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите ответ (варианты через |)'**
  String get testDetailCardBackHint;

  /// No description provided for @testDetailTestTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get testDetailTestTitleLabel;

  /// No description provided for @testDetailTestDescriptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get testDetailTestDescriptionLabel;

  /// No description provided for @testSettingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройка теста'**
  String get testSettingsTitle;

  /// No description provided for @testSettingsSides.
  ///
  /// In ru, this message translates to:
  /// **'Стороны вопроса'**
  String get testSettingsSides;

  /// No description provided for @testSettingsSidesDirect.
  ///
  /// In ru, this message translates to:
  /// **'Оригинал'**
  String get testSettingsSidesDirect;

  /// No description provided for @testSettingsSidesSwapped.
  ///
  /// In ru, this message translates to:
  /// **'Инверсия'**
  String get testSettingsSidesSwapped;

  /// No description provided for @testSettingsSidesChaos.
  ///
  /// In ru, this message translates to:
  /// **'Хаос'**
  String get testSettingsSidesChaos;

  /// No description provided for @testSettingsSidesDirectSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос и ответ как в карточке'**
  String get testSettingsSidesDirectSubtitle;

  /// No description provided for @testSettingsSwapSidesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Поменять вопрос и ответ местами'**
  String get testSettingsSwapSidesSubtitle;

  /// No description provided for @testSettingsSidesChaosSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сторона выбирается случайно для каждого вопроса'**
  String get testSettingsSidesChaosSubtitle;

  /// No description provided for @testSettingsAnswerVariant.
  ///
  /// In ru, this message translates to:
  /// **'Вариант ответа'**
  String get testSettingsAnswerVariant;

  /// No description provided for @testSettingsAnswerVariantSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Какой вариант ответа станет вопросом у перевёрнутой карточки'**
  String get testSettingsAnswerVariantSubtitle;

  /// No description provided for @testSettingsAnswerVariantOption.
  ///
  /// In ru, this message translates to:
  /// **'{number}-й'**
  String testSettingsAnswerVariantOption(String number);

  /// No description provided for @testSettingsAnswerVariantExample.
  ///
  /// In ru, this message translates to:
  /// **'Вопросом станет: {question}'**
  String testSettingsAnswerVariantExample(String question);

  /// No description provided for @testSettingsApply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get testSettingsApply;

  /// No description provided for @groupDetailMixup.
  ///
  /// In ru, this message translates to:
  /// **'Подмешивание вопросов'**
  String get groupDetailMixup;

  /// No description provided for @groupDetailMixupDescription.
  ///
  /// In ru, this message translates to:
  /// **'Добавляет вопросы из других тестов группы'**
  String get groupDetailMixupDescription;

  /// No description provided for @testDetailAddCardFab.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get testDetailAddCardFab;

  /// No description provided for @testsListAddTestFab.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get testsListAddTestFab;

  /// No description provided for @mainQuestionCardFront.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос'**
  String get mainQuestionCardFront;

  /// No description provided for @mainQuestionCardBack.
  ///
  /// In ru, this message translates to:
  /// **'Ответ'**
  String get mainQuestionCardBack;

  /// No description provided for @csvImportButton.
  ///
  /// In ru, this message translates to:
  /// **'Импорт из файла'**
  String get csvImportButton;

  /// No description provided for @csvImportDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Импорт карточек из файла'**
  String get csvImportDialogTitle;

  /// No description provided for @csvImportDialogDescription.
  ///
  /// In ru, this message translates to:
  /// **'Поддерживаемые форматы: CSV, TXT, TSV\n\nФормат файла:\n• 1 столбец — вопрос (слово)\n• 2 столбец — ответ (перевод)\n\nНесколько вариантов ответа можно разделить через | или //'**
  String get csvImportDialogDescription;

  /// No description provided for @csvImportDialogExample.
  ///
  /// In ru, this message translates to:
  /// **'apple;яблоко\ncat;кот | кошка\ndog;собака // пёс'**
  String get csvImportDialogExample;

  /// No description provided for @csvImportDelimiterLabel.
  ///
  /// In ru, this message translates to:
  /// **'Разделитель'**
  String get csvImportDelimiterLabel;

  /// No description provided for @csvImportDelimiterHint.
  ///
  /// In ru, this message translates to:
  /// **';'**
  String get csvImportDelimiterHint;

  /// No description provided for @csvImportAddFiles.
  ///
  /// In ru, this message translates to:
  /// **'Добавить файлы'**
  String get csvImportAddFiles;

  /// No description provided for @csvImportRemoveFile.
  ///
  /// In ru, this message translates to:
  /// **'Убрать файл'**
  String get csvImportRemoveFile;

  /// No description provided for @csvImportFilesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Файлы'**
  String get csvImportFilesTitle;

  /// No description provided for @csvImportNoFiles.
  ///
  /// In ru, this message translates to:
  /// **'Файлы не выбраны'**
  String get csvImportNoFiles;

  /// No description provided for @csvImportDialogContinue.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать'**
  String get csvImportDialogContinue;

  /// No description provided for @csvImportDialogCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get csvImportDialogCancel;

  /// No description provided for @csvImportErrorEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Файл пустой или не содержит данных'**
  String get csvImportErrorEmpty;

  /// No description provided for @csvImportErrorFormat.
  ///
  /// In ru, this message translates to:
  /// **'Неверный формат файла. Требуется минимум 2 столбца.'**
  String get csvImportErrorFormat;

  /// No description provided for @csvImportErrorRead.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось прочитать файл'**
  String get csvImportErrorRead;

  /// No description provided for @csvImportSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Импортировано карточек: {count} из {fileCount, plural, one{{fileCount} файла} other{{fileCount} файлов}}'**
  String csvImportSuccess(int count, int fileCount);

  /// No description provided for @csvImportPartialSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Импортировано карточек: {count}. Не удалось загрузить: {failedFiles}'**
  String csvImportPartialSuccess(int count, String failedFiles);

  /// No description provided for @csvImportCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Импорт отменён'**
  String get csvImportCancelled;

  /// No description provided for @testMergeAppBarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Объединение тестов'**
  String get testMergeAppBarTitle;

  /// No description provided for @testMergeConfirmButton.
  ///
  /// In ru, this message translates to:
  /// **'Объединить'**
  String get testMergeConfirmButton;

  /// No description provided for @testMergeNewTestTitle.
  ///
  /// In ru, this message translates to:
  /// **'Название нового теста'**
  String get testMergeNewTestTitle;

  /// No description provided for @testMergeSuccessMessage.
  ///
  /// In ru, this message translates to:
  /// **'Тест успешно создан'**
  String get testMergeSuccessMessage;

  /// No description provided for @testMergeSelectHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите тесты для объединения'**
  String get testMergeSelectHint;

  /// No description provided for @testActionsDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Действия'**
  String get testActionsDialogTitle;

  /// No description provided for @testActionMerge.
  ///
  /// In ru, this message translates to:
  /// **'Объединить с другими'**
  String get testActionMerge;

  /// No description provided for @profileSettingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileSettingsTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @profileShaderAnimationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Анимация фона'**
  String get profileShaderAnimationTitle;

  /// No description provided for @profileAccentColorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Акцентный цвет'**
  String get profileAccentColorTitle;

  /// No description provided for @profileAnimationSpeedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Скорость анимаций'**
  String get profileAnimationSpeedTitle;

  /// No description provided for @profileAnimationDurationLabel.
  ///
  /// In ru, this message translates to:
  /// **'{duration} мс'**
  String profileAnimationDurationLabel(int duration);

  /// No description provided for @profileCardFontSizeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Размер шрифта на карточке'**
  String get profileCardFontSizeTitle;

  /// No description provided for @profileCardFontSizeLabel.
  ///
  /// In ru, this message translates to:
  /// **'{value} px'**
  String profileCardFontSizeLabel(int value);

  /// No description provided for @questionStatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get questionStatsTitle;

  /// No description provided for @questionStatsEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистики пока нет'**
  String get questionStatsEmptyTitle;

  /// No description provided for @questionStatsEmptyMessage.
  ///
  /// In ru, this message translates to:
  /// **'Пройдите тест — здесь появится статистика по каждой карточке.'**
  String get questionStatsEmptyMessage;

  /// No description provided for @questionStatsEmptyAction.
  ///
  /// In ru, this message translates to:
  /// **'К группам'**
  String get questionStatsEmptyAction;

  /// No description provided for @questionStatsCorrectLabel.
  ///
  /// In ru, this message translates to:
  /// **'Правильно'**
  String get questionStatsCorrectLabel;

  /// No description provided for @questionStatsIncorrectLabel.
  ///
  /// In ru, this message translates to:
  /// **'Неправильно'**
  String get questionStatsIncorrectLabel;

  /// No description provided for @questionStatsStreakLabel.
  ///
  /// In ru, this message translates to:
  /// **'Серия'**
  String get questionStatsStreakLabel;

  /// No description provided for @questionStatsAccuracyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Точность'**
  String get questionStatsAccuracyLabel;

  /// No description provided for @questionStatsSortByDate.
  ///
  /// In ru, this message translates to:
  /// **'По дате'**
  String get questionStatsSortByDate;

  /// No description provided for @questionStatsSortByStreak.
  ///
  /// In ru, this message translates to:
  /// **'По серии'**
  String get questionStatsSortByStreak;

  /// No description provided for @questionStatsSortByAccuracy.
  ///
  /// In ru, this message translates to:
  /// **'По точности'**
  String get questionStatsSortByAccuracy;

  /// No description provided for @questionStatsSortTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сортировка'**
  String get questionStatsSortTitle;

  /// No description provided for @questionStatsSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по карточкам'**
  String get questionStatsSearchHint;

  /// No description provided for @questionStatsSearchFound.
  ///
  /// In ru, this message translates to:
  /// **'Найдено: {count}'**
  String questionStatsSearchFound(int count);

  /// No description provided for @questionStatsSearchEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get questionStatsSearchEmpty;

  /// No description provided for @questionStatsSearchEmptyMessage.
  ///
  /// In ru, this message translates to:
  /// **'По запросу «{query}» совпадений нет'**
  String questionStatsSearchEmptyMessage(String query);

  /// No description provided for @questionStatsSearchReset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить поиск'**
  String get questionStatsSearchReset;

  /// No description provided for @questionStatsTotalCount.
  ///
  /// In ru, this message translates to:
  /// **'Всего: {count}'**
  String questionStatsTotalCount(int count);

  /// No description provided for @profileDashboardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileDashboardTitle;

  /// No description provided for @profileIdentityName.
  ///
  /// In ru, this message translates to:
  /// **'karto4ki'**
  String get profileIdentityName;

  /// No description provided for @profileIdentitySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'{groups, plural, one{{groups} группа} few{{groups} группы} many{{groups} групп} other{{groups} групп}} · {tests, plural, one{{tests} тест} few{{tests} теста} many{{tests} тестов} other{{tests} тестов}}'**
  String profileIdentitySubtitle(int groups, int tests);

  /// No description provided for @profileStatsCardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get profileStatsCardTitle;

  /// No description provided for @profileStatsCardMore.
  ///
  /// In ru, this message translates to:
  /// **'Подробнее'**
  String get profileStatsCardMore;

  /// No description provided for @profileRingAccuracy.
  ///
  /// In ru, this message translates to:
  /// **'Точность'**
  String get profileRingAccuracy;

  /// No description provided for @profileAccuracySemantics.
  ///
  /// In ru, this message translates to:
  /// **'Точность {percent} %'**
  String profileAccuracySemantics(int percent);

  /// No description provided for @profileRingMastered.
  ///
  /// In ru, this message translates to:
  /// **'Изучено'**
  String get profileRingMastered;

  /// No description provided for @profileRingFlawless.
  ///
  /// In ru, this message translates to:
  /// **'Без ошибок'**
  String get profileRingFlawless;

  /// No description provided for @profileStreakDaysSuffix.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{день подряд} few{дня подряд} many{дней подряд} other{дней подряд}}'**
  String profileStreakDaysSuffix(int count);

  /// No description provided for @profileStreakWeekSemantics.
  ///
  /// In ru, this message translates to:
  /// **'Дней с прохождением на этой неделе: {count} из 7'**
  String profileStreakWeekSemantics(int count);

  /// No description provided for @profileStreakBest.
  ///
  /// In ru, this message translates to:
  /// **'Лучшая серия: {count, plural, one{{count} день} few{{count} дня} many{{count} дней} other{{count} дней}}'**
  String profileStreakBest(int count);

  /// No description provided for @profileWeekdayMon.
  ///
  /// In ru, this message translates to:
  /// **'Пн'**
  String get profileWeekdayMon;

  /// No description provided for @profileWeekdayTue.
  ///
  /// In ru, this message translates to:
  /// **'Вт'**
  String get profileWeekdayTue;

  /// No description provided for @profileWeekdayWed.
  ///
  /// In ru, this message translates to:
  /// **'Ср'**
  String get profileWeekdayWed;

  /// No description provided for @profileWeekdayThu.
  ///
  /// In ru, this message translates to:
  /// **'Чт'**
  String get profileWeekdayThu;

  /// No description provided for @profileWeekdayFri.
  ///
  /// In ru, this message translates to:
  /// **'Пт'**
  String get profileWeekdayFri;

  /// No description provided for @profileWeekdaySat.
  ///
  /// In ru, this message translates to:
  /// **'Сб'**
  String get profileWeekdaySat;

  /// No description provided for @profileWeekdaySun.
  ///
  /// In ru, this message translates to:
  /// **'Вс'**
  String get profileWeekdaySun;

  /// No description provided for @profileMetricAnswers.
  ///
  /// In ru, this message translates to:
  /// **'всего'**
  String get profileMetricAnswers;

  /// No description provided for @profileMetricCards.
  ///
  /// In ru, this message translates to:
  /// **'карточек'**
  String get profileMetricCards;

  /// No description provided for @profileMetricWeak.
  ///
  /// In ru, this message translates to:
  /// **'слабые'**
  String get profileMetricWeak;

  /// No description provided for @profileMetricActiveDays.
  ///
  /// In ru, this message translates to:
  /// **'активные\nдни'**
  String get profileMetricActiveDays;

  /// No description provided for @profileMetricAvgPerDay.
  ///
  /// In ru, this message translates to:
  /// **'в день'**
  String get profileMetricAvgPerDay;

  /// No description provided for @profileLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить статистику'**
  String get profileLoadError;

  /// No description provided for @profileRetryButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get profileRetryButton;

  /// No description provided for @groupsListAppBarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Группы'**
  String get groupsListAppBarTitle;

  /// No description provided for @groupsListEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет групп'**
  String get groupsListEmptyTitle;

  /// No description provided for @groupsListEmptyMessage.
  ///
  /// In ru, this message translates to:
  /// **'Группа объединяет тесты по одной теме. Создайте первую, чтобы начать.'**
  String get groupsListEmptyMessage;

  /// No description provided for @groupsListEmptyCreateButton.
  ///
  /// In ru, this message translates to:
  /// **'Создать группу'**
  String get groupsListEmptyCreateButton;

  /// No description provided for @groupsListAddGroupFab.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get groupsListAddGroupFab;

  /// No description provided for @groupsListDeleteDialogCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get groupsListDeleteDialogCancel;

  /// No description provided for @groupsListDeleteDialogConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get groupsListDeleteDialogConfirm;

  /// No description provided for @groupsListActionRename.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать'**
  String get groupsListActionRename;

  /// No description provided for @groupsListActionSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки группы'**
  String get groupsListActionSettings;

  /// No description provided for @groupsListActionDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить группу'**
  String get groupsListActionDelete;

  /// No description provided for @groupsListReorderButton.
  ///
  /// In ru, this message translates to:
  /// **'Изменить порядок групп'**
  String get groupsListReorderButton;

  /// No description provided for @groupsListDeleteGroupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить группу «{title}»?'**
  String groupsListDeleteGroupTitle(String title);

  /// No description provided for @groupsListDeleteGroupBody.
  ///
  /// In ru, this message translates to:
  /// **'Удалится только группа — тесты из неё останутся в приложении.'**
  String get groupsListDeleteGroupBody;

  /// No description provided for @groupsListTestCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} {count, plural, one{тест} few{теста} many{тестов} other{тестов}}'**
  String groupsListTestCount(int count);

  /// No description provided for @groupsListErrorMessage.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка: {message}'**
  String groupsListErrorMessage(String message);

  /// No description provided for @groupsListUnknownError.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестная ошибка'**
  String get groupsListUnknownError;

  /// No description provided for @groupsListNewGroupDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая группа'**
  String get groupsListNewGroupDialogTitle;

  /// No description provided for @groupsListNewGroupNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Название группы'**
  String get groupsListNewGroupNameHint;

  /// No description provided for @groupsListNewGroupCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get groupsListNewGroupCancel;

  /// No description provided for @groupsListNewGroupCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get groupsListNewGroupCreate;

  /// No description provided for @groupsListNoTests.
  ///
  /// In ru, this message translates to:
  /// **'Нет тестов'**
  String get groupsListNoTests;

  /// No description provided for @groupsListAddTest.
  ///
  /// In ru, this message translates to:
  /// **'Добавить тест'**
  String get groupsListAddTest;

  /// No description provided for @groupsListNotStarted.
  ///
  /// In ru, this message translates to:
  /// **'Ещё не начат'**
  String get groupsListNotStarted;

  /// No description provided for @progressGreatAccuracy.
  ///
  /// In ru, this message translates to:
  /// **'Отличная точность'**
  String get progressGreatAccuracy;

  /// No description provided for @progressWeakCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} {count, plural, one{слабый} few{слабых} many{слабых} other{слабых}}'**
  String progressWeakCount(int count);

  /// No description provided for @progressNewCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} {count, plural, one{новый} few{новых} many{новых} other{новых}}'**
  String progressNewCount(int count);

  /// No description provided for @progressStudied.
  ///
  /// In ru, this message translates to:
  /// **'занимались {when}'**
  String progressStudied(String when);

  /// No description provided for @progressToday.
  ///
  /// In ru, this message translates to:
  /// **'сегодня'**
  String get progressToday;

  /// No description provided for @progressYesterday.
  ///
  /// In ru, this message translates to:
  /// **'вчера'**
  String get progressYesterday;

  /// No description provided for @progressDaysAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count} {count, plural, one{день} few{дня} many{дней} other{дней}} назад'**
  String progressDaysAgo(int count);

  /// No description provided for @groupsListActiveSessionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить тест'**
  String get groupsListActiveSessionLabel;

  /// No description provided for @groupsListActiveSessionCards.
  ///
  /// In ru, this message translates to:
  /// **'{current} из {total} {total, plural, one{карточки} few{карточек} many{карточек} other{карточки}}'**
  String groupsListActiveSessionCards(int current, int total);

  /// No description provided for @groupsListActiveSessionResume.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get groupsListActiveSessionResume;

  /// No description provided for @groupsListActiveSessionDismiss.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get groupsListActiveSessionDismiss;

  /// No description provided for @groupDetailLoadingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка...'**
  String get groupDetailLoadingTitle;

  /// No description provided for @groupDetailAddTestFab.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get groupDetailAddTestFab;

  /// No description provided for @groupDetailEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'В группе нет тестов'**
  String get groupDetailEmptyTitle;

  /// No description provided for @groupDetailEmptyMessage.
  ///
  /// In ru, this message translates to:
  /// **'Тест — это набор карточек-вопросов. Добавьте карточки вручную или загрузите их из файла.'**
  String get groupDetailEmptyMessage;

  /// No description provided for @groupDetailErrorMessage.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка: {message}'**
  String groupDetailErrorMessage(String message);

  /// No description provided for @groupDetailUnknownError.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестная ошибка'**
  String get groupDetailUnknownError;

  /// No description provided for @groupDetailEditTitleDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать группу'**
  String get groupDetailEditTitleDialogTitle;

  /// No description provided for @groupDetailEditTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Название группы'**
  String get groupDetailEditTitleHint;

  /// No description provided for @groupDetailEditTitleCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get groupDetailEditTitleCancel;

  /// No description provided for @groupDetailEditTitleSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get groupDetailEditTitleSave;

  /// No description provided for @groupDetailNewTestDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новый тест'**
  String get groupDetailNewTestDialogTitle;

  /// No description provided for @groupDetailNewTestNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Название теста'**
  String get groupDetailNewTestNameHint;

  /// No description provided for @groupDetailNewTestDescriptionHint.
  ///
  /// In ru, this message translates to:
  /// **'Описание (необязательно)'**
  String get groupDetailNewTestDescriptionHint;

  /// No description provided for @groupDetailNewTestCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get groupDetailNewTestCancel;

  /// No description provided for @groupDetailNewTestCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get groupDetailNewTestCreate;

  /// No description provided for @groupDetailTestActionsRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из группы'**
  String get groupDetailTestActionsRemove;

  /// No description provided for @groupDetailAddToGroupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите группы'**
  String get groupDetailAddToGroupTitle;

  /// No description provided for @groupDetailAddToGroupEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Нет других групп'**
  String get groupDetailAddToGroupEmpty;

  /// No description provided for @groupDetailAddToGroupSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get groupDetailAddToGroupSave;

  /// No description provided for @groupDetailAddToGroupCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get groupDetailAddToGroupCancel;

  /// No description provided for @groupDetailTestActionsStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get groupDetailTestActionsStart;

  /// No description provided for @groupDetailTestActionsRename.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать'**
  String get groupDetailTestActionsRename;

  /// No description provided for @groupDetailTestActionsMove.
  ///
  /// In ru, this message translates to:
  /// **'Переместить в группу'**
  String get groupDetailTestActionsMove;

  /// No description provided for @groupDetailTestActionsImport.
  ///
  /// In ru, this message translates to:
  /// **'Импорт карточек'**
  String get groupDetailTestActionsImport;

  /// No description provided for @groupDetailRenameTestTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать тест'**
  String get groupDetailRenameTestTitle;

  /// No description provided for @groupDetailRenameTestHint.
  ///
  /// In ru, this message translates to:
  /// **'Название теста'**
  String get groupDetailRenameTestHint;

  /// No description provided for @groupDetailTestRemovedSnack.
  ///
  /// In ru, this message translates to:
  /// **'«{title}» убран из группы'**
  String groupDetailTestRemovedSnack(String title);

  /// No description provided for @groupDetailTestRemovedLastGroupSnack.
  ///
  /// In ru, this message translates to:
  /// **'«{title}» убран — других групп у теста нет'**
  String groupDetailTestRemovedLastGroupSnack(String title);

  /// No description provided for @groupDetailMixupRange.
  ///
  /// In ru, this message translates to:
  /// **'Количество: {min}–{max}'**
  String groupDetailMixupRange(int min, int max);

  /// No description provided for @groupDetailMixupCountLabel.
  ///
  /// In ru, this message translates to:
  /// **'Количество'**
  String get groupDetailMixupCountLabel;

  /// No description provided for @groupDetailMixupAlgorithm.
  ///
  /// In ru, this message translates to:
  /// **'Алгоритм подмешивания'**
  String get groupDetailMixupAlgorithm;

  /// No description provided for @groupDetailMixupAlgorithmClassic.
  ///
  /// In ru, this message translates to:
  /// **'Классический'**
  String get groupDetailMixupAlgorithmClassic;

  /// No description provided for @groupDetailMixupAlgorithmScoring.
  ///
  /// In ru, this message translates to:
  /// **'Умный'**
  String get groupDetailMixupAlgorithmScoring;

  /// No description provided for @groupDetailStreakCoefficients.
  ///
  /// In ru, this message translates to:
  /// **'Коэффициенты streak'**
  String get groupDetailStreakCoefficients;

  /// No description provided for @groupDetailStreakNegativeBonus.
  ///
  /// In ru, this message translates to:
  /// **'Бонус ошибок'**
  String get groupDetailStreakNegativeBonus;

  /// No description provided for @groupDetailStreakPositivePenalty.
  ///
  /// In ru, this message translates to:
  /// **'Штраф верных'**
  String get groupDetailStreakPositivePenalty;

  /// No description provided for @groupDetailStreakReset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить по умолчанию'**
  String get groupDetailStreakReset;

  /// No description provided for @groupDetailSettingsSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подмешивание'**
  String get groupDetailSettingsSheetTitle;

  /// No description provided for @groupDetailSettingsButton.
  ///
  /// In ru, this message translates to:
  /// **'Настройки подмешивания'**
  String get groupDetailSettingsButton;

  /// No description provided for @groupDetailReorderAction.
  ///
  /// In ru, this message translates to:
  /// **'Расставить порядок'**
  String get groupDetailReorderAction;

  /// No description provided for @groupDetailReorderDescription.
  ///
  /// In ru, this message translates to:
  /// **'Перетащите тесты в нужном порядке'**
  String get groupDetailReorderDescription;

  /// No description provided for @groupDetailTestsHeader.
  ///
  /// In ru, this message translates to:
  /// **'Тесты'**
  String get groupDetailTestsHeader;

  /// No description provided for @groupDetailMastered.
  ///
  /// In ru, this message translates to:
  /// **'изучено'**
  String get groupDetailMastered;

  /// No description provided for @groupDetailLearning.
  ///
  /// In ru, this message translates to:
  /// **'изучаются'**
  String get groupDetailLearning;

  /// No description provided for @groupDetailWeak.
  ///
  /// In ru, this message translates to:
  /// **'слабые'**
  String get groupDetailWeak;

  /// No description provided for @groupDetailNew.
  ///
  /// In ru, this message translates to:
  /// **'новые'**
  String get groupDetailNew;

  /// No description provided for @groupDetailTestNotStarted.
  ///
  /// In ru, this message translates to:
  /// **'Не начат'**
  String get groupDetailTestNotStarted;

  /// No description provided for @groupDetailTestAddCards.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get groupDetailTestAddCards;

  /// No description provided for @groupDetailNewTestButton.
  ///
  /// In ru, this message translates to:
  /// **'Новый тест'**
  String get groupDetailNewTestButton;

  /// No description provided for @groupDetailQuestionCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Нет вопросов} one{{count} вопрос} few{{count} вопроса} many{{count} вопросов} other{{count} вопросов}}'**
  String groupDetailQuestionCount(int count);

  /// No description provided for @authTitle.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт'**
  String get authTitle;

  /// No description provided for @authSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация групп, тестов и прогресса между устройствами. Все карточки продолжат работать и без входа.'**
  String get authSubtitle;

  /// No description provided for @authGoogleButton.
  ///
  /// In ru, this message translates to:
  /// **'Войти через Google'**
  String get authGoogleButton;

  /// No description provided for @authContinueAsGuest.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить без входа'**
  String get authContinueAsGuest;

  /// No description provided for @authLegalNote.
  ///
  /// In ru, this message translates to:
  /// **'Продолжая, вы принимаете условия использования и политику конфиденциальности.'**
  String get authLegalNote;

  /// No description provided for @authErrorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти. Попробуйте ещё раз'**
  String get authErrorGeneric;

  /// No description provided for @authWelcomeSnack.
  ///
  /// In ru, this message translates to:
  /// **'Ваши локальные тесты добавлены в аккаунт'**
  String get authWelcomeSnack;

  /// No description provided for @profileSignInTitle.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт'**
  String get profileSignInTitle;

  /// No description provided for @profileSignInSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы синхронизировать прогресс'**
  String get profileSignInSubtitle;

  /// No description provided for @profileSignOutRow.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get profileSignOutRow;

  /// No description provided for @profileSignOutDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get profileSignOutDialogTitle;

  /// No description provided for @profileSignOutDialogMessage.
  ///
  /// In ru, this message translates to:
  /// **'Локальные карточки останутся на устройстве, синхронизация остановится.'**
  String get profileSignOutDialogMessage;

  /// No description provided for @profileSignOutDialogConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get profileSignOutDialogConfirm;

  /// No description provided for @syncTitleSynced.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизировано'**
  String get syncTitleSynced;

  /// No description provided for @syncTitleSyncing.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация…'**
  String get syncTitleSyncing;

  /// No description provided for @syncTitleNotSynced.
  ///
  /// In ru, this message translates to:
  /// **'Не синхронизировано'**
  String get syncTitleNotSynced;

  /// No description provided for @syncTitleOffline.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн'**
  String get syncTitleOffline;

  /// No description provided for @syncTitleExpired.
  ///
  /// In ru, this message translates to:
  /// **'Сессия истекла'**
  String get syncTitleExpired;

  /// No description provided for @syncTitleFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось синхронизировать'**
  String get syncTitleFailed;

  /// No description provided for @syncSubtitleSyncedRelative.
  ///
  /// In ru, this message translates to:
  /// **'Последний раз — {time}'**
  String syncSubtitleSyncedRelative(String time);

  /// No description provided for @syncSubtitleNever.
  ///
  /// In ru, this message translates to:
  /// **'Ещё не синхронизировано'**
  String get syncSubtitleNever;

  /// No description provided for @syncSubtitleSyncingCounted.
  ///
  /// In ru, this message translates to:
  /// **'Загружено {done} из {total} изменений'**
  String syncSubtitleSyncingCounted(int done, int total);

  /// No description provided for @syncSubtitleSyncingPlain.
  ///
  /// In ru, this message translates to:
  /// **'Отправляем изменения и забираем свежие'**
  String get syncSubtitleSyncingPlain;

  /// No description provided for @syncSubtitlePending.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} изменение ждёт отправки} few{{count} изменения ждут отправки} many{{count} изменений ждут отправки} other{{count} изменения ждут отправки}}'**
  String syncSubtitlePending(int count);

  /// No description provided for @syncSubtitleOffline.
  ///
  /// In ru, this message translates to:
  /// **'Отправим изменения, когда появится сеть'**
  String get syncSubtitleOffline;

  /// No description provided for @syncSubtitleExpired.
  ///
  /// In ru, this message translates to:
  /// **'Войдите заново, чтобы синхронизация продолжилась'**
  String get syncSubtitleExpired;

  /// No description provided for @syncSubtitleFailed.
  ///
  /// In ru, this message translates to:
  /// **'Изменения сохранены на устройстве, попробуйте повторить'**
  String get syncSubtitleFailed;

  /// No description provided for @syncDialogBodySynced.
  ///
  /// In ru, this message translates to:
  /// **'Все карточки, группы и прогресс сохранены на сервере.'**
  String get syncDialogBodySynced;

  /// No description provided for @syncDialogBodySyncing.
  ///
  /// In ru, this message translates to:
  /// **'Отправляем изменения и забираем свежие карточки с сервера.'**
  String get syncDialogBodySyncing;

  /// No description provided for @syncDialogBodyNotSynced.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} изменение пока только на устройстве: его не увидят другие ваши устройства.} few{{count} изменения пока только на устройстве: их не увидят другие ваши устройства.} many{{count} изменений пока только на устройстве: их не увидят другие ваши устройства.} other{{count} изменения пока только на устройстве: их не увидят другие ваши устройства.}}'**
  String syncDialogBodyNotSynced(int count);

  /// No description provided for @syncDialogBodyOffline.
  ///
  /// In ru, this message translates to:
  /// **'Нет подключения. Приложение работает офлайн, изменения сохраняются на устройстве и уедут автоматически.'**
  String get syncDialogBodyOffline;

  /// No description provided for @syncDialogBodyExpired.
  ///
  /// In ru, this message translates to:
  /// **'Срок сессии истёк, поэтому синхронизация остановлена. Карточки и прогресс сохранены на устройстве.'**
  String get syncDialogBodyExpired;

  /// No description provided for @syncDialogBodyFailed.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация не удалась. Карточки и прогресс сохранены на устройстве.'**
  String get syncDialogBodyFailed;

  /// No description provided for @syncDialogLastSyncLabel.
  ///
  /// In ru, this message translates to:
  /// **'Последняя синхронизация'**
  String get syncDialogLastSyncLabel;

  /// No description provided for @syncDialogLastSyncApprox.
  ///
  /// In ru, this message translates to:
  /// **'Примерно {time}'**
  String syncDialogLastSyncApprox(String time);

  /// No description provided for @syncDialogClose.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get syncDialogClose;

  /// No description provided for @syncActionSync.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизировать'**
  String get syncActionSync;

  /// No description provided for @syncActionRetry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get syncActionRetry;

  /// No description provided for @syncActionSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get syncActionSignIn;

  /// No description provided for @syncTimeJustNow.
  ///
  /// In ru, this message translates to:
  /// **'только что'**
  String get syncTimeJustNow;

  /// No description provided for @syncTimeMinutesAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} минуту назад} few{{count} минуты назад} many{{count} минут назад} other{{count} минуты назад}}'**
  String syncTimeMinutesAgo(int count);

  /// No description provided for @syncTimeHoursAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} час назад} few{{count} часа назад} many{{count} часов назад} other{{count} часа назад}}'**
  String syncTimeHoursAgo(int count);

  /// No description provided for @syncTimeToday.
  ///
  /// In ru, this message translates to:
  /// **'сегодня в {time}'**
  String syncTimeToday(String time);

  /// No description provided for @syncTimeYesterday.
  ///
  /// In ru, this message translates to:
  /// **'вчера в {time}'**
  String syncTimeYesterday(String time);

  /// No description provided for @syncTimeAtDate.
  ///
  /// In ru, this message translates to:
  /// **'{date} в {time}'**
  String syncTimeAtDate(String date, String time);

  /// No description provided for @syncReauthTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нужно войти заново'**
  String get syncReauthTitle;

  /// No description provided for @syncReauthBody.
  ///
  /// In ru, this message translates to:
  /// **'Срок сессии истёк. Карточки и прогресс сохранены на устройстве — после входа всё уедет на сервер.'**
  String get syncReauthBody;

  /// No description provided for @syncReauthLater.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get syncReauthLater;

  /// No description provided for @syncReauthSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get syncReauthSignIn;

  /// No description provided for @groupsListTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои группы'**
  String get groupsListTitle;

  /// No description provided for @syncSubtitleSyncedNoTime.
  ///
  /// In ru, this message translates to:
  /// **'Все изменения на сервере'**
  String get syncSubtitleSyncedNoTime;

  /// No description provided for @settingsHistoryTitle.
  ///
  /// In ru, this message translates to:
  /// **'История прохождений'**
  String get settingsHistoryTitle;

  /// No description provided for @settingsHistoryDescription.
  ///
  /// In ru, this message translates to:
  /// **'Прохождения тестов для графиков и динамики на экране результата'**
  String get settingsHistoryDescription;

  /// No description provided for @settingsHistoryUsage.
  ///
  /// In ru, this message translates to:
  /// **'Занимает {size}'**
  String settingsHistoryUsage(String size);

  /// No description provided for @settingsHistoryUsageEstimate.
  ///
  /// In ru, this message translates to:
  /// **'Занимает ≈ {size}'**
  String settingsHistoryUsageEstimate(String size);

  /// No description provided for @settingsHistoryUsageUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Размер неизвестен'**
  String get settingsHistoryUsageUnknown;

  /// No description provided for @settingsHistoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пусто'**
  String get settingsHistoryEmpty;

  /// No description provided for @settingsHistoryClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get settingsHistoryClear;

  /// No description provided for @settingsHistoryClearDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очистить историю прохождений?'**
  String get settingsHistoryClearDialogTitle;

  /// No description provided for @settingsHistoryClearDialogMessage.
  ///
  /// In ru, this message translates to:
  /// **'Графики и динамика по вопросам начнутся заново. Статистика, тесты и карточки останутся.'**
  String get settingsHistoryClearDialogMessage;

  /// No description provided for @settingsHistoryClearDialogConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get settingsHistoryClearDialogConfirm;

  /// No description provided for @settingsHistoryClearedSnack.
  ///
  /// In ru, this message translates to:
  /// **'История очищена'**
  String get settingsHistoryClearedSnack;

  /// No description provided for @settingsHistoryClearFailedSnack.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось очистить историю'**
  String get settingsHistoryClearFailedSnack;

  /// No description provided for @settingsHistorySizeBytes.
  ///
  /// In ru, this message translates to:
  /// **'{size} Б'**
  String settingsHistorySizeBytes(String size);

  /// No description provided for @settingsHistorySizeKilobytes.
  ///
  /// In ru, this message translates to:
  /// **'{size} КБ'**
  String settingsHistorySizeKilobytes(String size);

  /// No description provided for @settingsHistorySizeMegabytes.
  ///
  /// In ru, this message translates to:
  /// **'{size} МБ'**
  String settingsHistorySizeMegabytes(String size);

  /// No description provided for @settingsCardsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карточки'**
  String get settingsCardsTitle;

  /// No description provided for @settingsExportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт статистики'**
  String get settingsExportTitle;

  /// No description provided for @settingsExportDescription.
  ///
  /// In ru, this message translates to:
  /// **'Сохранит два CSV: question_stats и cards. В stats — счётчики ответов и компоненты score под текущими весами.'**
  String get settingsExportDescription;

  /// No description provided for @settingsExportButton.
  ///
  /// In ru, this message translates to:
  /// **'Экспортировать в CSV'**
  String get settingsExportButton;

  /// No description provided for @settingsExportDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите папку для экспорта статистики'**
  String get settingsExportDialogTitle;

  /// No description provided for @settingsExportSuccessSnack.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт: {questionCount} вопросов, {cardCount} карточек\n{statsFilePath}\n{cardsFilePath}'**
  String settingsExportSuccessSnack(
    int questionCount,
    int cardCount,
    String statsFilePath,
    String cardsFilePath,
  );

  /// No description provided for @settingsExportCancelledSnack.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт отменён'**
  String get settingsExportCancelledSnack;

  /// No description provided for @settingsExportEmptySnack.
  ///
  /// In ru, this message translates to:
  /// **'Нет данных для экспорта'**
  String get settingsExportEmptySnack;

  /// No description provided for @settingsExportFailedSnack.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка экспорта: {message}'**
  String settingsExportFailedSnack(String message);

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Внешний вид'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get settingsThemeSystem;

  /// No description provided for @settingsStyleTitle.
  ///
  /// In ru, this message translates to:
  /// **'Стиль'**
  String get settingsStyleTitle;

  /// No description provided for @settingsStyleColorful.
  ///
  /// In ru, this message translates to:
  /// **'Цветной'**
  String get settingsStyleColorful;

  /// No description provided for @settingsStyleMonochrome.
  ///
  /// In ru, this message translates to:
  /// **'Монохром'**
  String get settingsStyleMonochrome;

  /// No description provided for @settingsStyleAmoled.
  ///
  /// In ru, this message translates to:
  /// **'AMOLED'**
  String get settingsStyleAmoled;

  /// No description provided for @settingsAccentHintColorful.
  ///
  /// In ru, this message translates to:
  /// **'Из этого цвета строится вся палитра приложения'**
  String get settingsAccentHintColorful;

  /// No description provided for @settingsAccentHintMonochrome.
  ///
  /// In ru, this message translates to:
  /// **'В монохроме акцент подсвечивает только главное: кнопки, прогресс, выбранное'**
  String get settingsAccentHintMonochrome;

  /// No description provided for @settingsSystemColorsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Цвета системы'**
  String get settingsSystemColorsTitle;

  /// No description provided for @settingsSystemColorsHint.
  ///
  /// In ru, this message translates to:
  /// **'Акцент берётся из обоев и темы устройства'**
  String get settingsSystemColorsHint;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In ru, this message translates to:
  /// **'Системный'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSystemHint.
  ///
  /// In ru, this message translates to:
  /// **'«Системный» — язык устройства. Если его нет в приложении, включится английский.'**
  String get settingsLanguageSystemHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
