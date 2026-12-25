import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/l10n/app_localizations.dart';

// K97 (inventory): a gram value of the shared rows has at most one decimal.

Future<List<NutritionFactsRow>> _rows(
  WidgetTester tester,
  Locale locale, {
  required NutritionFacts eaten,
  NutritionFacts? per100,
  Set<Nutrient> atLeast = const {},
  bool isApproximate = false,
}) async {
  late List<NutritionFactsRow> rows;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          rows = nutritionFactsRows(
            context,
            eaten: eaten,
            per100: per100,
            atLeast: atLeast,
            isApproximate: isApproximate,
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return rows;
}

NutritionFactsRow _row(List<NutritionFactsRow> rows, String label) =>
    rows.singleWhere((row) => row.label == label);

void main() {
  const eaten = NutritionFacts(
    kcal: 442,
    fat: 178.48,
    saturatedFat: 15.81,
    carbs: 3.61,
    sugar: 0.04,
    fiber: 13,
    protein: 99.96,
    salt: 0.11,
  );
  const per100 = NutritionFacts(kcal: 442, fat: 17.848, salt: 1.26);

  testWidgets('K97: German values have at most one decimal, none ends in ,0', (
    tester,
  ) async {
    final rows = await _rows(
      tester,
      const Locale('de'),
      eaten: eaten,
      per100: per100,
    );

    expect(_row(rows, 'Fett').eaten, '178,5 g');
    expect(_row(rows, 'Fett').per100, '17,8 g');
    expect(_row(rows, 'davon gesättigte Fettsäuren').eaten, '15,8 g');
    expect(_row(rows, 'Kohlenhydrate').eaten, '3,6 g');
    expect(_row(rows, 'davon Zucker').eaten, '0 g');
    expect(_row(rows, 'Ballaststoffe').eaten, '13 g');
    expect(_row(rows, 'Eiweiß').eaten, '100 g');
    expect(_row(rows, 'Salz').eaten, '0,1 g');
    expect(_row(rows, 'Salz').per100, '1,3 g');
  });

  testWidgets('K97: English values use a point and one decimal', (
    tester,
  ) async {
    final rows = await _rows(
      tester,
      const Locale('en'),
      eaten: eaten,
      per100: per100,
    );

    expect(_row(rows, 'Fat').eaten, '178.5 g');
    expect(_row(rows, 'Carbs').eaten, '3.6 g');
    expect(_row(rows, 'Fibre').eaten, '13 g');
  });

  testWidgets('K97: energy stays whole, a minimum value has one decimal', (
    tester,
  ) async {
    final rows = await _rows(
      tester,
      const Locale('de'),
      eaten: eaten,
      atLeast: {Nutrient.fat},
    );

    expect(_row(rows, 'Brennwert').eaten, '1.849 kJ\n442 kcal');
    expect(_row(rows, 'Fett').eaten.replaceAll('\u00A0', ' '), 'mind. 178,5 g');
  });

  testWidgets('R4: without isApproximate no row shows "≈", as on every other '
      'screen', (tester) async {
    final rows = await _rows(
      tester,
      const Locale('de'),
      eaten: eaten,
      per100: per100,
    );

    for (final row in rows) {
      expect(row.eaten, isNot(contains('≈')), reason: row.label);
      expect(row.per100 ?? '', isNot(contains('≈')), reason: row.label);
    }
  });

  testWidgets('R4: with isApproximate every eaten value starts with "≈", the '
      'energy row before the kcal, and per 100 g stays plain', (tester) async {
    final rows = await _rows(
      tester,
      const Locale('de'),
      eaten: eaten,
      per100: per100,
      isApproximate: true,
    );

    expect(_row(rows, 'Brennwert').eaten, contains('≈'));
    expect(
      _row(rows, 'Brennwert').eaten.replaceAll('\u00A0', ' '),
      endsWith('≈ 442 kcal'),
    );
    for (final row in rows) {
      expect(row.eaten, contains('≈'), reason: row.label);
      expect(row.per100 ?? '', isNot(contains('≈')), reason: row.label);
    }
  });
}
