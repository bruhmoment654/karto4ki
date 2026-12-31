// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navigationMain => 'Accueil';

  @override
  String get navigationProfile => 'Profil';

  @override
  String get tinderTestAppBarTitle => 'Test';

  @override
  String get tinderTestEmptyTitle => 'Aucune carte dans ce test';

  @override
  String get tinderTestEmptySubtitle =>
      'Ajoutez des cartes pour commencer le test';

  @override
  String get tinderTestBackButton => 'Retour';

  @override
  String get tinderTestErrorTitle => 'Impossible de charger le test';

  @override
  String get tinderTestErrorMessage => 'Revenez en arrière et rouvrez le test';

  @override
  String tinderTestProgressLabel(int current, int total) {
    return 'Carte $current sur $total';
  }

  @override
  String get tinderTestTapToShowAnswer => 'Touchez pour retourner';

  @override
  String get tinderTestUnknownBadge => 'JE NE SAIS PAS';

  @override
  String get tinderTestKnownBadge => 'JE SAIS';

  @override
  String get tinderTestUndoTooltip => 'Annuler la dernière réponse';

  @override
  String get tinderTestSwipeUnknownHint => 'Je ne sais pas';

  @override
  String get tinderTestSwipeKnownHint => 'Je sais';

  @override
  String get tinderTestResultsRestartButton => 'Refaire';

  @override
  String get tinderTestResultsDoneButton => 'Terminé';

  @override
  String get tinderTestResultsAppBarTitle => 'Résultat';

  @override
  String tinderTestResultsPercentSemantics(int percent) {
    return 'Résultat $percent %';
  }

  @override
  String get tinderTestResultsTitleGreat => 'Excellent résultat !';

  @override
  String get tinderTestResultsTitleGood => 'Bon travail !';

  @override
  String get tinderTestResultsTitleRetry => 'Peut mieux faire';

  @override
  String tinderTestResultsDeltaUp(int delta) {
    return '+$delta % vs dernière fois';
  }

  @override
  String tinderTestResultsDeltaDown(int delta) {
    return '−$delta % vs dernière fois';
  }

  @override
  String get tinderTestResultsDeltaSame => 'Comme la dernière fois';

  @override
  String get tinderTestResultsFirstAttempt => 'Première tentative';

  @override
  String get tinderTestResultsRecentAttempts => 'Dernières tentatives';

  @override
  String tinderTestResultsAttemptsCount(int shown, int total) {
    return '$shown sur $total';
  }

  @override
  String get tinderTestResultsAttemptNow => 'actuel';

  @override
  String get tinderTestResultsDynamicsPlaceholderTitle =>
      'L\'évolution apparaîtra plus tard';

  @override
  String get tinderTestResultsDynamicsPlaceholderSubtitle =>
      'Refaites le test pour comparer le résultat avec cette tentative';

  @override
  String get tinderTestResultsByQuestion => 'Par question';

  @override
  String get tinderTestResultsFilterAll => 'Tout';

  @override
  String get tinderTestResultsFilterMistakes => 'Erreurs';

  @override
  String get tinderTestResultsAnswerKnow => 'Je sais';

  @override
  String get tinderTestResultsAnswerDontKnow => 'Je ne sais pas';

  @override
  String get tinderTestResultsTrendFirstCorrect => 'Première réussite';

  @override
  String get tinderTestResultsTrendFixed => 'Corrigé';

  @override
  String get tinderTestResultsTrendForgot => 'Oublié';

  @override
  String get tinderTestResultsTrendRepeatedMistake => 'Nouvelle erreur';

  @override
  String get tinderTestResultsTrendStable => 'Stable';

  @override
  String get testsListAppBarTitle => 'Tests';

  @override
  String testsListErrorMessage(String message) {
    return 'Erreur : $message';
  }

  @override
  String get testsListUnknownError => 'Erreur inconnue';

  @override
  String get testsListRetryButton => 'Réessayer';

  @override
  String get testsListEmptyMessage =>
      'Aucun test.\nTouchez + pour créer le premier.';

  @override
  String get testsListDeleteDialogTitle => 'Supprimer le test ?';

  @override
  String testsListDeleteDialogMessage(String title) {
    return 'Voulez-vous vraiment supprimer « $title » ?';
  }

  @override
  String get testsListDeleteDialogCancel => 'Annuler';

  @override
  String get testsListDeleteDialogConfirm => 'Supprimer';

  @override
  String get testsListNewTestNameHint => 'Saisissez le nom du test';

  @override
  String get testsListNewTestDescriptionHint =>
      'Saisissez une description (facultatif)';

  @override
  String get testDetailLoadingTitle => 'Chargement…';

  @override
  String get testDetailEditTooltip => 'Modifier le test';

  @override
  String get testDetailRetryButton => 'Réessayer';

  @override
  String get testDetailErrorTitle => 'Impossible d\'ouvrir le test';

  @override
  String get testDetailErrorDescription =>
      'Réessayez. Si cela ne suffit pas, revenez en arrière et rouvrez le test.';

  @override
  String get testDetailStartButton => 'Lancer le test';

  @override
  String get testDetailCardsSectionTitle => 'Cartes';

  @override
  String get testDetailImportShortButton => 'Import';

  @override
  String get testDetailDeleteCardAction => 'Supprimer la carte';

  @override
  String testDetailCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes',
      many: '$count cartes',
      one: '$count carte',
      zero: 'Aucune carte',
    );
    return '$_temp0';
  }

  @override
  String get testDetailEmptyCardsTitle => 'Aucune carte dans ce test';

  @override
  String get testDetailEmptyCardsMessage =>
      'Une carte, c\'est une question et sa réponse. Ajoutez la première à la main ou importez-en plusieurs depuis un fichier.';

  @override
  String get testDetailEmptyAddCardButton => 'Ajouter une carte';

  @override
  String get testDetailCardDeletedSnack => 'Carte supprimée';

  @override
  String get testDetailSettingsButton => 'Réglages';

  @override
  String get testDetailSwapSides => 'Inverser les faces';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCreate => 'Créer';

  @override
  String get commonUndo => 'Annuler';

  @override
  String get commonReorderDone => 'Enregistrer l\'ordre';

  @override
  String get commonReorderHint => 'Faites glisser pour changer l\'ordre';

  @override
  String get commonReorderHandle => 'Faire glisser';

  @override
  String actionSheetAccuracy(int percent) {
    return 'précision $percent %';
  }

  @override
  String get testDetailNewCardTitle => 'Nouvelle carte';

  @override
  String get testDetailEditCardTitle => 'Modifier la carte';

  @override
  String get testDetailEditTestTitle => 'Modifier le test';

  @override
  String get testDetailCardFrontLabel => 'Question';

  @override
  String get testDetailCardFrontHint => 'Saisissez la question';

  @override
  String get testDetailCardBackLabel => 'Réponse';

  @override
  String get testDetailCardBackHint =>
      'Saisissez la réponse (variantes séparées par |)';

  @override
  String get testDetailTestTitleLabel => 'Titre';

  @override
  String get testDetailTestDescriptionLabel => 'Description';

  @override
  String get testSettingsTitle => 'Réglages du test';

  @override
  String get testSettingsSides => 'Face de la question';

  @override
  String get testSettingsSidesDirect => 'Original';

  @override
  String get testSettingsSidesSwapped => 'Inversé';

  @override
  String get testSettingsSidesChaos => 'Chaos';

  @override
  String get testSettingsSidesDirectSubtitle =>
      'Question et réponse comme sur la carte';

  @override
  String get testSettingsSwapSidesSubtitle =>
      'Inverser la question et la réponse';

  @override
  String get testSettingsSidesChaosSubtitle =>
      'La face est tirée au sort pour chaque question';

  @override
  String get testSettingsAnswerVariant => 'Variante de réponse';

  @override
  String get testSettingsAnswerVariantSubtitle =>
      'Quelle variante de réponse devient la question d\'une carte retournée';

  @override
  String testSettingsAnswerVariantOption(String number) {
    String _temp0 = intl.Intl.selectLogic(number, {
      '1': '1re',
      'other': '${number}e',
    });
    return '$_temp0';
  }

  @override
  String testSettingsAnswerVariantExample(String question) {
    return 'La question sera : $question';
  }

  @override
  String get testSettingsApply => 'Appliquer';

  @override
  String get groupDetailMixup => 'Mélange de questions';

  @override
  String get groupDetailMixupDescription =>
      'Ajoute des questions d\'autres tests du groupe';

  @override
  String get testDetailAddCardFab => 'Ajouter';

  @override
  String get testsListAddTestFab => 'Créer';

  @override
  String get mainQuestionCardFront => 'Question';

  @override
  String get mainQuestionCardBack => 'Réponse';

  @override
  String get csvImportButton => 'Importer un fichier';

  @override
  String get csvImportDialogTitle => 'Importer des cartes d\'un fichier';

  @override
  String get csvImportDialogDescription =>
      'Formats pris en charge : CSV, TXT, TSV\n\nFormat du fichier :\n• 1re colonne — question (mot)\n• 2e colonne — réponse (traduction)\n\nPlusieurs variantes de réponse peuvent être séparées par | ou //';

  @override
  String get csvImportDialogExample =>
      'apple;pomme\ncat;chat | minou\ndog;chien // toutou';

  @override
  String get csvImportDelimiterLabel => 'Séparateur';

  @override
  String get csvImportDelimiterHint => ';';

  @override
  String get csvImportAddFiles => 'Ajouter des fichiers';

  @override
  String get csvImportRemoveFile => 'Retirer le fichier';

  @override
  String get csvImportFilesTitle => 'Fichiers';

  @override
  String get csvImportNoFiles => 'Aucun fichier sélectionné';

  @override
  String get csvImportDialogContinue => 'Importer';

  @override
  String get csvImportDialogCancel => 'Annuler';

  @override
  String get csvImportErrorEmpty =>
      'Le fichier est vide ou ne contient pas de données';

  @override
  String get csvImportErrorFormat =>
      'Format de fichier invalide. Il faut au moins 2 colonnes.';

  @override
  String get csvImportErrorRead => 'Impossible de lire le fichier';

  @override
  String csvImportSuccess(int count, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount fichiers',
      many: '$fileCount fichiers',
      one: '$fileCount fichier',
    );
    return 'Cartes importées : $count depuis $_temp0';
  }

  @override
  String csvImportPartialSuccess(int count, String failedFiles) {
    return 'Cartes importées : $count. Échec du chargement : $failedFiles';
  }

  @override
  String get csvImportCancelled => 'Import annulé';

  @override
  String get testMergeAppBarTitle => 'Fusion de tests';

  @override
  String get testMergeConfirmButton => 'Fusionner';

  @override
  String get testMergeNewTestTitle => 'Nom du nouveau test';

  @override
  String get testMergeSuccessMessage => 'Test créé';

  @override
  String get testMergeSelectHint => 'Sélectionnez les tests à fusionner';

  @override
  String get testActionsDialogTitle => 'Actions';

  @override
  String get testActionMerge => 'Fusionner avec d\'autres';

  @override
  String get profileSettingsTitle => 'Profil';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get profileShaderAnimationTitle => 'Animation du fond';

  @override
  String get profileAccentColorTitle => 'Couleur d\'accent';

  @override
  String get profileAnimationSpeedTitle => 'Vitesse des animations';

  @override
  String profileAnimationDurationLabel(int duration) {
    return '$duration ms';
  }

  @override
  String get profileCardFontSizeTitle => 'Taille du texte des cartes';

  @override
  String profileCardFontSizeLabel(int value) {
    return '$value px';
  }

  @override
  String get questionStatsTitle => 'Statistiques';

  @override
  String get questionStatsEmptyTitle => 'Pas encore de statistiques';

  @override
  String get questionStatsEmptyMessage =>
      'Terminez un test : les statistiques de chaque carte apparaîtront ici.';

  @override
  String get questionStatsEmptyAction => 'Mes groupes';

  @override
  String get questionStatsCorrectLabel => 'Correct';

  @override
  String get questionStatsIncorrectLabel => 'Incorrect';

  @override
  String get questionStatsStreakLabel => 'Série';

  @override
  String get questionStatsAccuracyLabel => 'Précision';

  @override
  String get questionStatsSortByDate => 'Par date';

  @override
  String get questionStatsSortByStreak => 'Par série';

  @override
  String get questionStatsSortByAccuracy => 'Par précision';

  @override
  String get questionStatsSortTitle => 'Tri';

  @override
  String get questionStatsSearchHint => 'Rechercher des cartes';

  @override
  String questionStatsSearchFound(int count) {
    return 'Trouvé : $count';
  }

  @override
  String get questionStatsSearchEmpty => 'Aucun résultat';

  @override
  String questionStatsSearchEmptyMessage(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get questionStatsSearchReset => 'Effacer la recherche';

  @override
  String questionStatsTotalCount(int count) {
    return 'Total : $count';
  }

  @override
  String get profileDashboardTitle => 'Profil';

  @override
  String get profileIdentityName => 'karto4ki';

  @override
  String profileIdentitySubtitle(int groups, int tests) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groupes',
      many: '$groups groupes',
      one: '$groups groupe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      tests,
      locale: localeName,
      other: '$tests tests',
      many: '$tests tests',
      one: '$tests test',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get profileStatsCardTitle => 'Statistiques';

  @override
  String get profileStatsCardMore => 'Détails';

  @override
  String get profileRingAccuracy => 'Précision';

  @override
  String profileAccuracySemantics(int percent) {
    return 'Précision $percent %';
  }

  @override
  String get profileRingMastered => 'Maîtrisé';

  @override
  String get profileRingFlawless => 'Sans faute';

  @override
  String profileStreakDaysSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours de suite',
      many: 'jours de suite',
      one: 'jour de suite',
    );
    return '$_temp0';
  }

  @override
  String profileStreakWeekSemantics(int count) {
    return 'Jours avec un test terminé cette semaine : $count sur 7';
  }

  @override
  String profileStreakBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      many: '$count jours',
      one: '$count jour',
    );
    return 'Meilleure série : $_temp0';
  }

  @override
  String get profileWeekdayMon => 'Lun';

  @override
  String get profileWeekdayTue => 'Mar';

  @override
  String get profileWeekdayWed => 'Mer';

  @override
  String get profileWeekdayThu => 'Jeu';

  @override
  String get profileWeekdayFri => 'Ven';

  @override
  String get profileWeekdaySat => 'Sam';

  @override
  String get profileWeekdaySun => 'Dim';

  @override
  String get profileMetricAnswers => 'total';

  @override
  String get profileMetricCards => 'cartes';

  @override
  String get profileMetricWeak => 'faibles';

  @override
  String get profileMetricActiveDays => 'jours\nactifs';

  @override
  String get profileMetricAvgPerDay => 'par jour';

  @override
  String get profileLoadError => 'Impossible de charger les statistiques';

  @override
  String get profileRetryButton => 'Réessayer';

  @override
  String get groupsListAppBarTitle => 'Groupes';

  @override
  String get groupsListEmptyTitle => 'Pas encore de groupes';

  @override
  String get groupsListEmptyMessage =>
      'Un groupe réunit des tests sur un même thème. Créez le premier pour commencer.';

  @override
  String get groupsListEmptyCreateButton => 'Créer un groupe';

  @override
  String get groupsListAddGroupFab => 'Créer';

  @override
  String get groupsListDeleteDialogCancel => 'Annuler';

  @override
  String get groupsListDeleteDialogConfirm => 'Supprimer';

  @override
  String get groupsListActionRename => 'Renommer';

  @override
  String get groupsListActionSettings => 'Réglages du groupe';

  @override
  String get groupsListActionDelete => 'Supprimer le groupe';

  @override
  String get groupsListReorderButton => 'Réorganiser les groupes';

  @override
  String groupsListDeleteGroupTitle(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get groupsListDeleteGroupBody =>
      'Seul le groupe est supprimé : ses tests restent dans l\'application.';

  @override
  String groupsListTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tests',
      many: 'tests',
      one: 'test',
    );
    return '$count $_temp0';
  }

  @override
  String groupsListErrorMessage(String message) {
    return 'Erreur : $message';
  }

  @override
  String get groupsListUnknownError => 'Erreur inconnue';

  @override
  String get groupsListNewGroupDialogTitle => 'Nouveau groupe';

  @override
  String get groupsListNewGroupNameHint => 'Nom du groupe';

  @override
  String get groupsListNewGroupCancel => 'Annuler';

  @override
  String get groupsListNewGroupCreate => 'Créer';

  @override
  String get groupsListNoTests => 'Aucun test';

  @override
  String get groupsListAddTest => 'Ajouter un test';

  @override
  String get groupsListNotStarted => 'Pas encore commencé';

  @override
  String get progressGreatAccuracy => 'Excellente précision';

  @override
  String progressWeakCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faibles',
      many: 'faibles',
      one: 'faible',
    );
    return '$count $_temp0';
  }

  @override
  String progressNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nouvelles',
      many: 'nouvelles',
      one: 'nouvelle',
    );
    return '$count $_temp0';
  }

  @override
  String progressStudied(String when) {
    return 'révisé $when';
  }

  @override
  String get progressToday => 'aujourd\'hui';

  @override
  String get progressYesterday => 'hier';

  @override
  String progressDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      many: 'jours',
      one: 'jour',
    );
    return 'il y a $count $_temp0';
  }

  @override
  String get groupsListActiveSessionLabel => 'Reprendre le test';

  @override
  String groupsListActiveSessionCards(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'cartes',
      many: 'cartes',
      one: 'carte',
    );
    return '$current sur $total $_temp0';
  }

  @override
  String get groupsListActiveSessionResume => 'Reprendre';

  @override
  String get groupsListActiveSessionDismiss => 'Annuler';

  @override
  String get groupDetailLoadingTitle => 'Chargement…';

  @override
  String get groupDetailAddTestFab => 'Ajouter';

  @override
  String get groupDetailEmptyTitle => 'Aucun test dans ce groupe';

  @override
  String get groupDetailEmptyMessage =>
      'Un test est un ensemble de cartes-questions. Ajoutez des cartes à la main ou importez-les depuis un fichier.';

  @override
  String groupDetailErrorMessage(String message) {
    return 'Erreur : $message';
  }

  @override
  String get groupDetailUnknownError => 'Erreur inconnue';

  @override
  String get groupDetailEditTitleDialogTitle => 'Renommer le groupe';

  @override
  String get groupDetailEditTitleHint => 'Nom du groupe';

  @override
  String get groupDetailEditTitleCancel => 'Annuler';

  @override
  String get groupDetailEditTitleSave => 'Enregistrer';

  @override
  String get groupDetailNewTestDialogTitle => 'Nouveau test';

  @override
  String get groupDetailNewTestNameHint => 'Nom du test';

  @override
  String get groupDetailNewTestDescriptionHint => 'Description (facultatif)';

  @override
  String get groupDetailNewTestCancel => 'Annuler';

  @override
  String get groupDetailNewTestCreate => 'Créer';

  @override
  String get groupDetailTestActionsRemove => 'Retirer du groupe';

  @override
  String get groupDetailAddToGroupTitle => 'Choisissez des groupes';

  @override
  String get groupDetailAddToGroupEmpty => 'Aucun autre groupe';

  @override
  String get groupDetailAddToGroupSave => 'Enregistrer';

  @override
  String get groupDetailAddToGroupCancel => 'Annuler';

  @override
  String get groupDetailTestActionsStart => 'Commencer';

  @override
  String get groupDetailTestActionsRename => 'Renommer';

  @override
  String get groupDetailTestActionsMove => 'Déplacer vers un groupe';

  @override
  String get groupDetailTestActionsImport => 'Importer des cartes';

  @override
  String get groupDetailRenameTestTitle => 'Renommer le test';

  @override
  String get groupDetailRenameTestHint => 'Nom du test';

  @override
  String groupDetailTestRemovedSnack(String title) {
    return '« $title » retiré du groupe';
  }

  @override
  String groupDetailTestRemovedLastGroupSnack(String title) {
    return '« $title » retiré — le test n\'a pas d\'autre groupe';
  }

  @override
  String groupDetailMixupRange(int min, int max) {
    return 'Nombre : $min–$max';
  }

  @override
  String get groupDetailMixupCountLabel => 'Nombre';

  @override
  String get groupDetailMixupAlgorithm => 'Algorithme de mélange';

  @override
  String get groupDetailMixupAlgorithmClassic => 'Classique';

  @override
  String get groupDetailMixupAlgorithmScoring => 'Intelligent';

  @override
  String get groupDetailStreakCoefficients => 'Coefficients de série';

  @override
  String get groupDetailStreakNegativeBonus => 'Bonus erreurs';

  @override
  String get groupDetailStreakPositivePenalty => 'Malus réussites';

  @override
  String get groupDetailStreakReset => 'Rétablir par défaut';

  @override
  String get groupDetailSettingsSheetTitle => 'Mélange';

  @override
  String get groupDetailSettingsButton => 'Réglages du mélange';

  @override
  String get groupDetailReorderAction => 'Réorganiser';

  @override
  String get groupDetailReorderDescription =>
      'Faites glisser les tests dans l\'ordre voulu';

  @override
  String get groupDetailTestsHeader => 'Tests';

  @override
  String get groupDetailMastered => 'maîtrisées';

  @override
  String get groupDetailLearning => 'en cours';

  @override
  String get groupDetailWeak => 'faibles';

  @override
  String get groupDetailNew => 'nouvelles';

  @override
  String get groupDetailTestNotStarted => 'Pas commencé';

  @override
  String get groupDetailTestAddCards => 'Ajouter';

  @override
  String get groupDetailNewTestButton => 'Nouveau test';

  @override
  String groupDetailQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      many: '$count questions',
      one: '$count question',
      zero: 'Aucune question',
    );
    return '$_temp0';
  }

  @override
  String get authTitle => 'Connectez-vous';

  @override
  String get authSubtitle =>
      'Synchronisez groupes, tests et progrès entre vos appareils. Toutes les cartes fonctionnent aussi sans compte.';

  @override
  String get authGoogleButton => 'Se connecter avec Google';

  @override
  String get authContinueAsGuest => 'Continuer sans compte';

  @override
  String get authLegalNote =>
      'En continuant, vous acceptez les conditions d\'utilisation et la politique de confidentialité.';

  @override
  String get authErrorGeneric => 'Échec de la connexion. Réessayez';

  @override
  String get authWelcomeSnack => 'Vos tests locaux ont été ajoutés au compte';

  @override
  String get profileSignInTitle => 'Connectez-vous';

  @override
  String get profileSignInSubtitle => 'Pour synchroniser vos progrès';

  @override
  String get profileSignOutRow => 'Déconnexion';

  @override
  String get profileSignOutDialogTitle => 'Se déconnecter ?';

  @override
  String get profileSignOutDialogMessage =>
      'Les cartes locales restent sur l\'appareil, la synchronisation s\'arrêtera.';

  @override
  String get profileSignOutDialogConfirm => 'Déconnexion';

  @override
  String get syncTitleSynced => 'Synchronisé';

  @override
  String get syncTitleSyncing => 'Synchronisation…';

  @override
  String get syncTitleNotSynced => 'Non synchronisé';

  @override
  String get syncTitleOffline => 'Hors ligne';

  @override
  String get syncTitleExpired => 'Session expirée';

  @override
  String get syncTitleFailed => 'Échec de la synchronisation';

  @override
  String syncSubtitleSyncedRelative(String time) {
    return 'Dernière fois — $time';
  }

  @override
  String get syncSubtitleNever => 'Pas encore synchronisé';

  @override
  String syncSubtitleSyncingCounted(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$doneString modifications chargées sur $totalString';
  }

  @override
  String get syncSubtitleSyncingPlain =>
      'Envoi des modifications et récupération des nouveautés';

  @override
  String syncSubtitlePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications en attente d\'envoi',
      many: '$count modifications en attente d\'envoi',
      one: '$count modification en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String get syncSubtitleOffline =>
      'Les modifications partiront au retour du réseau';

  @override
  String get syncSubtitleExpired =>
      'Reconnectez-vous pour reprendre la synchronisation';

  @override
  String get syncSubtitleFailed =>
      'Les modifications sont sur l\'appareil, réessayez';

  @override
  String get syncDialogBodySynced =>
      'Toutes les cartes, les groupes et les progrès sont enregistrés sur le serveur.';

  @override
  String get syncDialogBodySyncing =>
      'Envoi de vos modifications et récupération des cartes récentes depuis le serveur.';

  @override
  String syncDialogBodyNotSynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modifications ne sont que sur cet appareil : vos autres appareils ne les verront pas.',
      many:
          '$count modifications ne sont que sur cet appareil : vos autres appareils ne les verront pas.',
      one:
          '$count modification n\'est que sur cet appareil : vos autres appareils ne la verront pas.',
    );
    return '$_temp0';
  }

  @override
  String get syncDialogBodyOffline =>
      'Pas de connexion. L\'application fonctionne hors ligne : les modifications restent sur l\'appareil et partiront automatiquement.';

  @override
  String get syncDialogBodyExpired =>
      'La session a expiré, la synchronisation est donc arrêtée. Les cartes et les progrès sont enregistrés sur l\'appareil.';

  @override
  String get syncDialogBodyFailed =>
      'La synchronisation a échoué. Les cartes et les progrès sont enregistrés sur l\'appareil.';

  @override
  String get syncDialogLastSyncLabel => 'Dernière synchronisation';

  @override
  String syncDialogLastSyncApprox(String time) {
    return 'Environ $time';
  }

  @override
  String get syncDialogClose => 'Fermer';

  @override
  String get syncActionSync => 'Synchroniser';

  @override
  String get syncActionRetry => 'Réessayer';

  @override
  String get syncActionSignIn => 'Connexion';

  @override
  String get syncTimeJustNow => 'à l\'instant';

  @override
  String syncTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      many: 'il y a $count minutes',
      one: 'il y a $count minute',
    );
    return '$_temp0';
  }

  @override
  String syncTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      many: 'il y a $count heures',
      one: 'il y a $count heure',
    );
    return '$_temp0';
  }

  @override
  String syncTimeToday(String time) {
    return 'aujourd\'hui à $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'hier à $time';
  }

  @override
  String syncTimeAtDate(String date, String time) {
    return '$date à $time';
  }

  @override
  String get syncReauthTitle => 'Reconnexion requise';

  @override
  String get syncReauthBody =>
      'La session a expiré. Les cartes et les progrès sont enregistrés sur l\'appareil : tout sera envoyé au serveur après la connexion.';

  @override
  String get syncReauthLater => 'Plus tard';

  @override
  String get syncReauthSignIn => 'Connexion';

  @override
  String get groupsListTitle => 'Mes groupes';

  @override
  String get syncSubtitleSyncedNoTime => 'Tout est sur le serveur';

  @override
  String get settingsHistoryTitle => 'Historique des tentatives';

  @override
  String get settingsHistoryDescription =>
      'Tentatives de tests pour les graphiques et l\'évolution sur l\'écran de résultat';

  @override
  String settingsHistoryUsage(String size) {
    return 'Occupe $size';
  }

  @override
  String settingsHistoryUsageEstimate(String size) {
    return 'Occupe ≈ $size';
  }

  @override
  String get settingsHistoryUsageUnknown => 'Taille inconnue';

  @override
  String get settingsHistoryEmpty => 'Vide';

  @override
  String get settingsHistoryClear => 'Effacer';

  @override
  String get settingsHistoryClearDialogTitle =>
      'Effacer l\'historique des tentatives ?';

  @override
  String get settingsHistoryClearDialogMessage =>
      'Les graphiques et l\'évolution par question repartiront de zéro. Les statistiques, les tests et les cartes seront conservés.';

  @override
  String get settingsHistoryClearDialogConfirm => 'Effacer';

  @override
  String get settingsHistoryClearedSnack => 'Historique effacé';

  @override
  String get settingsHistoryClearFailedSnack =>
      'Impossible d\'effacer l\'historique';

  @override
  String settingsHistorySizeBytes(String size) {
    return '$size o';
  }

  @override
  String settingsHistorySizeKilobytes(String size) {
    return '$size Ko';
  }

  @override
  String settingsHistorySizeMegabytes(String size) {
    return '$size Mo';
  }

  @override
  String get settingsCardsTitle => 'Cartes';

  @override
  String get settingsExportTitle => 'Export des statistiques';

  @override
  String get settingsExportDescription =>
      'Enregistre deux fichiers CSV : question_stats et cards. Le fichier stats contient les compteurs de réponses et les composantes du score avec les poids actuels.';

  @override
  String get settingsExportButton => 'Exporter en CSV';

  @override
  String get settingsExportDialogTitle =>
      'Choisissez un dossier pour l\'export des statistiques';

  @override
  String settingsExportSuccessSnack(
    int questionCount,
    int cardCount,
    String statsFilePath,
    String cardsFilePath,
  ) {
    return 'Export : $questionCount questions, $cardCount cartes\n$statsFilePath\n$cardsFilePath';
  }

  @override
  String get settingsExportCancelledSnack => 'Export annulé';

  @override
  String get settingsExportEmptySnack => 'Aucune donnée à exporter';

  @override
  String settingsExportFailedSnack(String message) {
    return 'Échec de l\'export : $message';
  }

  @override
  String get settingsAppearanceTitle => 'Apparence';

  @override
  String get settingsThemeTitle => 'Thème';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsStyleTitle => 'Style';

  @override
  String get settingsStyleColorful => 'Coloré';

  @override
  String get settingsStyleMonochrome => 'Monochrome';

  @override
  String get settingsStyleAmoled => 'AMOLED';

  @override
  String get settingsAccentHintColorful =>
      'Toute la palette de l\'application est construite à partir de cette couleur';

  @override
  String get settingsAccentHintMonochrome =>
      'En monochrome, l\'accent ne souligne que l\'essentiel : boutons, progression, sélection';

  @override
  String get settingsSystemColorsTitle => 'Couleurs du système';

  @override
  String get settingsSystemColorsHint =>
      'L\'accent suit le fond d\'écran et le thème de l\'appareil';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageSystem => 'Système';

  @override
  String get settingsLanguageSystemHint =>
      '« Système » suit la langue de l\'appareil. Si l\'application ne la propose pas, l\'anglais est utilisé.';
}
