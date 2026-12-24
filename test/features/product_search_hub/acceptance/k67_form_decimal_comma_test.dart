// K67 (Fund G19, round 4 part C, proposal 2026-12-24): values from a hit stand
// in the product form as the app writes numbers in its language (German with
// a comma, English with a point; a whole number without decimals; exactly as
// the hit has them), an unchanged form closes without a question and saves
// the values exactly, and K7 keeps asking after a change that is not undone.
import 'package:flutter/widgets.dart' show Key, Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'collect_scenario.dart';
import 'k55_support.dart';
import 'r3_rows_helpers.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

const _fat = 'receipt_review_manual_fat_field';
const _salt = 'receipt_review_manual_salt_field';
const _protein = 'receipt_review_manual_protein_field';
const _carbs = 'receipt_review_manual_carbs_field';
const _kcal = 'receipt_review_manual_kcal_field';
const _closeKey = Key('receipt_review_manual_close_button');

/// "Hafer" of "Alpha": no carbs value, so the form opens (K19), with fat
/// 0.5, salt 0.1, protein 7.25 and 52 kcal.
OffProductSearchResult _alpha() => foodHit(
  'Hafer',
  brand: 'Alpha',
  size: '500 g',
  code: '4012345678901',
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: 52,
    per100Fat: 0.5,
    per100Protein: 7.25,
    per100Salt: 0.1,
  ),
);

/// "Hafer" of "Beta": no fat value, carbs 45.0.
OffProductSearchResult _beta() => foodHit(
  'Hafer',
  brand: 'Beta',
  size: '500 g',
  code: '4012345678918',
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: 52,
    per100Carbs: 45,
    per100Protein: 7.25,
  ),
);

Future<Round3App> _openForm(
  WidgetTester tester,
  String brand, {
  Locale locale = const Locale('de'),
}) async {
  final app = await openRound3(
    tester,
    essenSnack,
    hits: [_alpha(), _beta()],
    locale: locale,
  );
  await typeSearch(tester, 'Hafer');
  await tester.tap(
    find
        .descendant(of: rowWith(brand), matching: find.textContaining(brand))
        .first,
  );
  await settle(tester);
  expect(find.byKey(formNameKey), findsOneWidget, reason: 'the form opens');
  return app;
}

/// Fills what the hit "Alpha" lacks and the form asks for besides.
Future<void> _fillTheRest(WidgetTester tester) async {
  await fillField(tester, _carbs, '10');
  for (final key in [
    'receipt_review_manual_saturated_fat_field',
    'receipt_review_manual_sugar_field',
  ]) {
    await fillField(tester, key, '0');
  }
}

void main() {
  // (hit, field, German, English)
  final table = <(String, String, String, String)>[
    ('Alpha', _fat, '0,5', '0.5'),
    ('Alpha', _salt, '0,1', '0.1'),
    ('Alpha', _protein, '7,25', '7.25'),
    ('Alpha', _kcal, '52', '52'),
    ('Alpha', _carbs, '', ''),
    ('Beta', _carbs, '45', '45'),
    ('Beta', _fat, '', ''),
  ];

  for (final (name, locale) in [
    ('German', const Locale('de')),
    ('English', const Locale('en')),
  ]) {
    for (final brand in ['Alpha', 'Beta']) {
      searchTest('K67: $name, the form opened from the hit $brand shows its '
          'values as the app writes numbers', (tester) async {
        await _openForm(tester, brand, locale: locale);

        for (final (hit, field, german, english) in table) {
          if (hit != brand) continue;
          expect(
            fieldText(tester, field),
            locale.languageCode == 'de' ? german : english,
            reason: '$name, $hit, $field',
          );
        }
      });
    }
  }

  searchTest('K67/K7: German, opened from a hit, closed without a change: '
      'no question', (tester) async {
    await _openForm(tester, 'Alpha');

    await tester.tap(find.byKey(_closeKey));
    await settle(tester);

    expect(find.byType(AlertDialog), findsNothing, reason: 'no question');
    expect(find.byKey(formNameKey), findsNothing, reason: 'the form closed');
  });

  searchTest('K67: German, saved without a change to fat and salt: the '
      'saved product has fat 0.5 g and salt 0.1 g exactly', (tester) async {
    final app = await _openForm(tester, 'Alpha');
    await _fillTheRest(tester);

    await tester.tap(find.byKey(formSaveKey));
    await settle(tester);

    final saved = app.catalog.appendedItems.single.nutrition!;
    expect(saved.per100Fat, 0.5, reason: 'not 5, not 0');
    expect(saved.per100Salt, 0.1, reason: 'not 1, not 0');
    expect(saved.per100Protein, 7.25);
  });

  searchTest('K67: German, fat changed to "0,6" and saved: fat 0.6 g', (
    tester,
  ) async {
    final app = await _openForm(tester, 'Alpha');
    await _fillTheRest(tester);
    await fillField(tester, _fat, '0,6');

    await tester.tap(find.byKey(formSaveKey));
    await settle(tester);

    expect(app.catalog.appendedItems.single.nutrition!.per100Fat, 0.6);
  });

  searchTest('K67/K7: German, fat changed to "0,6", closed: asks '
      '"Produkt verwerfen?"', (tester) async {
    await _openForm(tester, 'Alpha');
    await fillField(tester, _fat, '0,6');

    await tester.tap(find.byKey(_closeKey));
    await settle(tester);

    expectQuestion(
      tester,
      title: 'Produkt verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Wir speichern das Produkt nicht.',
      safe: safeContinue,
    );
  });

  searchTest('K67/K7: German, fat changed to "0,6" and back to "0,5", '
      'closed: no question, as it opened', (tester) async {
    await _openForm(tester, 'Alpha');
    await fillField(tester, _fat, '0,6');
    await fillField(tester, _fat, '0,5');

    await tester.tap(find.byKey(_closeKey));
    await settle(tester);

    expect(find.byType(AlertDialog), findsNothing, reason: 'no question');
    expect(find.byKey(formNameKey), findsNothing, reason: 'the form closed');
  });
}
