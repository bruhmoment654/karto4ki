import 'package:flutter/material.dart';

/// Языки для golden сверх русского из `flutter_test_config.dart`.
const goldenLocales = [Locale('en'), Locale('fr')];

/// Показывает [child] на языке [locale]: делегаты локализации берутся из
/// конфигурации теста, меняется только язык.
Widget goldenLocalized(Locale locale, Widget child) => Builder(
  builder: (context) =>
      Localizations.override(context: context, locale: locale, child: child),
);
