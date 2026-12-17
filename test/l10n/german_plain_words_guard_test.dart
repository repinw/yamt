import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guard for the plain German of GitHub #1061: no jargon in capitals, no
/// "Ø", no "vs." in a German text. There is no word list: the one
/// exception is the app name, read from the ARB itself, and the debug
/// screens (keys with "Debug" in their name).
///
/// Cuts the placeholders out of [value] so that only the words stay that the
/// user reads. Handles `{name}` and the options of `{n, select, a{…} b{…}}`
/// and `{n, plural, …}`: the option texts stay, the syntax goes.
String _words(String value, {required String appName}) {
  return value
      .replaceAll(appName, '')
      .replaceAll(RegExp(r'\{\s*\w+\s*,\s*(select|plural)\s*,'), ' ')
      .replaceAll(RegExp(r'(?<![\w=])\{\w+\}'), ' ')
      .replaceAll(RegExp(r'(?:\b\w+|=\d+)\{'), ' ')
      .replaceAll('{', ' ')
      .replaceAll('}', ' ');
}

final _vs = RegExp(r'(?<!\p{L})vs\.', unicode: true);

final _capitalWord = RegExp(
  r'(?<![\p{L}])\p{Lu}{4,}(?![\p{L}])',
  unicode: true,
);

String? _problem(String words) {
  final capital = _capitalWord.firstMatch(words);
  if (capital != null) {
    return 'the word "${capital.group(0)}" is fully in capitals';
  }
  if (words.contains('Ø')) return 'it uses "Ø"';
  if (_vs.hasMatch(words)) return 'it uses "vs."';
  return null;
}

void main() {
  test('the plain-words rule finds capitals, Ø and vs. in a value', () {
    expect(_problem(_words('Gelernter TDEE', appName: 'App')), isNotNull);
    expect(_problem(_words('JETZT TRACKEN', appName: 'App')), isNotNull);
    expect(_problem(_words('Ø {kcal} kcal', appName: 'App')), isNotNull);
    expect(
      _problem(_words('Training vs. normaler Tag', appName: 'App')),
      isNotNull,
    );
    expect(_problem(_words('Die Farbe des Motivs.', appName: 'App')), isNull);
    expect(_problem(_words('Mit KI schätzen', appName: 'App')), isNull);
    expect(_problem(_words('Willkommen bei YAMT', appName: 'YAMT')), isNull);
    expect(_problem(_words('{kcal} kcal am Tag', appName: 'App')), isNull);
    expect(
      _problem(_words('{m, select, a{Eiweiß} other{TDEE}}', appName: 'App')),
      isNotNull,
    );
  });

  test('German texts use plain words: no capitals word, no Ø, no vs.', () {
    final arb = jsonDecode(
      File('lib/l10n/app_de.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final appName = arb['appName'] as String;
    final failures = <String>[];
    for (final MapEntry(:key, :value) in arb.entries) {
      if (key.startsWith('@') || value is! String) continue;
      if (key.contains('Debug')) continue;
      final problem = _problem(_words(value, appName: appName));
      if (problem != null) failures.add('$key: "$value" ($problem)');
    }

    expect(
      failures,
      isEmpty,
      reason:
          'Texts in lib/l10n/app_de.arb must be plain German (#1061). '
          'Rewrite these values:\n${failures.join('\n')}',
    );
  });
}
