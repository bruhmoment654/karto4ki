import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/app/app_locale.dart';
import 'package:quizzerg/l10n/app_localizations.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';

void main() {
  group('язык устройства', () {
    const cases = <(List<Locale>?, String)>[
      ([Locale('ru', 'RU')], 'ru'),
      ([Locale('en', 'GB')], 'en'),
      ([Locale('fr', 'CA')], 'fr'),
      // Языка нет в приложении — английский, а не первый из списка.
      ([Locale('de', 'DE')], 'en'),
      ([Locale('uk', 'UA')], 'en'),
      // Берётся первый знакомый язык из предпочтений устройства.
      ([Locale('de'), Locale('fr'), Locale('ru')], 'fr'),
      (<Locale>[], 'en'),
      (null, 'en'),
    ];

    for (final (preferred, expected) in cases) {
      test('$preferred → $expected', () {
        expect(AppLocale.resolve(preferred), Locale(expected));
      });
    }
  });

  group('язык из настроек', () {
    test('«Системный» не навязывает локаль', () {
      expect(AppLocale.of(AppLanguage.system), isNull);
    });

    test('у каждого языка настройки есть локализация', () {
      for (final language in AppLanguage.values) {
        if (language == AppLanguage.system) continue;

        expect(
          AppLocalizations.supportedLocales,
          contains(AppLocale.of(language)),
          reason: '$language',
        );
      }
    });

    test('у каждой локализации есть пункт в настройках', () {
      expect(
        {
          for (final language in AppLanguage.values)
            if (language.languageCode case final code?) code,
        },
        {
          for (final locale in AppLocalizations.supportedLocales)
            locale.languageCode,
        },
      );
    });
  });

  group('хранение языка', () {
    test('по умолчанию — системный', () {
      expect(SettingsDto.fromJson(const {}).language, AppLanguage.system);
    });

    test('выбранный язык переживает запись и чтение', () {
      final json = const SettingsDto(language: AppLanguage.fr).toJson();

      expect(SettingsDto.fromJson(json).language, AppLanguage.fr);
    });

    test('язык из более новой версии читается как системный', () {
      expect(
        SettingsDto.fromJson(const {'language': 'de'}).language,
        AppLanguage.system,
      );
    });
  });
}
