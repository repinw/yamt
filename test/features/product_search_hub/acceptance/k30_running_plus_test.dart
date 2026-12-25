// K30, K32, K53 (review 2026-12-25, proposal, user may object): a plus (or a
// tapped row while collecting) that still looks up its food, for example the
// barcode of a brand hit in the Vorrat (S37), is not lost. While the lookup
// runs the save button of the bar and "Ins Tagebuch" and "Planen" of the list
// cannot be tapped; when it ends, with packs, without a food or with an
// error, they work again. Nothing new shows for it.
import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_same_food_service.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';

import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const _heldCode = '4000000000099';

/// The lookup of the Vorrat by barcode: [_heldCode] is held back until the
/// test lets it go, every other barcode finds nothing at once.
class _HeldVorrat extends Fake implements InventorySameFoodService {
  final held = Completer<List<InventoryItem>>();

  @override
  Future<List<InventoryItem>> loadPacksWithBarcode(String? barcode) async {
    return barcode == _heldCode ? await held.future : const <InventoryItem>[];
  }
}

Future<CollectApp> _open(WidgetTester tester, _HeldVorrat vorrat) async {
  final app = await openCollecting(
    tester,
    essen,
    hits: [
      foodHit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
      foodHit(
        'Skyr',
        brand: 'Milbona',
        code: _heldCode,
        serving: 150,
        nutrition: fullLabel(63),
      ),
    ],
    moreOverrides: <Override>[
      inventorySameFoodServiceProvider.overrideWithValue(vorrat),
    ],
  );
  await typeSearch(tester, 'Apfel');
  await collect(tester, 'Vergro');
  await typeSearch(tester, 'Skyr');
  return app;
}

/// Whether every button that holds [text] is enabled (or disabled).
void _expectButtons(Finder text, {required bool enabled, String? reason}) {
  expect(text, findsWidgets, reason: 'the buttons stand there');
  for (final element in text.evaluate()) {
    final button = find.ancestor(
      of: find.byWidget(element.widget),
      matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
    );
    expect(button, findsOneWidget);
    final onPressed =
        (button.evaluate().single.widget as ButtonStyleButton).onPressed;
    expect(onPressed != null, enabled, reason: reason);
  }
}

Finder get _save => find.textContaining('Ins Tagebuch');

