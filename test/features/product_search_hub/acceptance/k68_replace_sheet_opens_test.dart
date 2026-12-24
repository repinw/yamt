// K68, K70 (#940, round 4, part B): "Produkt ersetzen" opens the new search as
// a sheet, filled in with the item's name; the item replaced never stands in
// it as a food to pick.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

const _barcodeB = '4056489123456';

InventoryItem _skyrMilbona() => vorratFood(
  'Skyr',
  brand: 'Milbona',
  barcode: _barcodeB,
  weight: '500 g',
  id: 'skyr-1',
);

OffProductSearchResult _skyrMilbonaHit() => hit(
  'Skyr',
  brand: 'Milbona',
  size: '500 g',
  code: _barcodeB,
  nutrition: label(kcal: 63, fat: 0.2, carbs: 4, protein: 11),
);

InventoryItem _picked(InventoryItem item) =>
    item.copyWith(origin: InventoryItemOrigin.manualAdd);

void main() {
  setUpAll(loadAppFonts);

  searchTest('K68: the sheet opens at once with "Apfel" in the field, its '
      'hits there, the keyboard closed', (tester) async {
    await openReplace(tester, foods: [serverApfel], hits: [skyrMilprima()]);

    expect(sheet, findsOneWidget);
    expect(find.byKey(replaceSheetHandleKey), findsOneWidget);
    expect(replaceSheetBackButton, findsOneWidget);
    expect(find.bySemanticsLabel('Zurück'), findsOneWidget);
    // The dimmed strip is named "Schließen" too, so only the sheet counts.
    expect(
      find.descendant(of: sheet, matching: find.bySemanticsLabel('Schließen')),
      findsNothing,
    );
    expect(fieldText(tester), 'Apfel');
    expect(rowOf('Apfel'), findsOneWidget, reason: 'the hits are there');
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(searchFieldKey),
              matching: find.byType(EditableText),
            ),
          )
          .focusNode
          .hasFocus,
      isFalse,
      reason: 'S32: the keyboard is closed',
    );
    expect(find.text('Mit KI schätzen'), findsOneWidget);
    expect(find.text('Selbst eintragen'), findsOneWidget);
  });

  searchTest('K68: what must not be there', (tester) async {
    await openReplace(tester, foods: [serverApfel]);

    expect(find.text('Produkt auswählen'), findsNothing);
    expect(find.text('Produkt suchen oder Barcode scannen'), findsNothing);
    expect(find.text('Noch etwas?'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('dazunehmen')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Liste öffnen')), findsNothing);
    expect(
      find.descendant(of: sheet, matching: find.text('Produkt ersetzen')),
      findsNothing,
      reason: 'no second title above the field',
    );
  });

  searchTest('K68: emptied, the hint "Womit ersetzen?" and "Zuletzt" show; '
      'typed "skyr", the hits of skyr', (tester) async {
    await openReplace(
      tester,
      foods: [serverApfel],
      hits: [skyrMilprima()],
      others: [_picked(vorratFood('Birne', unit: InventoryAmountUnit.piece))],
    );

    await typeSearch(tester, '');
    expect(find.text('Womit ersetzen?'), findsOneWidget);
    expect(find.text('Zuletzt'), findsOneWidget);
    await typeSearch(tester, 'skyr');
    expect(rowHas('Milprima'), findsOneWidget);
  });

  for (final width in [360.0, 384.0]) {
    searchTest('K68: the hint stands on one line at ${width.round()} dp', (
      tester,
    ) async {
      await openReplace(tester, width: width, foods: [serverApfel]);
      await typeSearch(tester, '');

      final hint = find.text('Womit ersetzen?');
      expect(hint, findsOneWidget);
      final size = tester
          .renderObject<RenderParagraph>(hint)
          .text
          .style!
          .fontSize!;
      expect(
        tester.getSize(hint).height,
        lessThan(size * 2),
        reason: 'one line, not two',
      );
    });
  }

  group('K70 the item replaced is not a food to pick', () {
    searchTest('K70: nothing else named Apfel: no own pack "Apfel", the '
        'generic one has no stock text', (tester) async {
      await openReplace(tester, foods: [serverApfel], hits: [skyrMilprima()]);

      expect(find.textContaining(' da'), findsNothing);
      expect(rowOf('Apfel'), findsOneWidget, reason: 'the generic row only');
    });

    searchTest('K70: another item "Apfel" of 3 Stück: its stock shows, not '
        '4 Stück', (tester) async {
      await openReplace(
        tester,
        foods: [serverApfel],
        others: [
          vorratFood(
            'Apfel',
            id: 'apfel-2',
            left: 3,
            unit: InventoryAmountUnit.piece,
          ),
        ],
      );

      expect(find.textContaining('3 Stück da'), findsOneWidget);
      expect(find.textContaining('4 Stück da'), findsNothing);
      expect(find.textContaining('1 Stück da'), findsNothing);
    });

    searchTest('K70: an item "Apfelmus" of 710 g stays an own pack', (
      tester,
    ) async {
      await openReplace(
        tester,
        foods: [serverApfel],
        others: [vorratFood('Apfelmus', left: 710, weight: '710 g')],
      );

      expect(rowOf('Apfelmus'), findsOneWidget);
      expect(find.textContaining('710 g da'), findsOneWidget);
      expect(
        stockOf(tester, rowOf('Apfelmus'), ['Apfelmus']),
        '710 g da',
        reason: 'the stock text at the right end of line 1 (K50)',
      );
      expect(
        endOf(tester, rowOf('Apfelmus'), ['Apfelmus']),
        '710 g',
        reason: 'the pack size at the right end of line 2 (K50, K70)',
      );
    });

    searchTest('K70: "Skyr" Milbona with barcode B: no own pack, the brand '
        'hit stands without a stock text', (tester) async {
      await openReplace(
        tester,
        item: _skyrMilbona(),
        hits: [_skyrMilbonaHit()],
      );

      expect(rowHas('Milbona'), findsOneWidget, reason: 'the brand hit, once');
      expect(find.textContaining(' da'), findsNothing);
    });

    searchTest('K70: the code of barcode B: none of the hits is an own '
        'pack, none says "da"', (tester) async {
      await openReplace(
        tester,
        item: _skyrMilbona(),
        off: FakeOffProductSearchRepository(
          barcodeResults: [_skyrMilbonaHit()],
        ),
      );
      await typeSearch(tester, _barcodeB);

      expect(rowHas('Milbona'), findsOneWidget);
      expect(find.textContaining(' da'), findsNothing);
    });

    searchTest('K70: the generic food Apfel itself: no own pack, the '
        'generic row from the server stands there', (tester) async {
      final generic = await stockedGeneric(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(1, 125),
      );
      await openReplace(tester, item: generic, foods: [serverApfel]);

      expect(rowOf('Apfel'), findsOneWidget);
      expect(find.textContaining(' da'), findsNothing);
    });

    searchTest('K70: "Zuletzt" without the Apfel replaced', (tester) async {
      await openReplace(
        tester,
        item: _picked(apfelItem()),
        foods: [serverApfel],
      );
      await typeSearch(tester, '');

      expect(rowOf('Apfel'), findsNothing);
      expect(find.textContaining('1 Stück da'), findsNothing);
    });

    searchTest('K70: "Zuletzt" with another Apfel of 3 Stück', (tester) async {
      await openReplace(
        tester,
        item: _picked(apfelItem()),
        others: [
          _picked(
            vorratFood(
              'Apfel',
              id: 'apfel-2',
              left: 3,
              unit: InventoryAmountUnit.piece,
            ),
          ),
        ],
      );
      await typeSearch(tester, '');

      expect(find.textContaining('3 Stück da'), findsOneWidget);
      expect(find.textContaining('4 Stück da'), findsNothing);
    });
  });
}
