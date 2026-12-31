import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quizzerg/l10n/app_localizations.dart';

/// Шаблон: в нём полный набор ключей и описания плейсхолдеров
/// (`template-arb-file` в `l10n.yaml`).
const _template = 'ru';

/// Формы множественного числа, которые язык различает (CLDR). `=0`, `=1`
/// разрешены всем.
const _pluralCategories = {
  'ru': {'one', 'few', 'many', 'other'},
  'en': {'one', 'other'},
  'fr': {'one', 'many', 'other'},
};

final _cyrillic = RegExp('[А-Яа-яЁё]');

Map<String, dynamic> _readArb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Map<String, String> _messages(Map<String, dynamic> arb) => {
  for (final entry in arb.entries)
    if (!entry.key.startsWith('@')) entry.key: entry.value as String,
};

/// Аргументы ICU-сообщения: имя → формы `plural` (для простого аргумента и
/// `select` — пустое множество).
///
/// Разбор учитывает вложенность: текст внутри формы (`one{тест}`) — не
/// плейсхолдер, а плейсхолдер внутри формы (`one{{count} тест}`) — да.
Map<String, Set<String>> _arguments(String message) {
  final result = <String, Set<String>>{};
  _collect(message, result);
  return result;
}

void _collect(String message, Map<String, Set<String>> result) {
  var index = 0;
  while (index < message.length) {
    if (message[index] != '{') {
      index++;
      continue;
    }
    final end = _closing(message, index);
    final body = message.substring(index + 1, end);
    final parts = body.split(',');
    final name = parts.first.trim();
    final forms = result.putIfAbsent(name, () => <String>{});
    if (parts.length >= 3) {
      final isPlural = parts[1].trim() == 'plural';
      final branches = parts.sublist(2).join(',');
      var cursor = 0;
      while (cursor < branches.length) {
        final open = branches.indexOf('{', cursor);
        if (open < 0) break;
        final close = _closing(branches, open);
        final category = branches.substring(cursor, open).trim();
        if (isPlural && !category.startsWith('=')) forms.add(category);
        _collect(branches.substring(open + 1, close), result);
        cursor = close + 1;
      }
    }
    index = end + 1;
  }
}

int _closing(String text, int open) {
  var depth = 0;
  for (var i = open; i < text.length; i++) {
    if (text[i] == '{') depth++;
    if (text[i] == '}') depth--;
    if (depth == 0) return i;
  }
  throw FormatException('Нет закрывающей скобки', text, open);
}

/// Новая строка не должна потеряться в одном из языков: ключи, плейсхолдеры
/// и формы множественного числа сверяются по самим ARB-файлам.
void main() {
  final locales = [
    for (final locale in AppLocalizations.supportedLocales) locale.languageCode,
  ];
  final arbs = {for (final locale in locales) locale: _readArb(locale)};
  final template = _messages(arbs[_template]!);

  test('проверяются все языки приложения', () {
    expect(locales.toSet(), _pluralCategories.keys.toSet());
  });

  for (final locale in locales) {
    final arb = arbs[locale]!;
    final messages = _messages(arb);

    group('app_$locale.arb', () {
      test('@@locale совпадает с именем файла', () {
        expect(arb['@@locale'], locale);
      });

      test('набор ключей тот же, что в шаблоне', () {
        final keys = messages.keys.toSet();
        final templateKeys = template.keys.toSet();

        expect(templateKeys.difference(keys), isEmpty, reason: 'нет перевода');
        expect(
          keys.difference(templateKeys),
          isEmpty,
          reason: 'ключа нет в шаблоне — в приложение он не попадёт',
        );
      });

      test('пустых строк нет', () {
        expect([
          for (final entry in messages.entries)
            if (entry.value.trim().isEmpty) entry.key,
        ], isEmpty);
      });

      test('плейсхолдеры те же, что в шаблоне', () {
        final mismatched = {
          for (final entry in messages.entries)
            if (template[entry.key] case final source?)
              if (!setEquals(
                _arguments(entry.value).keys,
                _arguments(source).keys,
              ))
                entry.key: _arguments(entry.value).keys.toList(),
        };

        expect(mismatched, isEmpty);
      });

      test('формы множественного числа — только свои для языка', () {
        final allowed = _pluralCategories[locale]!;
        final wrong = <String, Set<String>>{};
        for (final entry in messages.entries) {
          for (final forms in _arguments(entry.value).values) {
            if (forms.isEmpty) continue;
            if (!forms.contains('other') || !allowed.containsAll(forms)) {
              wrong[entry.key] = forms;
            }
          }
        }

        expect(wrong, isEmpty);
      });

      if (locale == _template) {
        test('у каждого плейсхолдера есть описание с типом', () {
          final undescribed = <String>[];
          for (final entry in messages.entries) {
            final meta = arb['@${entry.key}'] as Map<String, dynamic>?;
            final described =
                (meta?['placeholders'] as Map<String, dynamic>?) ?? const {};
            for (final name in _arguments(entry.value).keys) {
              final type = (described[name] as Map<String, dynamic>?)?['type'];
              if (type == null) undescribed.add('${entry.key}.$name');
            }
          }

          expect(undescribed, isEmpty);
        });
      } else {
        test('описания плейсхолдеров живут только в шаблоне', () {
          expect([
            for (final key in arb.keys)
              if (key.startsWith('@') &&
                  !key.startsWith('@@') &&
                  !key.startsWith('@segment'))
                key,
          ], isEmpty);
        });

        test('нет непереведённых строк на кириллице', () {
          expect([
            for (final entry in messages.entries)
              if (_cyrillic.hasMatch(entry.value)) entry.key,
          ], isEmpty);
        });
      }
    });
  }

  test('разбор ICU отличает текст формы от плейсхолдера', () {
    expect(
      _arguments('{count} {count, plural, one{тест} few{теста} other{тестов}}'),
      {
        'count': {'one', 'few', 'other'},
      },
    );
    expect(
      _arguments('{n, plural, =0{Пусто} one{{n} из {total}} other{{n}}}'),
      {
        'n': {'one', 'other'},
        'total': <String>{},
      },
    );
  });
}

bool setEquals(Iterable<String> left, Iterable<String> right) {
  final a = left.toSet();
  final b = right.toSet();
  return a.length == b.length && a.containsAll(b);
}
