// K29 for generic foods in the ways in that hand a food back: Beleg returns
// at once, "Produkt ersetzen" asks the short question (K72, user 2026-12-24,
// "ich nehme c") and returns one pack of the replaced food at its "Ersetzen",
// in the same unit (GF9: "the amount stays 1000 g"). No product editor and no
// page opens, and the food stays a generic food (inventory GF6).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'replace_sheet_support.dart'
    show replaceQuestion, tapQuestionErsetzen, tapRowName;
import 'search_hub_scenario.dart';

/// A food of the Vorrat that names no amount at all.
InventoryItem _withoutAmount() => InventoryItem.create(
  id: 'ohne-menge',
  name: 'Etwas',
  entryDate: DateTime.utc(2026, 12, 20),
  storeName: 'Aldi',
  quantity: 1,
);

ProductSearchHubRouteArgs _swap(InventoryItem replaced) =>
    ProductSearchHubRouteArgs.selection(item: replaced, replacesProduct: true);

void main() {
  group('K29 Beleg', () {
    searchTest('K29: Beleg: a tap on Apfel returns the generic food Apfel at '
        'once, and no editor opens', (tester) async {
      final handed = await openToPick(
        tester,
        beleg('APFEL LOSE'),
        foods: [serverApfel],
      );
      await typeSearch(tester, 'Apfel');
      await tapName(tester, 'Apfel');

      expect(handed.closed, isTrue, reason: 'the page returned at once');
      expect(handed.food!.item.name, 'Apfel');
      expect(handed.food!.item.genericFood?.id, 'apfel');
      expect(
        find.byKey(const Key('receipt_review_manual_name_field')),
        findsNothing,
        reason: 'no editor or page was pushed',
      );
    });

    searchTest('K29: Beleg: Mehl returns at once too, the question for an '
        'amount does not come', (tester) async {
      final handed = await openToPick(
        tester,
        beleg('MEHL 1KG'),
        foods: [serverMehl],
      );
      await typeSearch(tester, 'Mehl');
      await tapName(tester, 'Mehl');

      expect(find.text('Wie viel Mehl?'), findsNothing);
      expect(handed.closed, isTrue);
      expect(handed.food!.item.genericFood?.id, 'mehl');
    });

    searchTest('K29 (GF6): Beleg: Apfel from "Zuletzt" returns as a generic '
        'food, with no editor', (tester) async {
      final handed = await openToPick(
        tester,
        beleg('APFEL LOSE'),
        vorrat: [await eatenBefore(serverApfel, name: 'Apfel', grams: 150)],
        foods: [serverApfel],
      );
      await typeSearch(tester, '');
      await tapName(tester, 'Apfel');

      expect(
        find.byKey(const Key('receipt_review_manual_name_field')),
        findsNothing,
        reason: 'no editor or page was pushed',
      );
      expect(handed.closed, isTrue);
      expect(handed.food!.item.genericFood?.id, 'apfel');
    });
  });

  group('K29 "Produkt ersetzen"', () {
    searchTest('K29: Reis, roh of 1000 g swapped for Apfel: one pack, 1000 g', (
      tester,
    ) async {
      final replaced = vorratFood('Reis', left: 1000);
      final handed = await openToPick(
        tester,
        _swap(replaced),
        vorrat: [replaced],
        foods: [serverApfel],
      );
      await typeSearch(tester, 'Apfel');
      await tapName(tester, 'Apfel');
      expect(handed.closed, isFalse, reason: 'the pick hands nothing back');
      expect(replaceQuestion, findsOneWidget, reason: 'the question opens');
      await tapQuestionErsetzen(tester);

      final item = handed.food!.item;
      expect(item.genericFood?.id, 'apfel');
      expect(item.amountUnit, InventoryAmountUnit.gram);
      expect(item.initialAmount, 1000);
    });

    searchTest('K29: 6 pieces swapped for Apfel stay 6 pieces of 125 g', (
      tester,
    ) async {
      final replaced = vorratFood(
        'Birnen',
        left: 6,
        unit: InventoryAmountUnit.piece,
      );
      final handed = await openToPick(
        tester,
        _swap(replaced),
        vorrat: [replaced],
        foods: [serverApfel],
      );
      await typeSearch(tester, 'Apfel');
      await tapName(tester, 'Apfel');
      expect(handed.closed, isFalse, reason: 'the pick hands nothing back');
      expect(replaceQuestion, findsOneWidget, reason: 'the question opens');
      await tapQuestionErsetzen(tester);

      final item = handed.food!.item;
      expect(item.amountUnit, InventoryAmountUnit.piece);
      expect(item.initialAmount / item.amountScale, 6);
      expect(item.servingQuantity, 125);
    });

    searchTest('K29 (K73): a food of the Vorrat without an amount swapped '
        'for Apfel asks "Wie viel Apfel?" after "Ersetzen", never takes 1 '
        'piece of 125 g', (tester) async {
      final replaced = _withoutAmount();
      final handed = await openToPick(
        tester,
        _swap(replaced),
        vorrat: [replaced],
        foods: [serverApfel],
      );
      await typeSearch(tester, 'Apfel');
      await tapName(tester, 'Apfel');
      expect(handed.closed, isFalse, reason: 'the pick hands nothing back');
      expect(replaceQuestion, findsOneWidget, reason: 'the question opens');
      await tapQuestionErsetzen(tester);

      expect(find.text('Wie viel Apfel?'), findsOneWidget);
      expect(handed.closed, isFalse, reason: 'it waits for the answer');
    });

    searchTest('K29: a food of the Vorrat without an amount swapped for '
        'Mehl asks "Wie viel Mehl?", "500 g" is the answer', (tester) async {
      final replaced = _withoutAmount();
      final handed = await openToPick(
        tester,
        _swap(replaced),
        vorrat: [replaced],
        foods: [serverMehl],
      );
      await typeSearch(tester, 'Mehl');
      await tapName(tester, 'Mehl');
      expect(handed.closed, isFalse, reason: 'the pick hands nothing back');
      expect(replaceQuestion, findsOneWidget, reason: 'the question opens');
      await tapQuestionErsetzen(tester);

      expect(find.text('Wie viel Mehl?'), findsOneWidget);
      expect(handed.closed, isFalse, reason: 'it waits for the answer');
      await tester.tap(find.text('500 g'));
      await settle(tester);

      final item = handed.food!.item;
      expect(item.amountUnit, InventoryAmountUnit.gram);
      expect(item.initialAmount, 500);
    });

    searchTest('K29 (GF6): swapping for Apfel from "Zuletzt" returns a '
        'generic food, with no editor', (tester) async {
      final replaced = vorratFood('Reis', left: 1000);
      final handed = await openToPick(
        tester,
        _swap(replaced),
        vorrat: [
          replaced,
          await eatenBefore(serverApfel, name: 'Apfel', grams: 150),
        ],
        foods: [serverApfel],
      );
      await typeSearch(tester, '');
      await tapName(tester, 'Apfel');
      expect(handed.closed, isFalse, reason: 'the pick hands nothing back');
      expect(replaceQuestion, findsOneWidget, reason: 'the question opens');
      await tapQuestionErsetzen(tester);

      expect(handed.closed, isTrue);
      expect(handed.food!.item.genericFood?.id, 'apfel');
    });

    searchTest('K29 (S47): the own pack Apfel (a generic food in the Vorrat) '
        'asks the question, its "Ersetzen" replaces; no product editor', (
      tester,
    ) async {
      final replaced = vorratFood('Reis', left: 1000);
      final handed = await openToPick(
        tester,
        _swap(replaced),
        vorrat: [
          replaced,
          await stockedGeneric(
            serverApfel,
            name: 'Apfel',
            amount: const GenericFoodPieces(3, 125),
          ),
        ],
        foods: [serverApfel],
      );
      await typeSearch(tester, 'Apfel');
      await tapRowName(tester, 'Apfel');
      expect(handed.closed, isFalse, reason: 'the pick hands nothing back');
      expect(
        find.byKey(const Key('receipt_review_manual_name_field')),
        findsNothing,
        reason: 'no editor or page was pushed',
      );
      expect(replaceQuestion, findsOneWidget, reason: 'the question opens');
      await tapQuestionErsetzen(tester);

      expect(handed.closed, isTrue);
      expect(handed.food!.item.genericFood?.id, 'apfel');
    });
  });
}
