// K74, K75, K76 (#940, round 4, part B; round 5, A2; user 2026-12-24, "ich
// nehme c"): form, scanner and AI page open above the sheet and "Ersetzen"
// (also the short question's) closes everything, the item's page too; an
// item that is partly used up
// cannot be replaced; errors show where I can see them.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_product_search_sources.dart';
import 'acceptance_harness.dart' show FixedEstimates, askTheAi;
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

const _editorClose = Key('receipt_review_manual_close_button');
const _editorKcal = Key('receipt_review_manual_kcal_field');
const _estimates = FixedEstimates();

/// A Vorrat that cannot be read, like a Firestore that is not reachable.
class _UnreadableVorrat extends FlakyVorrat {
  new() : super(const <InventoryItem>[]);

  @override
  Future<List<InventoryItem>> readAll() async {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat read failed');
  }

  @override
  Future<List<InventoryItem>> readRecentManualItems({
    required int limit,
  }) async {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat read failed');
  }

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat watch failed');
  }
}

void _expectBackInTheSheet(WidgetTester tester) {
  expect(sheet, findsOneWidget, reason: 'the sheet shows again');
  expect(fieldText(tester), 'Apfel', reason: 'with the text as I left it');
  expect(rowHas('Milprima'), findsOneWidget, reason: 'and its hits');
}

