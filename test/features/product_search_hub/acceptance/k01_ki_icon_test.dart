import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'search_hub_harness.dart';

const _aiKey = Key('product_search_hub_search_ai_action');
const _createKey = Key('product_search_hub_search_create_own_action');

/// Changed by #940 (K13): "Erstellen" is now "Selbst eintragen".
void _expectKiAndCreate() {
  expect(
    find.text('Mit KI schätzen'),
    findsOneWidget,
    reason: 'the action "Mit KI schätzen" shows',
  );
  expect(find.text('Selbst eintragen'), findsOneWidget);
  expectKiIcon(find.byKey(_aiKey), mustNot: [Icons.edit_note_rounded]);
  final create = find.byKey(_createKey);
  expect(
    find.descendant(of: create, matching: find.byKey(kiIconKey)),
    findsNothing,
    reason: '"Selbst eintragen" shows a different icon than "Mit KI schätzen"',
  );
  expect(
    iconsIn(create),
    isNotEmpty,
    reason: '"Selbst eintragen" shows an icon',
  );
}

void main() {
  testWidgets('K1: search for the Vorrat, "KI" shows the KI icon', (
    tester,
  ) async {
    await openSearchHub(tester, const ProductSearchHubRouteArgs.inventory());
    _expectKiAndCreate();
  });

  testWidgets('K1: search for the diary, "KI" shows the KI icon', (
    tester,
  ) async {
    await openSearchHub(tester, const ProductSearchHubRouteArgs.diary());
    _expectKiAndCreate();
  });

  testWidgets('K1: search that returns a food (selection), "KI" icon', (
    tester,
  ) async {
    await openSearchHub(
      tester,
      ProductSearchHubRouteArgs.selection(
        item: InventoryItem.create(
          id: 'line',
          name: 'Milch',
          entryDate: DateTime.utc(2026, 11),
          storeName: 'Aldi',
          quantity: 1,
        ),
      ),
    );
    _expectKiAndCreate();
  });

  testWidgets('K1: pick a food for a meal (mealFood), "KI" shows the icon', (
    tester,
  ) async {
    await openSearchHub(
      tester,
      const ProductSearchHubRouteArgs(mode: ProductSearchHubMode.mealFood),
    );
    _expectKiAndCreate();
  });
}
