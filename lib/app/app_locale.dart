import 'dart:ui';

import 'package:quizzerg/l10n/app_localizations.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';

/// Выбор языка интерфейса: настройка пользователя и язык устройства.
abstract final class AppLocale {
  /// Язык для устройств, чьих языков в приложении нет.
  static const fallback = Locale('en');

  /// Языки приложения — те, для которых есть ARB.
  static const List<Locale> supported = AppLocalizations.supportedLocales;

  /// Локаль для `MaterialApp.locale`: `null` — системный язык, его выбирает
  /// [resolve].
  static Locale? of(AppLanguage language) {
    final code = language.languageCode;

    return code == null ? null : Locale(code);
  }

  /// Первый язык из предпочтений устройства, который есть в приложении;
  /// если ни одного нет — английский.
  ///
  /// Сравнивается только код языка: `fr_CA` и `en_GB` получают `fr` и `en`.
  static Locale resolve(List<Locale>? preferred) {
    for (final locale in preferred ?? const <Locale>[]) {
      for (final candidate in supported) {
        if (candidate.languageCode == locale.languageCode) return candidate;
      }
    }

    return fallback;
  }
}