void main() {
  searchTest('K30: while the plus on a brand hit looks up the Vorrat, the '
      'save button of the bar cannot be tapped and saving starts nothing', (
    tester,
  ) async {
    final vorrat = _HeldVorrat();
    final app = await _open(tester, vorrat);
    await tester.tap(plusOf('Milbona'));
    await settle(tester);

    expect(barOf(1), findsWidgets, reason: 'only Apfel is collected so far');
    _expectButtons(
      _save,
      enabled: false,
      reason: 'the bar cannot save while the plus still looks up',
    );
    await tester.tap(_save.first, warnIfMissed: false);
    await settle(tester);

    expect(app.diary.entries, isEmpty, reason: 'nothing is saved');
    expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'search stays');

    vorrat.held.complete(const []);
    await settle(tester);
    expect(barOf(2), findsWidgets, reason: 'Skyr joined');
    _expectButtons(_save, enabled: true);
    await tester.tap(_save.first);
    await settle(tester);

    expect(app.diary.entries.map((e) => e.name).toSet(), {
      'Apfel',
      'Skyr',
    }, reason: 'both foods are saved');
  });

  searchTest('K30: when the lookup fails, the button works again (S58)', (
    tester,
  ) async {
    final vorrat = _HeldVorrat();
    final app = await _open(tester, vorrat);
    await tester.tap(plusOf('Milbona'));
    await settle(tester);
    _expectButtons(_save, enabled: false);

    vorrat.held.completeError(StateError('Vorrat cannot be read'));
    await settle(tester);
    _expectButtons(_save, enabled: true);
    expect(barOf(2), findsWidgets, reason: 'Skyr joins as a new food');
    await tester.tap(_save.first);
    await settle(tester);

    expect(app.diary.entries.map((e) => e.name).toSet(), {
      'Apfel',
      'Skyr',
    }, reason: 'both foods are saved');
  });

  searchTest('K30: a tapped row while collecting looks up too: the button '
      'cannot be tapped until it ended', (tester) async {
    final vorrat = _HeldVorrat();
    final app = await _open(tester, vorrat);
    await tester.tap(rowOf('Milbona'));
    await tester.pump(const Duration(milliseconds: 300));

    _expectButtons(_save, enabled: false);
    await tester.tap(_save.first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(app.diary.entries, isEmpty);

    vorrat.held.complete(const []);
    await settle(tester);
  });

  searchTest('K30, K53: with the list open, "Ins Tagebuch" and "Planen" cannot '
      'be tapped until the lookup ended, then the list holds both', (
    tester,
  ) async {
    final vorrat = _HeldVorrat();
    await _open(tester, vorrat);
    await tester.tap(plusOf('Milbona'));
    await settle(tester);
    await openList(tester, 1);

    _expectButtons(_save, enabled: false, reason: 'Ins Tagebuch');
    _expectButtons(find.text('Planen'), enabled: false, reason: 'Planen');

    vorrat.held.complete(const []);
    await settle(tester);
    expect(find.text('Skyr'), findsWidgets, reason: 'the list holds Skyr');
    expect(find.text('Apfel'), findsWidgets, reason: 'and Apfel');
    _expectButtons(_save, enabled: true);
    _expectButtons(find.text('Planen'), enabled: true);
  });

  // K24 (review 2026-12-25): the bar names the food taken last as ITS row
  // showed it. A tapped row whose lookup still runs takes nothing yet.
  Future<_HeldVorrat> openWhileRowLooksUp(WidgetTester tester) async {
    final vorrat = _HeldVorrat();
    await openCollecting(
      tester,
      essen,
      hits: [
        foodHit(
          'Birne',
          brand: 'Pomona',
          serving: 145,
          nutrition: fullLabel(55),
        ),
        foodHit(
          'Skyr',
          brand: 'Vergro',
          code: _heldCode,
          serving: 150,
          nutrition: fullLabel(63),
        ),
        foodHit(
          'Apfel',
          brand: 'Gutfried',
          serving: 90,
          nutrition: fullLabel(58),
        ),
      ],
      moreOverrides: <Override>[
        inventorySameFoodServiceProvider.overrideWithValue(vorrat),
      ],
    );
    await typeSearch(tester, 'Birne');
    await collect(tester, 'Pomona');
    await typeSearch(tester, 'Skyr');
    await tester.tap(rowOf('Vergro'));
    await tester.pump(const Duration(milliseconds: 300));
    await typeSearch(tester, 'Apfel');
    await tester.tap(plusOf('Gutfried'));
    await settle(tester);
    expect(barOf(2), findsWidgets, reason: 'Apfel joined at once');
    expect(
      find.text(barText('Gutfried', '90 g')),
      findsOneWidget,
      reason: 'the bar names Gutfried, the food taken last',
    );
    vorrat.held.complete(const []);
    await settle(tester);
    expect(find.text('Hinzufügen'), findsOneWidget, reason: 'the page opened');
    return vorrat;
  }

  final inTheBar = find.descendant(
    of: find.byType(ProductSearchCollectionBar),
    matching: find.textContaining('Vergro'),
  );

  searchTest('K24: the page of a row tap closed with back: the bar still names '
      'Gutfried, never Vergro', (tester) async {
    await openWhileRowLooksUp(tester);
    await backOutOfFoodPage(tester);

    expect(barOf(2), findsWidgets, reason: 'nothing came from the page');
    expect(find.text(barText('Gutfried', '90 g')), findsOneWidget);
    expect(inTheBar, findsNothing, reason: 'Vergro stands nowhere in the bar');
  });

  searchTest('K24: the page of the row tap confirmed with "Hinzufügen": count '
      '3, the bar names Vergro', (tester) async {
    await openWhileRowLooksUp(tester);
    await tester.tap(find.text('Hinzufügen'));
    await settle(tester);

    expect(barOf(3), findsWidgets, reason: 'Vergro joined');
    expect(inTheBar, findsOneWidget, reason: 'the bar names Vergro');
    expect(find.textContaining('Gutfried, '), findsNothing);
  });
}