void main() {
  group('K74 pages above the sheet, "Ersetzen" closes everything', () {
    searchTest('K74: the form of Skyr, unchanged, its "X": the sheet with '
        '"Apfel" and its hits, no question', (tester) async {
      final app = await openReplace(tester, hits: [skyrMilprima()]);
      await tapRowName(tester, 'Milprima');
      await tester.tap(find.byKey(_editorClose));
      await settle(tester);

      expect(find.text('Verwerfen'), findsNothing);
      _expectBackInTheSheet(tester);
      expect(app.itemOf('apfel-1').name, 'Apfel');
    });

    searchTest('K74: the form of Skyr with a value changed, "X", '
        '"Verwerfen": the sheet with "Apfel" and its hits', (tester) async {
      await openReplace(tester, hits: [skyrMilprima()]);
      await tapRowName(tester, 'Milprima');
      await tester.enterText(find.byKey(_editorKcal), '123');
      await tester.pump();
      await tester.tap(find.byKey(_editorClose));
      await settle(tester);
      await tester.tap(find.text('Verwerfen'));
      await settle(tester);

      _expectBackInTheSheet(tester);
    });

    searchTest('K74: the AI page, its back, nothing estimated: the sheet '
        'with "Apfel" and its hits', (tester) async {
      await openReplace(
        tester,
        hits: [skyrMilprima()],
        moreOverrides: [
          foodEstimateRepositoryProvider.overrideWithValue(_estimates),
        ],
      );
      await tester.tap(find.text('Mit KI schätzen'));
      await settle(tester);
      await phoneBack(tester);

      _expectBackInTheSheet(tester);
    });

    searchTest(
      'K74: the question of a generic food, "Abbrechen", then the form '
      'of Skyr and its "X": the sheet with its hits, no row picked, no '
      'question',
      (tester) async {
        await openReplace(
          tester,
          foods: [serverApfel, serverBanane],
          hits: [skyrMilprima()],
        );
        await tapGenericRow(tester, 'Apfel');
        await tapQuestionAbbrechen(tester);
        await tapRowName(tester, 'Milprima');
        await tester.tap(find.byKey(_editorClose));
        await settle(tester);

        _expectBackInTheSheet(tester);
        expect(replaceQuestion, findsNothing);
        expect(pickedRows(tester), isEmpty);
      },
    );

    searchTest('K74: the question\'s "Ersetzen" closes the sheet and the '
        "item's page at once; the Vorrat holds the generic food", (
      tester,
    ) async {
      final app = await openReplace(tester, foods: [serverBanane]);
      await tapGenericRow(tester, 'Banane');
      await tapQuestionErsetzen(tester);

      expect(sheet, findsNothing);
      expect(replaceQuestion, findsNothing);
      expect(itemPage, findsNothing, reason: "the item's page closed too");
      expect(app.itemOf('apfel-1').name, 'Banane');
      expect(app.itemOf('apfel-1').genericFood, isNotNull);
      expect(find.text('Rückgängig'), findsNothing);
      expect(find.byType(SnackBar), findsNothing, reason: 'no new message');
    });

    searchTest('K74: "Ersetzen" on the AI page closes the page, the sheet '
        "and the item's page at once", (tester) async {
      final app = await openReplace(
        tester,
        moreOverrides: [
          foodEstimateRepositoryProvider.overrideWithValue(_estimates),
        ],
      );
      await askTheAi(tester);
      await tapErsetzen(tester);

      expect(sheet, findsNothing);
      expect(find.text('Ersetzen'), findsNothing);
      expect(itemPage, findsNothing, reason: "the item's page closed too");
      expect(app.itemOf('apfel-1').name, 'Nudeln mit Pesto');
      expect(find.text('Rückgängig'), findsNothing);
    });
  });

  group('K75 an item that is partly used up cannot be replaced', () {
    searchTest('K75: "Apfel", 1 Stück, untouched: the sheet opens', (
      tester,
    ) async {
      await openReplace(tester);
      expect(sheet, findsOneWidget);
    });

    searchTest('K75: "Skyr" 350 g left of 500 g: no sheet, the message '
        'shows, the item stays', (tester) async {
      final used = vorratFood(
        'Skyr',
        brand: 'Milbona',
        id: 'skyr-1',
        left: 350,
        initial: 500,
      );
      final app = await openReplace(tester, item: used, expectSheet: false);

      expect(sheet, findsNothing);
      expect(find.text(partlyUsedText), findsOneWidget);
      expect(app.vorrat.items, [used]);
    });
  });

  group('K76 errors show where I can see them', () {
    searchTest('K76: the search fails: "Produktsuche fehlgeschlagen." with '
        '"Erneut versuchen" in the sheet, no message under it', (tester) async {
      await openReplace(
        tester,
        off: FakeOffProductSearchRepository(fails: true),
        catalog: FakeGlobalFoodItemRepository(fails: true),
      );

      for (final text in ['Produktsuche fehlgeschlagen.', 'Erneut versuchen']) {
        expect(
          find.descendant(of: sheet, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(find.byType(SnackBar), findsNothing);
    });

    searchTest('K76: no connection: the line stands in the sheet', (
      tester,
    ) async {
      await openReplace(tester, offline: true);

      expect(
        find.descendant(
          of: sheet,
          matching: find.text(
            'Ohne Verbindung keine Suche. Sobald du online bist, wird erneut '
            'gesucht.',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    searchTest('K76: the Vorrat cannot be loaded: the quiet line stands above '
        'the hits of the replace search (K14, S58)', (tester) async {
      // The sheet is this page with the args of "Produkt ersetzen"; the
      // Vorrat is broken from the start, as S58 holds for every way in.
      await openCollecting(
        tester,
        ProductSearchHubRouteArgs.selection(
          item: apfelItem(),
          replacesProduct: true,
        ),
        vorratOverride: _UnreadableVorrat(),
        off: await serverWith(
          eaten: [serverApfel],
          raw: [serverApfel],
          perWord: true,
        ),
      );
      await typeSearch(tester, 'Apfel');

      expect(find.text('Den Vorrat konnten wir nicht laden.'), findsOneWidget);
      expect(rowOf('Apfel'), findsOneWidget, reason: 'the hits still show');
    });

    for (final way in ['the short question', 'the AI page']) {
      searchTest('K76: saving fails after "Ersetzen" on $way: the message '
          "stands on the item's page, nothing stays open, the item is "
          'unchanged', (tester) async {
        final app = await openReplace(
          tester,
          foods: [serverBanane],
          moreOverrides: [
            foodEstimateRepositoryProvider.overrideWithValue(_estimates),
          ],
        );
        final before = app.vorrat.items.single;
        app.vorrat.failWrites = true;
        if (way == 'the short question') {
          await tapGenericRow(tester, 'Banane');
          await tapQuestionErsetzen(tester);
        } else {
          await askTheAi(tester);
          await tapErsetzen(tester);
        }

        expect(find.text(actionFailedText), findsOneWidget);
        expect(sheet, findsNothing);
        expect(replaceQuestion, findsNothing);
        expect(itemPage, findsOneWidget, reason: "the item's page stays");
        expect(find.text('Ersetzen'), findsNothing);
        expect(app.vorrat.items.single, before);
      });
    }
  });
}
