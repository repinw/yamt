// K19 (S87, Fund F23), K28: a row whose food lacks kcal, fat, carbs or
// protein says "Nährwerte fehlen" in its second line and shows a pencil in
// the place of the plus, in every way in except the recipe search view. It
// never joins the collection and shows no "–".
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// (nutrition, whether it is complete, text in the kcal bar or null for
/// "no bar and no kcal text at all").
typedef _Hit = (GlobalFoodNutrition, bool, String?);

final Map<String, _Hit> _hits = {
  'kcal, fat, carbs, protein all known': (
    label(kcal: 241, fat: 2.7, carbs: 45, protein: 7.5),
    true,
    '241 kcal',
  ),
  'fat 0 g, the rest known': (
    label(kcal: 241, fat: 0, carbs: 45, protein: 7.5),
    true,
    '241 kcal',
  ),
  'no fat value': (
    label(kcal: 241, carbs: 45, protein: 7.5),
    false,
    '241 kcal',
  ),
  'no carbs value': (
    label(kcal: 241, fat: 2.7, protein: 7.5),
    false,
    '241 kcal',
  ),
  'no protein value': (
    label(kcal: 241, fat: 2.7, carbs: 45),
    false,
    '241 kcal',
  ),
  'no kcal value': (label(fat: 2.7, carbs: 45, protein: 7.5), false, null),
  '42 kcal, no fat value': (
    label(kcal: 42, carbs: 45, protein: 7.5),
    false,
    '42 kcal',
  ),
};

void main() {
  for (final way in ['Essen', 'Vorrat', 'Beleg', 'Kombinieren']) {
    final args = switch (way) {
      'Beleg' => beleg('HAFERFL ZART'),
      _ => ways[way]!,
    };
    final hasPlus = way == 'Essen' || way == 'Vorrat';
    for (final entry in _hits.entries) {
      final (nutrition, complete, top) = entry.value;
      searchTest('K19: $way, a brand hit with ${entry.key}: '
          '${complete ? (hasPlus ? 'plus' : 'no mark') : 'note, pencil'}', (
        tester,
      ) async {
        await openSearch(
          tester,
          args,
          hits: [
            foodHit('Haferflocken', brand: 'Crownfield', nutrition: nutrition),
          ],
        );
        await typeSearch(tester, 'Haferflocken');
        final row = rowWith('Crownfield');
        expect(row, findsOneWidget, reason: 'the row shows');
        final text = rowText(tester, row);
        expect(text, isNot(contains('F –')));
        expect(text, isNot(contains('KH –')));
        expect(text, isNot(contains('E –')));
        expect(text, isNot(contains('– kcal')));
        if (top == null) {
          expect(text, isNot(contains('kcal')), reason: 'no kcal text at all');
          expect(kcalOf(tester, row), '', reason: 'no bar (L2)');
        } else {
          expect(kcalOf(tester, row), top, reason: 'the kcal in the bar');
        }
        if (complete) {
          expect(text, isNot(contains('Nährwerte fehlen')));
          expect(pencilIn(row), findsNothing, reason: 'no pencil');
          expect(plusOf('Crownfield'), hasPlus ? findsOneWidget : findsNothing);
        } else {
          expect(text, contains('Nährwerte fehlen'));
          expect(
            RegExp(r'(?<![A-Za-z])(F|KH|E) [\d–]').hasMatch(text),
            isFalse,
            reason: 'no F, KH, E: $text',
          );
          expect(pencilIn(row), findsOneWidget, reason: 'the pencil: $text');
          expect(plusOf('Crownfield'), findsNothing, reason: 'no plus');
        }
      });
    }
  }

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K19/K50: $way, own pack "Energydrink", 330 ml da, no fat '
        'value: the note and the pencil, no "330 ml da"', (tester) async {
      await openSearch(
        tester,
        ways[way]!,
        vorrat: [
          vorratFood(
            'Energydrink',
            left: 330,
            unit: InventoryAmountUnit.milliliter,
            nutrition: label(kcal: 45, carbs: 11, protein: 0),
          ),
        ],
      );
      await typeSearch(tester, 'Energydrink');
      final row = rowWith('Energydrink');
      final text = rowText(tester, row);
      expect(text, contains('Nährwerte fehlen'));
      expect(text, isNot(contains(' da')), reason: 'no stock text: $text');
      expect(pencilIn(row), findsOneWidget);
      expect(plusOf('Energydrink'), findsNothing);
    });
  }

  searchTest('K19: "Zuletzt" shows the note and the pencil for a food that '
      'lacks a value', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood(
          'Instick',
          manual: true,
          nutrition: label(kcal: 120, carbs: 20, protein: 2),
        ),
      ],
    );
    final row = rowWith('Instick');
    final text = rowText(tester, row);
    expect(text, contains('Nährwerte fehlen'));
    expect(text, isNot(contains('–')), reason: 'no dash: $text');
    expect(pencilIn(row), findsOneWidget);
    expect(plusOf('Instick'), findsNothing);
  });

  for (final tapTheRow in [false, true]) {
    searchTest(
      'K19/K29: Essen, a tap on ${tapTheRow ? 'the row' : 'the pencil'} '
      'of a hit without values opens the form and collects nothing',
      (tester) async {
        await openCollecting(
          tester,
          essen,
          hits: [
            foodHit(
              'Energydrink',
              brand: 'Bullo',
              code: '4012345678901',
              nutrition: label(),
            ),
          ],
        );
        await typeSearch(tester, 'Energydrink');
        final row = rowWith('Bullo');
        expect(pencilIn(row), findsOneWidget, reason: 'the pencil');
        await tester.tap(
          tapTheRow
              ? find.descendant(of: row, matching: find.text('Bullo')).first
              : pencilIn(row),
        );
        await settle(tester);

        expect(
          find.byKey(const Key('receipt_review_manual_name_field')),
          findsOneWidget,
          reason: 'the form to fill in the values opens',
        );
        expect(barOf(1), findsNothing, reason: 'nothing is collected');
      },
    );
  }
}
