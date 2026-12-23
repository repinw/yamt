// Support of the tests of K51, K33 and K54 about a searched code with several
// products: the page opened over a search server that answers the code, a
// Vorrat, and a camera that reads the code.
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// The code that the camera reads.
const scannedCode = '4012345678901';

/// A search server that answers [hits] for the code and nothing for a word.
class CodeSource extends FakeOffProductSearchRepository {
  new({this.hits = const [], this.wordHits = const []});

  /// The answer for the scanned code.
  final List<OffProductSearchResult> hits;

  /// The answer for any other query.
  final List<OffProductSearchResult> wordHits;

  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) async {
    searchedQueries.add(query);
    await Future<void>.delayed(Duration.zero);
    return query == scannedCode ? hits : wordHits;
  }
}

/// A hit for [scannedCode] with its own values.
OffProductSearchResult codeHit(
  String name, {
  String? brand,
  String? size,
  GlobalFoodNutrition? nutrition,
}) => foodHit(
  name,
  brand: brand,
  code: scannedCode,
  size: size,
  nutrition: nutrition,
);

/// Opens the search in [args] over [hits] for the code and the Vorrat [stock].
Future<CollectApp> openForCode(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  List<OffProductSearchResult> hits = const [],
  List<OffProductSearchResult> wordHits = const [],
  List<InventoryItem> stock = const [],
}) => openCollecting(
  tester,
  args,
  vorrat: stock,
  off: CodeSource(hits: hits, wordHits: wordHits),
  scanBarcode: ({required context}) async => scannedCode,
);

/// Taps "Scannen"; the camera reads [scannedCode].
Future<void> scanCode(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Scannen').first);
  await settle(tester);
}

/// What stands in the search field.
String fieldText(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(searchFieldKey),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// An own pack of "Skyr", Milbona, with the scanned code.
InventoryItem skyrPack({
  GlobalFoodNutrition? nutrition,
  String? weight,
  int left = 300,
}) => vorratFood(
  'Skyr',
  brand: 'Milbona',
  left: left,
  initial: 500,
  barcode: scannedCode,
  weight: weight,
  nutrition: nutrition ?? label(kcal: 61, fat: 1, carbs: 10, protein: 5),
);
