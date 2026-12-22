import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_amount_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'k58_k59_support.dart';

// Source: K97 in lib/features/inventory/CRITERIA.md (#1100).

/// What one language shows: labels, the decimal sign and the amount header.
typedef _Words = ({
  Locale locale,
  String fat,
  String saturated,
  String carbs,
  String sugar,
  String fiber,
  String protein,
  String salt,
  String sign,
});

const _Words _de = (
  locale: Locale('de'),
  fat: 'Fett',
  saturated: 'davon gesättigte Fettsäuren',
  carbs: 'Kohlenhydrate',
  sugar: 'davon Zucker',
  fiber: 'Ballaststoffe',
  protein: 'Eiweiß',
  salt: 'Salz',
  sign: ',',
);

const _Words _en = (
  locale: Locale('en'),
  fat: 'Fat',
  saturated: 'of which saturates',
  carbs: 'Carbs',
  sugar: 'of which sugars',
  fiber: 'Fibre',
  protein: 'Protein',
  salt: 'Salt',
  sign: '.',
);

/// Per 100 g: fat 15.81, saturates 6.12, carbs 3.61, sugar 0.04, fibre 13,
/// protein 7.77, salt 0.11.
const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Fat: 15.81,
  per100SaturatedFat: 6.12,
  per100Carbs: 3.61,
  per100Sugar: 0.04,
  per100Fiber: 13,
  per100Protein: 7.77,
  per100Salt: 0.11,
);

/// The rows of the table on screen by label: per-100 value and eaten value.
Map<String, (String?, String)> _rows(WidgetTester tester) {
  final table = tester.widget<EatLabelTable>(find.byType(EatLabelTable));
  return {for (final row in table.rows) row.label: (row.per100, row.eaten)};
}

/// [text] with the decimal sign of [words].
String _t(_Words words, String text) => text.replaceAll(',', words.sign);

void _expectRow(
  Map<String, (String?, String)> rows,
  _Words words,
  String label,
  String per100,
  String eaten,
) {
  expect(rows[label], (
    _t(words, per100),
    _t(words, eaten),
  ), reason: 'the row "$label" shows at most one decimal');
}

/// No gram value of the table has two decimals or ends in a ",0".
void _expectNoLongDecimals(WidgetTester tester, _Words words) {
  final long = RegExp(r'\d[.,]\d{2,}|\d[.,]0\b');
  for (final row in _rows(tester).entries) {
    for (final text in [row.value.$1, row.value.$2]) {
      if (text == null) continue;
      expect(
        long.hasMatch(text),
        isFalse,
        reason: '"$text" in the row "${row.key}" has a long decimal',
      );
    }
  }
}

CalorieEntry _entry() {
  final loggedAt = DateTime(2026, 12, 12, 12);
  return CalorieEntry.create(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Test Haferflocken',
    mealType: MealType.lunch,
    consumedAmount: 178.48,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 100,
    per100Protein: 7.77,
    per100Carbs: 3.61,
    per100Fat: 15.81,
    nutrientDetails: const CalorieNutrientDetails(
      per100SaturatedFat: 6.12,
      per100Sugar: 0.04,
      per100Fiber: 13,
      per100Salt: 0.11,
    ),
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final words in [_de, _en]) {
    final lang = words.locale.languageCode;

    testWidgets('K97: the eat page "Aus Vorrat essen" shows gram values with '
        'at most one decimal ($lang)', (tester) async {
      useScreen(tester, 1, width: 411);
      final item = pack(
        'one-decimal',
        2000,
        name: 'Test Haferflocken',
      ).copyWith(nutrition: _nutrition);
      await pumpVorrat(
        tester,
        items: [item],
        openItemId: item.id,
        now: k57Now,
        locale: words.locale,
      );
      await openEatPage(tester, grams: 200);

      final rows = _rows(tester);
      _expectRow(rows, words, words.fat, '15,8 g', '31,6 g');
      _expectRow(rows, words, words.saturated, '6,1 g', '12,2 g');
      _expectRow(rows, words, words.carbs, '3,6 g', '7,2 g');
      _expectRow(rows, words, words.sugar, '0 g', '0,1 g');
      _expectRow(rows, words, words.fiber, '13 g', '26 g');
      _expectRow(rows, words, words.protein, '7,8 g', '15,5 g');
      _expectRow(rows, words, words.salt, '0,1 g', '0,2 g');
      _expectNoLongDecimals(tester, words);
    });

    testWidgets('K97: the diary entry details page shows gram values and the '
        'amount in the header with at most one decimal ($lang)', (
      tester,
    ) async {
      await openDetailsPage(
        tester,
        1,
        width: 411,
        theme: AppTheme.light(),
        entryOverride: _entry(),
        locale: words.locale,
      );

      final rows = _rows(tester);
      // 178.48 g of the food: the values below are rounded from it.
      _expectRow(rows, words, words.fat, '15,8 g', '28,2 g');
      _expectRow(rows, words, words.saturated, '6,1 g', '10,9 g');
      _expectRow(rows, words, words.carbs, '3,6 g', '6,4 g');
      _expectRow(rows, words, words.sugar, '0 g', '0,1 g');
      _expectRow(rows, words, words.fiber, '13 g', '23,2 g');
      _expectRow(rows, words, words.protein, '7,8 g', '13,9 g');
      _expectRow(rows, words, words.salt, '0,1 g', '0,2 g');
      _expectNoLongDecimals(tester, words);
      expect(
        paragraphOf(_t(words, '178,5 g'), within: find.byType(EatLabelTable)),
        findsOneWidget,
        reason: 'the amount in the header has one decimal',
      );
    });
  }

  _headerTests();
}

/// The amount in the header of the table, as the table draws it.
Finder _headerAmount(String words) =>
    paragraphOf(words, within: find.byType(EatLabelTable));

void _headerTests() {
  const cases = [
    (_de, '178,48', '178,5 g'),
    (_en, '178.48', '178.5 g'),
    (_de, '100,04', '100 g'),
    (_de, '99,97', '100 g'),
  ];
  for (final (words, typed, header) in cases) {
    testWidgets('K97: typing $typed g on the eat page "Aus Vorrat essen" '
        'shows "$header" in the header of the table '
        '(${words.locale.languageCode})', (tester) async {
      useScreen(tester, 1, width: 411);
      final item = pack(
        'typed-amount',
        2000,
        name: 'Test Haferflocken',
      ).copyWith(nutrition: _nutrition);
      await pumpVorrat(
        tester,
        items: [item],
        openItemId: item.id,
        now: k57Now,
        locale: words.locale,
      );
      await openEatPage(tester);
      await tester.enterText(find.byKey(EatAmountRuler.fieldKey), typed);
      await settle(tester);

      expect(_headerAmount(header), findsOneWidget);
    });
  }

  testWidgets('K97: a package of 1000 g shows "1.000 g" in the header of '
      'the table on the Vorrat add page', (tester) async {
    useScreen(tester, 1, width: 411);
    final package = InventoryItem.create(
      id: 'package',
      name: 'Test Haferflocken',
      entryDate: DateTime.utc(2026, 12, 12),
      storeName: 'Store',
      quantity: 1,
      weight: '1000 g',
      initialAmount: 1000,
      currentAmount: 1000,
      amountUnit: InventoryAmountUnit.gram,
      nutrition: _nutrition,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(() => k57Now),
          sourceItemInActiveShoppingListProvider.overrideWith(
            (ref, _) => false,
          ),
        ],
        child: MaterialApp(
          locale: _de.locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showInventoryStockAddPage(context: context, item: package),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);

    expect(_headerAmount('1.000 g'), findsOneWidget);
  });
}
