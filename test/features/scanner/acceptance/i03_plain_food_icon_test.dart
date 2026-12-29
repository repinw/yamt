// I3 (scanner, #967): the card of the assigned product, in the sheet that
// opens when I tap the line, shows a known icon or the letter in place of the
// green box; a plain food shows the icon of its list, after an own choice and
// before the icon of a same-named item. The pick is the result of the search
// page, mapped the way the app maps it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/data/adapters/yamt_receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_matched_product_card.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_review_item_card.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../inventory/support/generic_food_server_examples.dart';
import '../../inventory/support/generic_food_ways_support.dart'
    show plainFoodResult;
import '../fakes/fake_receipt_manual_product_picker.dart';
import 'acceptance_harness.dart';

const _printed = 'AEPFEL BOSK. LOSE';

/// The own choices of the household, in memory.
class _Choices extends ItemIconChoiceRepository {
  new(this.choices) : super(firestore: null);

  final Map<String, String> choices;

  @override
  Stream<Map<String, String>> watchChoices({required bool isPrivate}) =>
      Stream.value(isPrivate ? const {} : choices);
}

InventoryItem _vorrat(String name, String icon) => withStoredIcon(
  InventoryItem.create(
    id: 'vorrat-$name',
    name: name,
    entryDate: DateTime.utc(2026, 11),
    storeName: 'REWE',
    quantity: 1,
  ),
  icon,
);

Future<ProductCandidate> _apfel({required bool listHasIcon}) async {
  final candidate = YamtReceiptManualProductPicker.mapResultToCandidate(
    await plainFoodResult(
      serverApfel,
      name: 'Apfel',
      amount: const GenericFoodMeasure(100),
    ),
  );
  return listHasIcon ? candidate : candidate.copyWith(iconName: null);
}

/// The app with the one printed line, the picker answering `picked`, and
/// the icon server that would answer for every name: a send would show.
class _World {
  new(this.picked, {String printed = _printed})
    : server = FakeItemIconServer(
        answers: {
          'Apfel': 'butter',
          'H-Milch 3,5 %': 'butter',
          'Milchreis': 'butter',
          printed: 'butter',
        },
      ),
      picker = FakeReceiptManualProductPicker()..nextResult = picked {
    h = AcceptanceHarness()
      ..extraOverrides = [
        iconServerOverride(server),
        receiptManualProductPickerProvider.overrideWithValue(picker),
      ]
      ..aiReads(lines: [(id: 'l1', raw: printed, name: null)]);
  }

  final ProductCandidate picked;
  final FakeItemIconServer server;
  final FakeReceiptManualProductPicker picker;
  late final AcceptanceHarness h;

  Future<void> open(
    WidgetTester tester, {
    String? ownChoiceFor,
    String? ownChoice,
  }) async {
    await h.pump(tester);
    if (ownChoiceFor != null && ownChoice != null) {
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
          .read(itemIconsProvider.notifier)
          .useChoices(
            _Choices({KnownItemIcons.keyOf(ownChoiceFor): ownChoice}),
          );
      await tester.pumpAndSettle();
    }
    await h.scan(tester);
  }

