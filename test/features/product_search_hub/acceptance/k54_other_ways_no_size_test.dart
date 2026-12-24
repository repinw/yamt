// K54: the eaten amount is nowhere a package size. "Birne" by Babylove was
// eaten with 100 g in Essen; a tap on its "Zuletzt" row in Beleg, in
// "Produkt ersetzen" and in Kombinieren hands over a food without a size.
import 'dart:async';

import 'package:flutter/widgets.dart' show EditableText, Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'a2_support.dart';
import 'collect_scenario.dart';
import 'generic_pick_scenario.dart' show Handed;
import 'r3_rows_helpers.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

/// Eats Babylove's Birne in Essen, then opens [args] over the same Vorrat and
/// returns what the page will hand back.
Future<Handed> _openAfterEating(
  WidgetTester tester,
  ProductSearchHubRouteArgs args,
) async {
  final first = await openCollecting(
    tester,
    essen,
    hits: [
      foodHit(
        'Birne',
        brand: 'Babylove',
        size: '190 g',
        nutrition: fullLabel(48),
      ),
    ],
  );
  await typeSearch(tester, 'Birne');
  await collect(tester, 'Babylove');
  await tester.tap(find.text('Ins Tagebuch'));
  await settle(tester);
  expect(first.diary.entries, hasLength(1), reason: 'the food was eaten');

  final routes = PushedRoutes();
  await openCollecting(
    tester,
    args,
    vorratOverride: first.vorrat,
    routes: routes,
  );
  final handed = Handed(routes);
  unawaited(
    routes.pushed.last.popped.then((value) {
      handed
        ..closed = true
        ..value = value;
    }),
  );
  return handed;
}

Future<void> _tapZuletzt(WidgetTester tester) async {
  // The field is empty: the start shows "Zuletzt".
  await typeSearch(tester, '');
  final row = rowWith('Babylove', or: 'Birne');
  expect(row, findsOneWidget, reason: '"Zuletzt" holds the food');
  // A food made only for eating has no size behind its name in any way (A2).
  final title = titleOf(tester, row, ['Babylove', 'Birne']);
  expect(title, isNot(contains('·')), reason: 'no size in "$title"');
  expect(title, isNot(anyOf(contains('100 g'), contains('190 g'))));
  expect(
    endOf(tester, row, ['Babylove', 'Birne']),
    '',
    reason: 'no package size at the right end either (K50, K54)',
  );
  await tester.tap(find.descendant(of: row, matching: find.byType(Text)).first);
  await settle(tester);
}

const _weightField = Key('receipt_review_manual_weight_field');

/// The text of the package size field of the product form.
String _packageSize(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(_weightField),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

void _expectFormWithoutEatenAmount(WidgetTester tester, {String? weight}) {
  expect(
    find.byKey(const Key('receipt_review_manual_name_field')),
    findsOneWidget,
    reason: 'a tap on the brand product opens the product form (K29)',
  );
  final size = _packageSize(tester);
  expect(size, isNot(contains('100')), reason: 'the eaten 100 g is no size');
  if (weight == null) {
    expect(size, isEmpty, reason: 'the package size field is empty');
  } else {
    expect(size, contains(weight));
  }
}

void main() {
  searchTest('K54: Beleg, a tap on "Zuletzt" Birne Babylove: the form opens '
      'with an empty package size, never 100 g', (tester) async {
    await _openAfterEating(tester, beleg('BIRNE BABYLOVE'));
    await _tapZuletzt(tester);
    _expectFormWithoutEatenAmount(tester);
  });

  searchTest('K54: Beleg, the receipt line names 190 g: the form shows that '
      'weight, not 100 g', (tester) async {
    // The picker passes the weight of the line; the app reads none from the
    // name.
    await _openAfterEating(
      tester,
      ProductSearchHubRouteArgs.selection(
        item: InventoryItem.create(
          id: 'line',
          name: 'BIRNE BABYLOVE 190G',
          ocrName: 'BIRNE BABYLOVE 190G',
          weight: '190 g',
          entryDate: DateTime.utc(2026, 11),
          storeName: 'Aldi',
          quantity: 1,
        ),
      ),
    );
    await _tapZuletzt(tester);
    _expectFormWithoutEatenAmount(tester, weight: '190');
  });

  searchTest('K54: "Produkt ersetzen": the form opens with an empty package '
      'size, never 100 g', (tester) async {
    await _openAfterEating(
      tester,
      ProductSearchHubRouteArgs.selection(
        replacesProduct: true,
        item: InventoryItem.create(
          id: 'ohne-menge',
          name: 'Etwas',
          entryDate: DateTime.utc(2026, 12, 20),
          storeName: 'Aldi',
          quantity: 1,
        ),
      ),
    );
    await _tapZuletzt(tester);
    _expectFormWithoutEatenAmount(tester);
  });

  searchTest('K54: Kombinieren, a tap on "Zuletzt" Birne Babylove: 100 g is '
      'not offered as a pack and not handed over as a size', (tester) async {
    final handed = await _openAfterEating(tester, ways['Kombinieren']!);
    await _tapZuletzt(tester);

    expect(find.text('100 g'), findsNothing);
    if (find.byKey(_weightField).evaluate().isNotEmpty) {
      expect(_packageSize(tester), isNot(contains('100')));
    }
    if (handed.food case final result?) {
      expect(result.item.weight, isNull);
      expect(result.globalPackageWeight, isNull);
    }
  });
}
