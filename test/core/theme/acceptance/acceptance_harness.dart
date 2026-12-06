import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Pumps [child] in the German light theme, centered so it keeps its own size.
Future<void> pumpGerman(WidgetTester tester, Widget child, {ThemeData? theme}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

/// The text styles of a theme, by name.
Map<String, TextStyle?> textStylesOf(ThemeData theme) {
  final t = theme.textTheme;
  return {
    'displayLarge': t.displayLarge,
    'displayMedium': t.displayMedium,
    'displaySmall': t.displaySmall,
    'headlineLarge': t.headlineLarge,
    'headlineMedium': t.headlineMedium,
    'headlineSmall': t.headlineSmall,
    'titleLarge': t.titleLarge,
    'titleMedium': t.titleMedium,
    'titleSmall': t.titleSmall,
    'bodyLarge': t.bodyLarge,
    'bodyMedium': t.bodyMedium,
    'bodySmall': t.bodySmall,
    'labelLarge': t.labelLarge,
    'labelMedium': t.labelMedium,
    'labelSmall': t.labelSmall,
  };
}

/// Source text of a file under the project root.
String sourceOf(String path) => File(path).readAsStringSync();

/// The `static const double name = value;` pairs of the class [className] in
/// the source [source], values evaluated from plain number literals only.
Map<String, double> doubleConstsOf(String source, String className) {
  final start = source.indexOf(RegExp('class $className\\b'));
  expect(start, isNonNegative, reason: '$className not found');
  final rest = source.substring(start);
  final end = rest.indexOf(RegExp(r'\n}\n'));
  final body = end < 0 ? rest : rest.substring(0, end);
  final pattern = RegExp(
    r'static const double (\w+) =\s*([0-9]+(?:\.[0-9]+)?)\s*;',
  );
  return {
    for (final m in pattern.allMatches(body))
      m.group(1)!: double.parse(m.group(2)!),
  };
}