  /// "Produkt suchen" on the line, the pick; the sheet closes.
  Future<void> pick(WidgetTester tester) async {
    await tester.tap(find.byType(ReceiptReviewItemCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Produkt suchen'));
    await tester.pumpAndSettle();
    expect(picker.recordedQueries, hasLength(1), reason: 'the pick ran');
    expect(h.line(tester, 'l1').matchedProduct?.name, picked.name);
  }

  /// "When I tap the line again": the sheet with the assigned product.
  Future<Finder> tapLineAgain(WidgetTester tester) async {
    await tester.tap(find.byType(ReceiptReviewItemCard));
    await tester.pumpAndSettle();
    final card = find.byType(ReceiptItemMatchedProductCard);
    expect(card, findsOneWidget, reason: 'the card of the assigned product');
    expect(find.text('Produkt wechseln'), findsOneWidget);
    return card;
  }

  void expectNothingSent() {
    expect(server.askedNames, isEmpty, reason: 'no name of the review is sent');
    expectOnlyNamesGoOut(server);
  }
}

typedef _Row = ({
  String label,
  String? vorratIcon,
  String? ownChoice,
  bool listHasIcon,
  String? shows,
});

const _rows = <_Row>[
  (
    label: 'nothing named "Apfel"',
    vorratIcon: null,
    ownChoice: null,
    listHasIcon: true,
    shows: 'apfel',
  ),
  (
    label: 'a Vorrat item "Apfel" with `banane`',
    vorratIcon: 'banane',
    ownChoice: null,
    listHasIcon: true,
    shows: 'apfel',
  ),
  (
    label: 'an own choice `kaese` for "Apfel"',
    vorratIcon: null,
    ownChoice: 'kaese',
    listHasIcon: true,
    shows: 'kaese',
  ),
  (
    label: 'nothing named "Apfel", the list gave no icon',
    vorratIcon: null,
    ownChoice: null,
    listHasIcon: false,
    shows: null,
  ),
  (
    label: 'a Vorrat item "Apfel" with `banane`, the list gave no icon',
    vorratIcon: 'banane',
    ownChoice: null,
    listHasIcon: false,
    shows: 'banane',
  ),
];

void main() {
  for (final row in _rows) {
    testWidgets('I3: ${row.label}: the card of "Apfel" shows '
        '${row.shows == null ? 'the letter "A"' : '`${row.shows}`'}, '
        'no name is sent', (tester) async {
      final world = _World(await _apfel(listHasIcon: row.listHasIcon));
      if (row.vorratIcon case final icon?) {
        world.h.inventory.items = [_vorrat('Apfel', icon)];
      }
      await world.open(tester, ownChoiceFor: 'Apfel', ownChoice: row.ownChoice);
      await world.pick(tester);

      final card = await world.tapLineAgain(tester);

      switch (row.shows) {
        case final icon?:
          expect(iconIn(card, icon), findsOneWidget, reason: 'at once');
          expect(letterIn(card, 'A'), findsNothing);
        case null:
          expect(letterIn(card, 'A'), findsOneWidget);
          expect(anyIconIn(card), findsNothing);
      }
      expect(find.byIcon(Icons.inventory_2_outlined), findsNothing);
      world.expectNothingSent();
    });
  }

  testWidgets('I3: the line itself keeps its status sign, also for a plain '
      'food', (tester) async {
    final world = _World(await _apfel(listHasIcon: true));
    await world.open(tester);

    await world.pick(tester);

    final line = find.byType(ReceiptReviewItemCard);
    expect(
      find.descendant(
        of: line,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
      reason: 'the status sign, on the picture of the product (B16)',
    );
    expect(iconIn(line, 'apfel'), findsOneWidget);
  });

  for (final saved in [
    (label: 'nothing named "Apfel"', vorratIcon: null),
    (label: 'a Vorrat item "Apfel" with `banane`', vorratIcon: 'banane'),
  ]) {
    testWidgets('I3: ${saved.label}: after the save the Vorrat item '
        '"Apfel" has `apfel`, and no name is sent', (tester) async {
      final world = _World(await _apfel(listHasIcon: true));
      if (saved.vorratIcon case final icon?) {
        world.h.inventory.items = [_vorrat('Apfel', icon)];
      }
      await world.open(tester);
      await world.pick(tester);

      await tester.tap(find.byKey(saveButtonKey));
      await tester.pumpAndSettle();

      final apples = world.h.inventory.items.where((i) => i.name == 'Apfel');
      expect(
        apples.any((item) => item.icon?.name == 'apfel'),
        isTrue,
        reason: 'the saved Vorrat item keeps the icon of the list (GF3)',
      );
      expect(world.server.askedNames, isNot(contains(_printed)));
      expect(world.server.askedNames, isNot(contains('Apfel')));
    });
  }

  testWidgets('I3: "H-Milch 3,5 %" without a picture, a Vorrat item of that '
      'name has `milch`: the card shows `milch`', (tester) async {
    final world = _World(
      const ProductCandidate(id: 'p-milch', name: 'H-Milch 3,5 %'),
      printed: 'H-MILCH 3,5%',
    );
    world.h.inventory.items = [_vorrat('H-Milch 3,5 %', 'milch')];
    await world.open(tester);
    await world.pick(tester);

    final card = await world.tapLineAgain(tester);

    expect(iconIn(card, 'milch'), findsOneWidget);
    expect(find.byIcon(Icons.inventory_2_outlined), findsNothing);
    world.expectNothingSent();
  });

  testWidgets('I3: "Milchreis" without a picture, nothing named so: the card '
      'shows the letter "M"', (tester) async {
    final world = _World(
      const ProductCandidate(id: 'p-reis', name: 'Milchreis'),
      printed: 'MILCHREIS',
    );
    await world.open(tester);
    await world.pick(tester);

    final card = await world.tapLineAgain(tester);

    expect(letterIn(card, 'M'), findsOneWidget);
    expect(anyIconIn(card), findsNothing);
    expect(find.byIcon(Icons.inventory_2_outlined), findsNothing);
    world.expectNothingSent();
  });
}
