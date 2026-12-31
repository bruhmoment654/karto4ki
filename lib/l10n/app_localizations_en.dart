// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'All We Need';

  @override
  String get somethingWentWrong => 'Что-то пошло не так';

  @override
  String get formatError => 'Неправильный формат фотографии';

  @override
  String get loadingWidgetSubtitle => 'Идет загрузка';

  @override
  String get positiveResponse => 'Да';

  @override
  String get navigationMain => 'Главная';

  @override
  String get navigationCatalog => 'Каталог';

  @override
  String get navigationCart => 'Корзина';

  @override
  String get navigationWishlist => 'Вишлист';

  @override
  String get navigationProfile => 'Профиль';

  @override
  String get productIsComingSoon => 'Скоро в продаже';

  @override
  String get productInStock => 'Снова в наличии';

  @override
  String get productIsOnlyShops => 'Только в магазинах';

  @override
  String get authEnterCode => 'Введите код из СМС';

  @override
  String get tinderTestAppBarTitle => 'Test';

  @override
  String get tinderTestEmptyTitle => 'No cards in this test';

  @override
  String get tinderTestEmptySubtitle => 'Add cards to start the test';

  @override
  String get tinderTestBackButton => 'Back';

  @override
  String get tinderTestErrorTitle => 'Couldn\'t load the test';

  @override
  String get tinderTestErrorMessage => 'Go back and open the test again';

  @override
  String tinderTestProgressLabel(int current, int total) {
    return 'Card $current of $total';
  }

  @override
  String get tinderTestTapToShowAnswer => 'Tap to flip';

  @override
  String get tinderTestUnknownBadge => 'DON\'T KNOW';

  @override
  String get tinderTestKnownBadge => 'KNOW';

  @override
  String get tinderTestUndoTooltip => 'Undo last answer';

  @override
  String get tinderTestSwipeUnknownHint => 'Don\'t know';

  @override
  String get tinderTestSwipeKnownHint => 'Know';

  @override
  String get tinderTestResultsRestartButton => 'Repeat';

  @override
  String get tinderTestResultsDoneButton => 'Done';

  @override
  String get tinderTestResultsAppBarTitle => 'Result';

  @override
  String tinderTestResultsPercentSemantics(int percent) {
    return 'Result $percent%';
  }

  @override
  String get tinderTestResultsTitleGreat => 'Great result!';

  @override
  String get tinderTestResultsTitleGood => 'Good job!';

  @override
  String get tinderTestResultsTitleRetry => 'Room for improvement';

  @override
  String tinderTestResultsDeltaUp(int delta) {
    return '+$delta% vs last time';
  }

  @override
  String tinderTestResultsDeltaDown(int delta) {
    return '−$delta% vs last time';
  }

  @override
  String get tinderTestResultsDeltaSame => 'Same as last time';

  @override
  String get tinderTestResultsFirstAttempt => 'First attempt';

  @override
  String get tinderTestResultsRecentAttempts => 'Recent attempts';

  @override
  String tinderTestResultsAttemptsCount(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get tinderTestResultsAttemptNow => 'now';

  @override
  String get tinderTestResultsDynamicsPlaceholderTitle =>
      'Progress will appear later';

  @override
  String get tinderTestResultsDynamicsPlaceholderSubtitle =>
      'Take the test again to compare the result with this attempt';

  @override
  String get tinderTestResultsByQuestion => 'By question';

  @override
  String get tinderTestResultsFilterAll => 'All';

  @override
  String get tinderTestResultsFilterMistakes => 'Mistakes';

  @override
  String get tinderTestResultsAnswerKnow => 'Know';

  @override
  String get tinderTestResultsAnswerDontKnow => 'Don\'t know';

  @override
  String get tinderTestResultsTrendFirstCorrect => 'First correct';

  @override
  String get tinderTestResultsTrendFixed => 'Fixed';

  @override
  String get tinderTestResultsTrendForgot => 'Forgotten';

  @override
  String get tinderTestResultsTrendRepeatedMistake => 'Wrong again';

  @override
  String get tinderTestResultsTrendStable => 'Stable';

  @override
  String get testsListAppBarTitle => 'Tests';

  @override
  String testsListErrorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get testsListUnknownError => 'Unknown error';

  @override
  String get testsListRetryButton => 'Retry';

  @override
  String get testsListEmptyMessage =>
      'No tests.\nTap + to create the first test.';

  @override
  String get testsListDeleteDialogTitle => 'Delete test?';

  @override
  String testsListDeleteDialogMessage(String title) {
    return 'Are you sure you want to delete \"$title\"?';
  }

  @override
  String get testsListDeleteDialogCancel => 'Cancel';

  @override
  String get testsListDeleteDialogConfirm => 'Delete';

  @override
  String get testDetailLoadingTitle => 'Loading...';

  @override
  String get testDetailEditTooltip => 'Edit test';

  @override
  String get testDetailRetryButton => 'Retry';

  @override
  String get testDetailErrorTitle => 'Couldn\'t open the test';

  @override
  String get testDetailErrorDescription =>
      'Try again. If that doesn\'t help, go back and open the test again.';

  @override
  String get testDetailStartButton => 'Start test';

  @override
  String get testDetailCardsSectionTitle => 'Cards';

  @override
  String get testDetailImportShortButton => 'Import';

  @override
  String get testDetailDeleteCardAction => 'Delete card';

  @override
  String testDetailCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '$count card',
      zero: 'No cards',
    );
    return '$_temp0';
  }

  @override
  String get testDetailEmptyCardsTitle => 'No cards in this test';

  @override
  String get testDetailEmptyCardsMessage =>
      'A card is a question and its answer. Add the first one by hand or load several at once from a file.';

  @override
  String get testDetailEmptyAddCardButton => 'Add a card';

  @override
  String get testDetailCardDeletedSnack => 'Card deleted';

  @override
  String get testDetailSettingsButton => 'Settings';

  @override
  String get testDetailSwapSides => 'Swap sides';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonReorderDone => 'Save order';

  @override
  String get commonReorderHint => 'Drag to change the order';

  @override
  String get commonReorderHandle => 'Drag to reorder';

  @override
  String actionSheetAccuracy(int percent) {
    return 'accuracy $percent%';
  }

  @override
  String get testDetailNewCardTitle => 'New card';

  @override
  String get testDetailEditCardTitle => 'Edit card';

  @override
  String get testDetailEditTestTitle => 'Edit test';

  @override
  String get testDetailCardFrontLabel => 'Question';

  @override
  String get testDetailCardFrontHint => 'Enter question';

  @override
  String get testDetailCardBackLabel => 'Answer';

  @override
  String get testDetailCardBackHint => 'Enter answer (variants separated by |)';

  @override
  String get testDetailTestTitleLabel => 'Title';

  @override
  String get testDetailTestDescriptionLabel => 'Description';

  @override
  String get testSettingsTitle => 'Test settings';

  @override
  String get testSettingsSides => 'Question side';

  @override
  String get testSettingsSidesDirect => 'Original';

  @override
  String get testSettingsSidesSwapped => 'Inverted';

  @override
  String get testSettingsSidesChaos => 'Chaos';

  @override
  String get testSettingsSidesDirectSubtitle =>
      'Question and answer as on the card';

  @override
  String get testSettingsSwapSidesSubtitle => 'Swap question and answer';

  @override
  String get testSettingsSidesChaosSubtitle =>
      'The side is picked at random for every question';

  @override
  String get testSettingsAnswerVariant => 'Answer variant';

  @override
  String get testSettingsAnswerVariantSubtitle =>
      'Which answer variant becomes the question on a flipped card';

  @override
  String testSettingsAnswerVariantOption(String number) {
    String _temp0 = intl.Intl.selectLogic(number, {
      '1': '1st',
      '2': '2nd',
      '3': '3rd',
      'other': '${number}th',
    });
    return '$_temp0';
  }

  @override
  String testSettingsAnswerVariantExample(String question) {
    return 'The question will be: $question';
  }

  @override
  String get testSettingsApply => 'Apply';

  @override
  String get groupDetailMixup => 'Question mixup';

  @override
  String get groupDetailMixupDescription =>
      'Adds questions from other tests in the group';

  @override
  String get testDetailAddCardFab => 'Add';

  @override
  String get testsListAddTestFab => 'Create';

  @override
  String get mainQuestionCardFront => 'Question';

  @override
  String get mainQuestionCardBack => 'Answer';

  @override
  String get csvImportButton => 'Import from file';

  @override
  String get csvImportDialogTitle => 'Import cards from file';

  @override
  String get csvImportDialogDescription =>
      'Supported formats: CSV, TXT, TSV\n\nFile format:\n• 1st column — question (word)\n• 2nd column — answer (translation)\n\nMultiple answer variants can be separated with | or //';

  @override
  String get csvImportDialogExample =>
      'apple;яблоко\ncat;кот | кошка\ndog;собака // пёс';

  @override
  String get csvImportDelimiterLabel => 'Delimiter';

  @override
  String get csvImportDelimiterHint => ';';

  @override
  String get csvImportAddFiles => 'Add files';

  @override
  String get csvImportRemoveFile => 'Remove file';

  @override
  String get csvImportFilesTitle => 'Files';

  @override
  String get csvImportNoFiles => 'No files selected';

  @override
  String get csvImportDialogContinue => 'Import';

  @override
  String get csvImportDialogCancel => 'Cancel';

  @override
  String get csvImportErrorEmpty => 'File is empty or contains no data';

  @override
  String get csvImportErrorFormat =>
      'Invalid file format. Minimum 2 columns required.';

  @override
  String get csvImportErrorRead => 'Could not read file';

  @override
  String csvImportSuccess(int count, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount files',
      one: '$fileCount file',
    );
    return 'Imported cards: $count from $_temp0';
  }

  @override
  String csvImportPartialSuccess(int count, String failedFiles) {
    return 'Imported cards: $count. Failed to load: $failedFiles';
  }

  @override
  String get csvImportCancelled => 'Import cancelled';

  @override
  String get testMergeAppBarTitle => 'Merge tests';

  @override
  String get testMergeConfirmButton => 'Merge';

  @override
  String get testMergeNewTestTitle => 'New test name';

  @override
  String get testMergeSuccessMessage => 'Test created successfully';

  @override
  String get testMergeSelectHint => 'Select tests to merge';

  @override
  String get testActionsDialogTitle => 'Actions';

  @override
  String get testActionMerge => 'Merge with others';

  @override
  String get profileSettingsTitle => 'Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profileShaderAnimationTitle => 'Background animation';

  @override
  String get profileAccentColorTitle => 'Accent color';

  @override
  String get profileAnimationSpeedTitle => 'Animation speed';

  @override
  String profileAnimationDurationLabel(int duration) {
    return '$duration ms';
  }

  @override
  String get profileCardFontSizeTitle => 'Card font size';

  @override
  String profileCardFontSizeLabel(int value) {
    return '$value px';
  }

  @override
  String get questionStatsTitle => 'Statistics';

  @override
  String get questionStatsEmptyTitle => 'No statistics yet';

  @override
  String get questionStatsEmptyMessage =>
      'Complete a test and statistics for every card will appear here.';

  @override
  String get questionStatsEmptyAction => 'Go to groups';

  @override
  String get questionStatsCorrectLabel => 'Correct';

  @override
  String get questionStatsIncorrectLabel => 'Incorrect';

  @override
  String get questionStatsStreakLabel => 'Streak';

  @override
  String get questionStatsAccuracyLabel => 'Accuracy';

  @override
  String get questionStatsSortByDate => 'By date';

  @override
  String get questionStatsSortByStreak => 'By streak';

  @override
  String get questionStatsSortByAccuracy => 'By accuracy';

  @override
  String get questionStatsSortTitle => 'Sort';

  @override
  String get questionStatsSearchHint => 'Search cards';

  @override
  String questionStatsSearchFound(int count) {
    return 'Found: $count';
  }

  @override
  String get questionStatsSearchEmpty => 'Nothing found';

  @override
  String questionStatsSearchEmptyMessage(String query) {
    return 'No matches for “$query”';
  }

  @override
  String get questionStatsSearchReset => 'Reset search';

  @override
  String questionStatsTotalCount(int count) {
    return 'Total: $count';
  }

  @override
  String get profileDashboardTitle => 'Profile';

  @override
  String get profileIdentityName => 'karto4ki';

  @override
  String profileIdentitySubtitle(int groups, int tests) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '$groups group',
    );
    String _temp1 = intl.Intl.pluralLogic(
      tests,
      locale: localeName,
      other: '$tests tests',
      one: '$tests test',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get profileStatsCardTitle => 'Statistics';

  @override
  String get profileStatsCardMore => 'More';

  @override
  String get profileRingAccuracy => 'Accuracy';

  @override
  String profileAccuracySemantics(int percent) {
    return 'Accuracy $percent%';
  }

  @override
  String get profileRingMastered => 'Mastered';

  @override
  String get profileRingFlawless => 'Flawless';

  @override
  String profileStreakDaysSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'day streak',
      one: 'day streak',
    );
    return '$_temp0';
  }

  @override
  String profileStreakWeekSemantics(int count) {
    return 'Days with a completed test this week: $count of 7';
  }

  @override
  String profileStreakBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return 'Best streak: $_temp0';
  }

  @override
  String get profileWeekdayMon => 'Mon';

  @override
  String get profileWeekdayTue => 'Tue';

  @override
  String get profileWeekdayWed => 'Wed';

  @override
  String get profileWeekdayThu => 'Thu';

  @override
  String get profileWeekdayFri => 'Fri';

  @override
  String get profileWeekdaySat => 'Sat';

  @override
  String get profileWeekdaySun => 'Sun';

  @override
  String get profileMetricAnswers => 'total';

  @override
  String get profileMetricCards => 'cards';

  @override
  String get profileMetricWeak => 'weak';

  @override
  String get profileMetricActiveDays => 'active\ndays';

  @override
  String get profileMetricAvgPerDay => 'per day';

  @override
  String get profileLoadError => 'Failed to load statistics';

  @override
  String get profileRetryButton => 'Retry';

  @override
  String get groupsListAppBarTitle => 'Groups';

  @override
  String get groupsListEmptyTitle => 'No groups yet';

  @override
  String get groupsListEmptyMessage =>
      'A group brings together tests on one topic. Create the first one to get started.';

  @override
  String get groupsListEmptyCreateButton => 'Create a group';

  @override
  String get groupsListAddGroupFab => 'Create';

  @override
  String get groupsListDeleteDialogCancel => 'Cancel';

  @override
  String get groupsListDeleteDialogConfirm => 'Delete';

  @override
  String get groupsListActionRename => 'Rename';

  @override
  String get groupsListActionSettings => 'Group settings';

  @override
  String get groupsListActionDelete => 'Delete group';

  @override
  String get groupsListReorderButton => 'Reorder groups';

  @override
  String groupsListDeleteGroupTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get groupsListDeleteGroupBody =>
      'Only the group is deleted — its tests stay in the app.';

  @override
  String groupsListTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tests',
      one: 'test',
    );
    return '$count $_temp0';
  }

  @override
  String groupsListErrorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get groupsListUnknownError => 'Unknown error';

  @override
  String get groupsListNewGroupDialogTitle => 'New group';

  @override
  String get groupsListNewGroupNameHint => 'Group name';

  @override
  String get groupsListNewGroupCancel => 'Cancel';

  @override
  String get groupsListNewGroupCreate => 'Create';

  @override
  String get groupsListNoTests => 'No tests';

  @override
  String get groupsListAddTest => 'Add a test';

  @override
  String get groupsListNotStarted => 'Not started yet';

  @override
  String get progressGreatAccuracy => 'Great accuracy';

  @override
  String progressWeakCount(int count) {
    return '$count weak';
  }

  @override
  String progressNewCount(int count) {
    return '$count new';
  }

  @override
  String progressStudied(String when) {
    return 'studied $when';
  }

  @override
  String get progressToday => 'today';

  @override
  String get progressYesterday => 'yesterday';

  @override
  String progressDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$count $_temp0 ago';
  }

  @override
  String get groupsListActiveSessionLabel => 'Continue test';

  @override
  String groupsListActiveSessionCards(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'cards',
      one: 'card',
    );
    return '$current of $total $_temp0';
  }

  @override
  String get groupsListActiveSessionResume => 'Continue';

  @override
  String get groupsListActiveSessionDismiss => 'Dismiss';

  @override
  String get groupDetailLoadingTitle => 'Loading...';

  @override
  String get groupDetailAddTestFab => 'Add';

  @override
  String get groupDetailEmptyTitle => 'No tests in this group';

  @override
  String get groupDetailEmptyMessage =>
      'A test is a set of question cards. Add cards by hand or load them from a file.';

  @override
  String groupDetailErrorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get groupDetailUnknownError => 'Unknown error';

  @override
  String get groupDetailEditTitleDialogTitle => 'Rename group';

  @override
  String get groupDetailEditTitleHint => 'Group name';

  @override
  String get groupDetailEditTitleCancel => 'Cancel';

  @override
  String get groupDetailEditTitleSave => 'Save';

  @override
  String get groupDetailNewTestDialogTitle => 'New test';

  @override
  String get groupDetailNewTestNameHint => 'Test name';

  @override
  String get groupDetailNewTestDescriptionHint => 'Description (optional)';

  @override
  String get groupDetailNewTestCancel => 'Cancel';

  @override
  String get groupDetailNewTestCreate => 'Create';

  @override
  String get groupDetailTestActionsRemove => 'Remove from group';

  @override
  String get groupDetailAddToGroupTitle => 'Select groups';

  @override
  String get groupDetailAddToGroupEmpty => 'No other groups';

  @override
  String get groupDetailAddToGroupSave => 'Save';

  @override
  String get groupDetailAddToGroupCancel => 'Cancel';

  @override
  String get groupDetailTestActionsStart => 'Start';

  @override
  String get groupDetailTestActionsRename => 'Rename';

  @override
  String get groupDetailTestActionsMove => 'Move to group';

  @override
  String get groupDetailTestActionsImport => 'Import cards';

  @override
  String get groupDetailRenameTestTitle => 'Rename test';

  @override
  String get groupDetailRenameTestHint => 'Test title';

  @override
  String groupDetailTestRemovedSnack(String title) {
    return '“$title” removed from the group';
  }

  @override
  String groupDetailTestRemovedLastGroupSnack(String title) {
    return '“$title” removed — the test has no other groups';
  }

  @override
  String groupDetailMixupRange(int min, int max) {
    return 'Count: $min–$max';
  }

  @override
  String get groupDetailMixupCountLabel => 'Count';

  @override
  String get groupDetailMixupAlgorithm => 'Mixup algorithm';

  @override
  String get groupDetailMixupAlgorithmClassic => 'Classic';

  @override
  String get groupDetailMixupAlgorithmScoring => 'Smart';

  @override
  String get groupDetailStreakCoefficients => 'Streak coefficients';

  @override
  String get groupDetailStreakNegativeBonus => 'Errors bonus';

  @override
  String get groupDetailStreakPositivePenalty => 'Correct penalty';

  @override
  String get groupDetailStreakReset => 'Reset to defaults';

  @override
  String get groupDetailSettingsSheetTitle => 'Mixing';

  @override
  String get groupDetailSettingsButton => 'Mixing settings';

  @override
  String get groupDetailReorderAction => 'Arrange order';

  @override
  String get groupDetailReorderDescription =>
      'Drag tests into the order you want';

  @override
  String get groupDetailTestsHeader => 'Tests';

  @override
  String get groupDetailMastered => 'Mastered';

  @override
  String get groupDetailLearning => 'Learning';

  @override
  String get groupDetailWeak => 'Weak';

  @override
  String get groupDetailNew => 'New';

  @override
  String get groupDetailTestNotStarted => 'Not started';

  @override
  String get groupDetailTestAddCards => 'Add';

  @override
  String get groupDetailNewTestButton => 'New test';

  @override
  String groupDetailQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '$count question',
      zero: 'No questions',
    );
    return '$_temp0';
  }

  @override
  String get authTitle => 'Sign in';

  @override
  String get authSubtitle =>
      'Sync groups, tests and progress across devices. All cards keep working without signing in.';

  @override
  String get authGoogleButton => 'Sign in with Google';

  @override
  String get authContinueAsGuest => 'Continue without signing in';

  @override
  String get authLegalNote =>
      'By continuing you accept the terms of use and the privacy policy.';

  @override
  String get authErrorGeneric => 'Sign-in failed. Please try again';

  @override
  String get authWelcomeSnack => 'Your local tests were added to the account';

  @override
  String get profileSignInTitle => 'Sign in';

  @override
  String get profileSignInSubtitle => 'To sync your progress';

  @override
  String get profileSignOutRow => 'Sign out';

  @override
  String get profileSignOutDialogTitle => 'Sign out?';

  @override
  String get profileSignOutDialogMessage =>
      'Local cards stay on the device, syncing will stop.';

  @override
  String get profileSignOutDialogConfirm => 'Sign out';

  @override
  String get syncTitleSynced => 'Synced';

  @override
  String get syncTitleSyncing => 'Syncing…';

  @override
  String get syncTitleNotSynced => 'Not synced';

  @override
  String get syncTitleOffline => 'Offline';

  @override
  String get syncTitleExpired => 'Session expired';

  @override
  String get syncTitleFailed => 'Sync failed';

  @override
  String syncSubtitleSyncedRelative(String time) {
    return 'Last time — $time';
  }

  @override
  String get syncSubtitleNever => 'Not synced yet';

  @override
  String syncSubtitleSyncingCounted(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Loaded $doneString of $totalString changes';
  }

  @override
  String get syncSubtitleSyncingPlain =>
      'Sending changes and fetching new ones';

  @override
  String syncSubtitlePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to be sent',
      one: '$count change waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String get syncSubtitleOffline =>
      'Changes will be sent once you are back online';

  @override
  String get syncSubtitleExpired => 'Sign in again to resume syncing';

  @override
  String get syncSubtitleFailed =>
      'Changes are stored on the device, try again';

  @override
  String get syncDialogBodySynced =>
      'All cards, groups and progress are stored on the server.';

  @override
  String get syncDialogBodySyncing =>
      'Sending your changes and fetching fresh cards from the server.';

  @override
  String syncDialogBodyNotSynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes are only on this device: your other devices will not see them.',
      one:
          '$count change is only on this device: your other devices will not see it.',
    );
    return '$_temp0';
  }

  @override
  String get syncDialogBodyOffline =>
      'No connection. The app works offline, changes are stored on the device and will be sent automatically.';

  @override
  String get syncDialogBodyExpired =>
      'The session has expired, so syncing stopped. Cards and progress are stored on the device.';

  @override
  String get syncDialogBodyFailed =>
      'Sync failed. Cards and progress are stored on the device.';

  @override
  String get syncDialogLastSyncLabel => 'Last sync';

  @override
  String syncDialogLastSyncApprox(String time) {
    return 'About $time';
  }

  @override
  String get syncDialogClose => 'Close';

  @override
  String get syncActionSync => 'Sync';

  @override
  String get syncActionRetry => 'Retry';

  @override
  String get syncActionSignIn => 'Sign in';

  @override
  String get syncTimeJustNow => 'just now';

  @override
  String syncTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '$count minute ago',
    );
    return '$_temp0';
  }

  @override
  String syncTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '$count hour ago',
    );
    return '$_temp0';
  }

  @override
  String syncTimeToday(String time) {
    return 'today at $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'yesterday at $time';
  }

  @override
  String syncTimeAtDate(String date, String time) {
    return '$date at $time';
  }

  @override
  String get syncReauthTitle => 'Sign in again';

  @override
  String get syncReauthBody =>
      'The session has expired. Cards and progress are stored on the device — everything will be uploaded after you sign in.';

  @override
  String get syncReauthLater => 'Later';

  @override
  String get syncReauthSignIn => 'Sign in';

  @override
  String get groupsListTitle => 'My groups';

  @override
  String get syncSubtitleSyncedNoTime => 'All changes are on the server';

  @override
  String get settingsHistoryTitle => 'Test history';

  @override
  String get settingsHistoryDescription =>
      'Test attempts behind the charts and progress on the results screen';

  @override
  String settingsHistoryUsage(String size) {
    return 'Takes up $size';
  }

  @override
  String settingsHistoryUsageEstimate(String size) {
    return 'Takes up ≈ $size';
  }

  @override
  String get settingsHistoryUsageUnknown => 'Size unknown';

  @override
  String get settingsHistoryEmpty => 'Empty';

  @override
  String get settingsHistoryClear => 'Clear';

  @override
  String get settingsHistoryClearDialogTitle => 'Clear test history?';

  @override
  String get settingsHistoryClearDialogMessage =>
      'Charts and per-question progress will start over. Statistics, tests and cards will stay.';

  @override
  String get settingsHistoryClearDialogConfirm => 'Clear';

  @override
  String get settingsHistoryClearedSnack => 'History cleared';

  @override
  String get settingsHistoryClearFailedSnack => 'Couldn\'t clear history';

  @override
  String settingsHistorySizeBytes(String size) {
    return '$size B';
  }

  @override
  String settingsHistorySizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String settingsHistorySizeMegabytes(String size) {
    return '$size MB';
  }

  @override
  String get settingsCardsTitle => 'Cards';

  @override
  String get settingsExportTitle => 'Statistics export';

  @override
  String get settingsExportDescription =>
      'Saves two CSV files: question_stats and cards. The stats file has answer counters and score components under the current weights.';

  @override
  String get settingsExportButton => 'Export to CSV';

  @override
  String settingsExportSuccessSnack(
    int questionCount,
    int cardCount,
    String statsFilePath,
    String cardsFilePath,
  ) {
    return 'Exported: $questionCount questions, $cardCount cards\n$statsFilePath\n$cardsFilePath';
  }

  @override
  String get settingsExportCancelledSnack => 'Export cancelled';

  @override
  String get settingsExportEmptySnack => 'No data to export';

  @override
  String settingsExportFailedSnack(String message) {
    return 'Export failed: $message';
  }

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsStyleTitle => 'Style';

  @override
  String get settingsStyleColorful => 'Colorful';

  @override
  String get settingsStyleMonochrome => 'Monochrome';

  @override
  String get settingsStyleAmoled => 'AMOLED';

  @override
  String get settingsAccentHintColorful =>
      'The whole app palette is built from this color';

  @override
  String get settingsAccentHintMonochrome =>
      'In monochrome the accent highlights only the essentials: buttons, progress, selection';

  @override
  String get settingsSystemColorsTitle => 'System colors';

  @override
  String get settingsSystemColorsHint =>
      'The accent follows your device wallpaper and theme';
}
