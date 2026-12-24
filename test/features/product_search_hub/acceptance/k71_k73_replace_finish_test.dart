// K71, K73 (#940, round 4, part B; round 5, A2; user 2026-12-24, "ich nehme
// c"): a brand hit, a "Zuletzt" food, "Selbst eintragen" and an AI estimate
// end in "Ersetzen"; after it the sheet and the item's page close; what the
// amount is afterwards. A generic food opens no page, only the short question
// (K72, in k72_replace_question_test.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';

import '../support/fake_search_vorrat.dart';
import 'acceptance_harness.dart' show FixedEstimates, askTheAi;
import 'generic_scenario.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

const _saveKey = Key('receipt_review_manual_save_button');

String _field(WidgetTester tester, String key) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// Fills what the form still asks for and taps its finishing button. With
/// [size] the package size is typed when the field is empty (K73: a product
/// without a size is asked for it), and an empty barcode gets a code.
Future<void> _finishForm(WidgetTester tester, {String? size}) async {
  if (size != null &&
      _field(tester, 'receipt_review_manual_weight_field').isEmpty) {
    await tester.enterText(
      find.byKey(const Key('receipt_review_manual_weight_field')),
      size,
    );
    await tester.pump(const Duration(milliseconds: 100));
    // The unit field offers g and ml: take g.
    const unit = Key('receipt_review_manual_weight_unit_field');
    if (find
        .descendant(of: find.byKey(unit), matching: find.text('ml'))
        .evaluate()
        .isNotEmpty) {
      await tester.tap(find.byKey(unit));
      await tester.pump();
    }
  }
  if (size != null) {
    await tester.enterText(
      find.byKey(const Key('receipt_review_manual_barcode_field')),
      '4012345678901',
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (final key in [
    'receipt_review_manual_saturated_fat_field',
    'receipt_review_manual_sugar_field',
    'receipt_review_manual_salt_field',
    'receipt_review_manual_kcal_field',
    'receipt_review_manual_fat_field',
    'receipt_review_manual_carbs_field',
    'receipt_review_manual_protein_field',
  ]) {
    if (find.byKey(Key(key)).evaluate().isNotEmpty &&
        _field(tester, key).isEmpty) {
      await tester.enterText(find.byKey(Key(key)), '0');
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  await tester.ensureVisible(find.byKey(_saveKey));
  await tester.tap(find.byKey(_saveKey));
  await settle(tester);
}

InventoryItem _withoutAmount() => InventoryItem.create(
  id: 'ohne-menge',
  name: 'Etwas',
  entryDate: DateTime.utc(2026, 12, 20),
  storeName: 'Aldi',
  quantity: 1,
);

void main() {
  group('K71 the button that finishes the way in reads "Ersetzen"', () {
    final forms = <String, Future<ReplaceApp> Function(WidgetTester)>{
      'the brand hit Skyr, Milprima': (tester) async {
        final app = await openReplace(
          tester,
          foods: [serverApfel],
          hits: [skyrMilprima()],
        );
        await tapRowName(tester, 'Milprima');
        return app;
      },
      'a "Zuletzt" food that is not a generic food': (tester) async {
        final app = await openReplace(
          tester,
          others: [
            vorratFood(
              'Birne',
              brand: 'Babylove',
              manual: true,
              nutrition: label(kcal: 48, fat: 0.1, carbs: 10, protein: 0.4),
            ),
          ],
        );
        await typeSearch(tester, '');
        await tapRowName(tester, 'Birne');
        return app;
      },
      'an own pack that is not a generic food': (tester) async {
        final app = await openReplace(
          tester,
          others: [vorratFood('Skyr', brand: 'Milbona', id: 'skyr-2')],
        );
        await typeSearch(tester, 'Skyr');
        // The own pack's title is the brand, "Milbona" (S50, K17).
        await tapRowName(tester, 'Milbona');
        return app;
      },
      'a hit without values': (tester) async {
        final app = await openReplace(
          tester,
          hits: [hit('Energydrink', brand: 'Rockstar')],
        );
        await typeSearch(tester, 'Energydrink');
        await tapRowName(tester, 'Rockstar');
        return app;
      },
      '"Selbst eintragen"': (tester) async {
        final app = await openReplace(tester);
        await tester.tap(find.text('Selbst eintragen'));
        await settle(tester);
        return app;
      },
    };
    for (final MapEntry(key: way, value: open) in forms.entries) {
      searchTest('K71: $way: the form ends in "Ersetzen", never "Erstellen", '
          'and the tap alone replaces nothing', (tester) async {
        final before = apfelItem();
        final app = await open(tester);

        expect(
          find.descendant(
            of: find.byKey(_saveKey),
            matching: find.text('Ersetzen'),
          ),
          findsOneWidget,
        );
        expect(find.text('Erstellen'), findsNothing);
        expect(app.itemOf('apfel-1'), before, reason: 'nothing replaced yet');
      });
    }

    searchTest('K71: "Mit KI schätzen": the AI page ends in "Ersetzen"', (
      tester,
    ) async {
      await openReplace(
        tester,
        moreOverrides: [
          foodEstimateRepositoryProvider.overrideWithValue(
            const FixedEstimates(),
          ),
        ],
      );
      await askTheAi(tester);

      expect(find.text('Ersetzen'), findsOneWidget);
      expect(find.text('Erstellen'), findsNothing);
    });

    searchTest('K71: Apfel replaced by Skyr, Milprima with "Ersetzen" in the '
        'unchanged form: the item is Skyr, 58 kcal, nothing of Apfel', (
      tester,
    ) async {
      final app = await openReplace(tester, hits: [skyrMilprima()]);
      await tapRowName(tester, 'Milprima');
      await _finishForm(tester);

      final item = app.itemOf('apfel-1');
      expect(item.name, 'Skyr');
      expect(item.brand, 'Milprima');
      expect(item.nutrition?.per100Kcal, 58);
      expect(item.nutrition?.per100Carbs, 4);
      expect(sheet, findsNothing, reason: 'the sheet closed (K74)');
      expect(replaceQuestion, findsNothing, reason: 'no second question (K72)');
      expect(itemPage, findsNothing, reason: "the item's page closed too");
      expect(find.text('Rückgängig'), findsNothing, reason: 'no undo (K74)');
    });

    searchTest('K71: a generic food opens no form: the short question opens '
        'and the button "Ersetzen" stands in it', (tester) async {
      await openReplace(tester, foods: [serverBanane]);
      await tapGenericRow(tester, 'Banane');

      expect(find.byKey(_saveKey), findsNothing);
      expect(questionButton('Ersetzen'), findsOneWidget);
      expect(find.byKey(replaceBarKey), findsNothing, reason: 'no bar');
    });
  });

  group('K73 the amount after replacing', () {
    searchTest('K73: "Reis, roh" 1000 g replaced by generic Apfel: 1000 g', (
      tester,
    ) async {
      final app = await openReplace(
        tester,
        item: vorratFood('Reis, roh', id: 'reis-1', left: 1000),
        foods: [serverApfel],
      );
      await tapGenericRow(tester, 'Apfel');
      await tapQuestionErsetzen(tester);

      final item = app.itemOf('reis-1');
      expect(item.name, 'Apfel');
      expect(item.amountUnit, InventoryAmountUnit.gram);
      expect(item.currentAmount, 1000);
    });

    searchTest('K73: "Apfel" 6 Stück replaced by generic Banane: 6 Stück', (
      tester,
    ) async {
      final app = await openReplace(
        tester,
        item: apfelItem(left: 6),
        foods: [serverBanane],
      );
      await tapGenericRow(tester, 'Banane');
      await tapQuestionErsetzen(tester);

      final item = app.itemOf('apfel-1');
      expect(item.name, 'Banane');
      expect(item.amountUnit, InventoryAmountUnit.piece);
      expect(item.currentAmount / item.amountScale, 6);
    });

    searchTest('K73: "Apfel" 1 Stück replaced by Skyr, Milprima of 500 g: '
        'count 1, package size 500 g', (tester) async {
      final app = await openReplace(tester, hits: [skyrMilprima()]);
      await tapRowName(tester, 'Milprima');
      await _finishForm(tester);

      final item = app.itemOf('apfel-1');
      expect(item.name, 'Skyr');
      expect(item.quantity, 1);
      expect(item.weight, contains('500'));
    });

    searchTest('K73: "Reis, roh" 1000 g replaced by Langkornreis, Ja! with '
        'no size: the form asks for the size and the item takes the 750 g I '
        'enter', (tester) async {
      final app = await openReplace(
        tester,
        item: vorratFood('Reis, roh', id: 'reis-1', left: 1000),
        hits: [
          hit(
            'Langkornreis',
            brand: 'Ja!',
            nutrition: label(kcal: 349, fat: 1, carbs: 77, protein: 7),
          ),
        ],
      );
      await typeSearch(tester, 'Langkornreis');
      await tapRowName(tester, 'Ja!');
      await _finishForm(tester, size: '750');

      final item = app.itemOf('reis-1');
      expect(item.name, 'Langkornreis');
      expect(item.weight, contains('750'));
      expect(item.amountUnit, InventoryAmountUnit.gram);
    });

    searchTest('K73: an item whose amount cannot be known: the question '
        'reads only the kcal, its "Ersetzen" first asks "Wie viel Banane?"; '
        'closing that shows the sheet as before, nothing replaced', (
      tester,
    ) async {
      final unknown = _withoutAmount();
      final app = await openReplace(
        tester,
        item: unknown,
        foods: [serverBanane],
      );
      await tapGenericRow(tester, 'Banane');
      expect(
        questionTexts(tester).last,
        'Banane hat 79 kcal je 100 g.',
        reason: 'no amount in the sentence',
      );
      await tapQuestionErsetzen(tester);

      expect(find.text('Wie viel Banane?'), findsOneWidget);
      expect(replaceQuestion, findsNothing);
      expect(sheetBelow, findsOneWidget, reason: 'nothing closed yet');
      expect(app.vorrat.items, [unknown], reason: 'nothing handed back');

      await phoneBack(tester);
      expect(find.text('Wie viel Banane?'), findsNothing);
      expect(sheet, findsOneWidget);
      expect(replaceQuestion, findsNothing, reason: 'no question again');
      expect(pickedRows(tester), isEmpty);
      expect(app.vorrat.items, [unknown]);
    });

    searchTest('K73 (S58): any item while the Vorrat cannot be loaded: the '
        'question reads only the kcal, its "Ersetzen" asks "Wie viel '
        'Banane?", never one piece', (tester) async {
      final app = await openReplace(
        tester,
        unreadable: true,
        foods: [serverBanane],
      );
      final before = app.vorrat.items.single;
      await tapGenericRow(tester, 'Banane');

      expect(
        questionTexts(tester).last,
        'Banane hat 79 kcal je 100 g.',
        reason: 'the amount cannot be known',
      );
      await tapQuestionErsetzen(tester);

      expect(find.text('Wie viel Banane?'), findsOneWidget);
      expect(app.vorrat.items.single, before, reason: 'no piece taken');
    });
  });
}
