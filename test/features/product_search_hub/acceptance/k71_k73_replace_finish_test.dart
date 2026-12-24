// K71, K72, K73 (#940, round 4, part B): a brand hit, a "Zuletzt" food,
// "Selbst eintragen" and an AI estimate end in "Ersetzen"; a generic food
// shows its values first and only "Ersetzen" replaces; what the amount is
// afterwards.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';

import '../support/fake_search_vorrat.dart';
import 'acceptance_harness.dart' show FixedEstimates, askTheAi;
import 'generic_pick_scenario.dart';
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

/// The text of every Text inside [root], in tree order, one space between.
String _textsIn(Finder root) => [
  for (final element
      in find.descendant(of: root, matching: find.byType(Text)).evaluate())
    (element.widget as Text).data ?? '',
].join(' ');

Color? _colorOf(WidgetTester tester, String part) => tester
    .renderObject<RenderParagraph>(
      find
          .descendant(
            of: find.byKey(genericValuesPageKey),
            matching: find.byWidgetPredicate(
              (w) => w is Text && (w.data ?? '').contains(part),
            ),
          )
          .first,
    )
    .text
    .style
    ?.color;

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
            const FixedEstimates('Nudeln mit Pesto'),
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
      expect(find.text('Rückgängig'), findsNothing, reason: 'no undo (K74)');
    });
  });

  group('K72 a generic food shows its values first', () {
    for (final (name, server, unit, kcal, fat, carbs, protein) in [
      (
        'Banane',
        serverBanane,
        'je 100 g',
        '79 kcal',
        'F 0,4',
        'KH 15,9',
        'E 1,3',
      ),
      (
        'Milch, 3,5 % Fett',
        serverMilch35,
        'je 100 ml',
        '62 kcal',
        'F 3,5',
        'KH 4,8',
        'E 3,3',
      ),
    ]) {
      searchTest('K72: a tap on "$name" opens its values page; nothing is '
          'replaced yet', (tester) async {
        final before = apfelItem();
        final app = await openReplace(tester, foods: [server]);
        await typeSearch(tester, name.split(',').first);
        await tapRowName(tester, name);

        expect(find.byKey(genericValuesPageKey), findsOneWidget);
        final text = _textsIn(find.byKey(genericValuesPageKey));
        for (final part in [
          name,
          unit,
          kcal,
          fat,
          carbs,
          protein,
          'Ersetzen',
        ]) {
          expect(text, contains(part));
        }
        expect(
          [kcal, fat, carbs, protein].map(text.indexOf).toList(),
          orderedEquals(
            [kcal, fat, carbs, protein].map(text.indexOf).toList()..sort(),
          ),
          reason: 'kcal, F, KH, E in this order',
        );
        expect(sheetBelow, findsOneWidget, reason: 'the sheet stays below');
        expect(app.vorrat.items, [before]);
        for (final not in ['Planen', 'Ins Tagebuch']) {
          expect(find.text(not), findsNothing);
        }
        expect(
          find.byKey(const Key('receipt_review_manual_name_field')),
          findsNothing,
          reason: 'no product form for a generic food',
        );
      });
    }

    searchTest('K72: F, KH and E stand in three different colours', (
      tester,
    ) async {
      await openReplace(tester, foods: [serverBanane]);
      await typeSearch(tester, 'Banane');
      await tapRowName(tester, 'Banane');

      final colors = {
        _colorOf(tester, '0,4'),
        _colorOf(tester, '15,9'),
        _colorOf(tester, '1,3'),
      };
      expect(colors, hasLength(3));
      expect(colors, isNot(contains(null)));
    });

    searchTest('K72: a generic own pack and a generic food from "Zuletzt" '
        'open the same page', (tester) async {
      final pack = await stockedGeneric(
        serverBanane,
        name: 'Banane',
        amount: const GenericFoodPieces(3, 120),
      );
      final eaten = await eatenBefore(
        serverMilch35,
        name: 'Milch, 3,5 % Fett',
        grams: 200,
      );
      await openReplace(
        tester,
        others: [pack, eaten],
        foods: [serverBanane, serverMilch35],
      );
      await typeSearch(tester, 'Banane');
      await tapRowName(tester, 'Banane');
      expect(find.byKey(genericValuesPageKey), findsOneWidget, reason: 'pack');
      await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
      await settle(tester);

      await typeSearch(tester, '');
      await tapRowName(tester, 'Milch, 3,5 % Fett');
      expect(
        find.byKey(genericValuesPageKey),
        findsOneWidget,
        reason: 'recent',
      );
    });

    for (final way in ['the back arrow', 'the phone back']) {
      searchTest('K72: $way: the sheet shows again with its text and hits, '
          'the item unchanged', (tester) async {
        final before = apfelItem();
        final app = await openReplace(tester, foods: [serverBanane]);
        await typeSearch(tester, 'Banane');
        await tapRowName(tester, 'Banane');

        if (way == 'the back arrow') {
          await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
          await settle(tester);
        } else {
          await phoneBack(tester);
        }

        expect(find.byKey(genericValuesPageKey), findsNothing);
        expect(sheet, findsOneWidget);
        expect(fieldText(tester), 'Banane');
        expect(rowOf('Banane'), findsOneWidget);
        expect(app.vorrat.items, [before]);
      });
    }

    searchTest('K72: "Ersetzen" closes the page and the sheet; the item is '
        'the generic food Banane, private, no editor', (tester) async {
      final app = await openReplace(tester, foods: [serverBanane]);
      await typeSearch(tester, 'Banane');
      await tapRowName(tester, 'Banane');
      await tapErsetzen(tester);

      final item = app.itemOf('apfel-1');
      expect(item.name, 'Banane');
      expect(item.genericFood, isNotNull);
      expect(item.staysPrivate, isTrue);
      expect(find.byKey(genericValuesPageKey), findsNothing);
      expect(sheet, findsNothing);
      expect(find.text('Rückgängig'), findsNothing);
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
      await typeSearch(tester, 'Apfel');
      await tapRowName(tester, 'Apfel');
      await tapErsetzen(tester);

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
      await typeSearch(tester, 'Banane');
      await tapRowName(tester, 'Banane');
      await tapErsetzen(tester);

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

    searchTest('K73: an item whose amount cannot be known: "Ersetzen" first '
        'asks "Wie viel Banane?"; closing it shows the values page again', (
      tester,
    ) async {
      final unknown = _withoutAmount();
      final app = await openReplace(
        tester,
        item: unknown,
        foods: [serverBanane],
      );
      await typeSearch(tester, 'Banane');
      await tapRowName(tester, 'Banane');
      await tapErsetzen(tester);

      expect(find.text('Wie viel Banane?'), findsOneWidget);
      expect(sheetBelow, findsOneWidget, reason: 'nothing closed yet');
      expect(app.vorrat.items, [unknown], reason: 'nothing handed back');

      await phoneBack(tester);
      expect(find.text('Wie viel Banane?'), findsNothing);
      expect(find.byKey(genericValuesPageKey), findsOneWidget);
      expect(app.vorrat.items, [unknown]);
    });
  });
}
