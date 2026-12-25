// K51 (S77, Fund F25): a scan shows the hits for its barcode and never
// collects, saves or adds by itself, with or without a collection, in Essen
// and in the Vorrat. The scan is replaced by a code that the camera "read".
import 'package:flutter/widgets.dart' show EditableText, Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../../helpers/fake_barcode_sources.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'k51_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const _code = '4012345678901';

/// The search server: [codeHits] for the scanned code, [wordHits] for any
/// word. The barcode endpoint answers [barcodeResults].
class _ScanSource extends FakeOffProductSearchRepository {
  new({
    this.codeHits = const [],
    this.wordHits = const [],
    super.barcodeResults,
  });

  final List<OffProductSearchResult> codeHits;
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
    return query == _code ? codeHits : wordHits;
  }
}

/// Opens the search; [hits] come from the search server for the code,
/// [barcodeHits] from its barcode endpoint.
Future<CollectApp> _open(
  WidgetTester tester,
  ProductSearchHubRouteArgs? args, {
  List<OffProductSearchResult> hits = const [],
  List<OffProductSearchResult> barcodeHits = const [],
  List<InventoryItem> vorrat = const [],
  bool collectApple = false,
}) async {
  final app = await openCollecting(
    tester,
    args!,
    vorrat: vorrat,
    off: _ScanSource(
      codeHits: hits,
      barcodeResults: barcodeHits,
      wordHits: [
        if (collectApple)
          foodHit(
            'Apfel',
            brand: 'Vergro',
            size: '500 g',
            nutrition: fullLabel(58),
          ),
      ],
    ),
    scanBarcode: ({required context}) async => _code,
  );
  if (collectApple) {
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    expect(barOf(1), findsWidgets, reason: 'Apfel is collected');
  }
  return app;
}

Future<void> _scan(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Scannen').first);
  await settle(tester);
}

String _field(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(searchFieldKey),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

OffProductSearchResult _cola({double kcal = 0, String? name}) => foodHit(
  name ?? 'Cola Zero',
  brand: 'Coca',
  code: _code,
  serving: 330,
  nutrition: label(kcal: kcal, fat: 0, carbs: 0, protein: 0),
);

GlobalFoodItem _catalogCola({
  required double kcal,
  String id = 'catalog-cola',
}) => GlobalFoodItem.create(
  id: id,
  name: 'Cola Zero',
  brand: 'Coca',
  barcode: _code,
  now: DateTime.utc(2026, 10),
  nutrition: label(kcal: kcal, fat: 0, carbs: 0, protein: 0),
);

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    for (final source in ['the search server', 'the barcode endpoint']) {
      for (final collected in [false, true]) {
        searchTest(
          'K51: $way, via $source, ${collected ? 'Apfel collected' : 'none'}: '
          'the scan of one product shows its row and collects nothing',
          (tester) async {
            final app = await _open(
              tester,
              ways[way],
              hits: source == 'the search server' ? [_cola()] : const [],
              barcodeHits: source == 'the search server' ? const [] : [_cola()],
              collectApple: collected,
            );
            await _scan(tester);

            expect(
              _field(tester),
              _code,
              reason: 'the code stands in the field',
            );
            final row = rowWith('Cola Zero', or: 'Coca');
            expect(
              row,
              findsOneWidget,
              reason: 'the row of the scanned product',
            );
            expect(
              find.bySemanticsLabel(
                RegExp('Coca.*dazunehmen|Cola.*dazunehmen'),
              ),
              findsOneWidget,
            );
            expect(
              barOf(collected ? 1 : 0),
              collected ? findsWidgets : findsNothing,
              reason: collected ? 'still only Apfel' : 'no bar',
            );
            expect(app.diary.entries, isEmpty, reason: 'nothing eaten');
            expect(app.vorrat.items, isEmpty, reason: 'nothing saved');
          },
        );
      }
    }
  }

  searchTest('K51: Essen, Apfel collected: the plus on the scanned "Cola '
      'Zero" makes count 2', (tester) async {
    await _open(tester, ways['Essen'], hits: [_cola()], collectApple: true);
    await _scan(tester);
    final plus = find.bySemanticsLabel(RegExp('(Coca|Cola).*dazunehmen'));
    expect(plus, findsOneWidget, reason: 'the plus of the scanned product');
    await tester.tap(plus);
    await settle(tester);
    expect(barOf(2), findsWidgets);
  });

  searchTest('K51: two products for one code, from two sources with 42 and '
      '45 kcal: two rows', (tester) async {
    await _open(
      tester,
      ways['Essen'],
      hits: [_cola(kcal: 45)],
      barcodeHits: [_cola(kcal: 42)],
    );
    await _scan(tester);
    expect(searchRows, findsNWidgets(2), reason: 'one row for each');
    final texts = [for (final e in searchRows.evaluate()) e].length;
    expect(texts, 2);
    expect(find.textContaining('45 kcal'), findsOneWidget);
    expect(find.textContaining('42 kcal'), findsOneWidget);
  });

  searchTest('K51: a product of the yamt catalog (42 kcal) and one of the '
      'search server (45 kcal) are two rows', (tester) async {
    await openScanning(
      tester,
      ways['Essen']!,
      code: _code,
      off: FakeOffProductSearchRepository(results: [_cola(kcal: 45)]),
      catalog: FakeGlobalFoodItemRepository(results: [_catalogCola(kcal: 42)]),
    );
    await _scan(tester);
    expect(searchRows, findsNWidgets(2), reason: 'one row for each source');
    expect(find.textContaining('45 kcal'), findsOneWidget);
    expect(find.textContaining('42 kcal'), findsOneWidget);
  });

  searchTest('K51: a product that others assigned to the code (learned '
      'candidate, 42 kcal) and one of the search server (45 kcal) are two '
      'rows', (tester) async {
    await openScanning(
      tester,
      ways['Essen']!,
      code: _code,
      off: FakeOffProductSearchRepository(results: [_cola(kcal: 45)]),
      learned: FakeGlobalBarcodeCandidateRepository(
        candidates: [
          GlobalBarcodeCandidate(
            id: _code,
            barcode: _code,
            globalFoodItemId: 'learned-cola',
            selectionCount: 3,
            uniqueUserCount: 2,
            completenessScore: 1,
            globalFoodItem: _catalogCola(kcal: 42, id: 'learned-cola'),
            createdAt: DateTime.utc(2026, 10),
            updatedAt: DateTime.utc(2026, 10),
          ),
        ],
      ),
    );
    await _scan(tester);
    expect(searchRows, findsNWidgets(2), reason: 'one row for each source');
    expect(find.textContaining('42 kcal'), findsOneWidget);
    expect(find.textContaining('45 kcal'), findsOneWidget);
  });

  searchTest('K51: two products with the same kcal, fat, carbs and protein, '
      'names "Energy" and "Energy Drink": one row', (tester) async {
    await _open(
      tester,
      ways['Essen'],
      hits: [
        _cola(kcal: 45, name: 'Energy'),
        _cola(kcal: 45, name: 'Energy Drink'),
      ],
    );
    await _scan(tester);
    expect(searchRows, findsOneWidget, reason: 'the same values: one row');
  });

  for (final way in ['Essen', 'Vorrat']) {
    searchTest(
      'K51: $way, "Haferflocken" 380 g and 500 g with the same '
      'values: ${way == 'Essen' ? 'one row' : 'two rows "380 g" and "500 g"'}',
      (tester) async {
        final values = label(kcal: 372, fat: 7, carbs: 59, protein: 13.5);
        await _open(
          tester,
          ways[way],
          hits: [
            foodHit(
              'Haferflocken',
              brand: 'Kölln',
              code: '${_code}1',
              size: '380 g',
              nutrition: values,
            ),
            foodHit(
              'Haferflocken',
              brand: 'Kölln',
              code: '${_code}2',
              size: '500 g',
              nutrition: values,
            ),
          ],
        );
        await _scan(tester);
        if (way == 'Essen') {
          expect(searchRows, findsOneWidget);
        } else {
          expect(searchRows, findsNWidgets(2));
          for (final size in ['380 g', '500 g']) {
            expect(
              [
                for (var i = 0; i < 2; i++)
                  endOf(tester, searchRows.at(i), ['Kölln', 'Haferflocken']),
              ].where((end) => end == size),
              hasLength(1),
              reason: 'the size stands at the right end of line 2 (K50)',
            );
          }
        }
      },
    );
  }

  searchTest('K51: Essen, "Skyr" in the Vorrat with 300 g left: the own pack '
      'on top, the same product not again below, its plus takes from the '
      'Vorrat', (tester) async {
    final app = await _open(
      tester,
      ways['Essen'],
      hits: [
        foodHit(
          'Skyr',
          brand: 'Milbona',
          code: _code,
          serving: 150,
          size: '500 g',
          nutrition: label(kcal: 60, fat: 1, carbs: 10, protein: 5),
        ),
      ],
      vorrat: [
        vorratFood(
          'Skyr',
          brand: 'Milbona',
          left: 300,
          initial: 500,
          barcode: _code,
          serving: 150,
        ),
      ],
    );
    await _scan(tester);
    expect(searchRows, findsOneWidget, reason: 'the own pack only');
    expect(
      stockOf(tester, rowWith('Skyr', or: 'Milbona'), ['Skyr', 'Milbona']),
      '300 g da',
      reason: 'the stock text at the right end of line 1 (K50)',
    );
    expect(
      endOf(tester, rowWith('Skyr', or: 'Milbona'), ['Skyr', 'Milbona']),
      '150 g',
      reason: 'what the plus takes, its serving (K50)',
    );
    expect(app.diary.entries, isEmpty);
    expect(barOf(1), findsNothing, reason: 'the scan collected nothing');
    await collect(tester, 'Skyr Milbona');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
      ('Skyr', 150.0),
    ]);
    expect(app.vorrat.items.single.currentAmount, 150);
  });

  searchTest('K51: Vorrat, "Skyr" in the Vorrat with 300 g left: the own '
      'pack on top, its plus adds a new full pack', (tester) async {
    final app = await _open(
      tester,
      ways['Vorrat'],
      hits: [
        foodHit(
          'Skyr',
          brand: 'Milbona',
          code: _code,
          serving: 150,
          size: '500 g',
          nutrition: label(kcal: 60, fat: 1, carbs: 10, protein: 5),
        ),
      ],
      vorrat: [
        vorratFood(
          'Skyr',
          brand: 'Milbona',
          left: 300,
          initial: 500,
          barcode: _code,
          serving: 150,
        ),
      ],
    );
    await _scan(tester);
    expect(searchRows, findsOneWidget, reason: 'the own pack only');
    expect(app.vorrat.items, hasLength(1), reason: 'the scan added nothing');
    await collect(tester, 'Skyr Milbona');
    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
  });

  searchTest('K51: a product without values: its row says "Nährwerte '
      'fehlen" and has the pencil, a tap opens the form', (tester) async {
    await _open(
      tester,
      ways['Essen'],
      hits: [
        foodHit('Energydrink', brand: 'Bullo', code: _code, nutrition: label()),
      ],
    );
    await _scan(tester);
    final row = rowWith('Bullo', or: 'Energydrink');
    expect(row, findsOneWidget);
    expect(rowText(tester, row), contains('Nährwerte fehlen'));
    expect(pencilIn(row), findsOneWidget, reason: 'the pencil');
    expect(
      find.byKey(const Key('receipt_review_manual_name_field')),
      findsNothing,
      reason: 'the form does not open by itself',
    );
    await tester.tap(
      find.descendant(of: row, matching: find.textContaining('Bullo')).first,
    );
    await settle(tester);
    expect(
      find.byKey(const Key('receipt_review_manual_name_field')),
      findsOneWidget,
    );
  });

  searchTest('K51: nothing known: "Keine passenden Produkte gefunden." with '
      'both actions, the form stays shut, "Selbst eintragen" opens it with '
      'the code as the barcode and not as the name', (tester) async {
    await _open(tester, ways['Essen']);
    await _scan(tester);
    expect(find.text('Keine passenden Produkte gefunden.'), findsOneWidget);
    expect(find.text('Mit KI schätzen'), findsOneWidget);
    expect(find.text('Selbst eintragen'), findsOneWidget);
    expect(
      find.byKey(const Key('receipt_review_manual_name_field')),
      findsNothing,
      reason: 'the form does not open by itself',
    );
    await tester.tap(find.text('Selbst eintragen'));
    await settle(tester);
    String text(String key) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;
    expect(text('receipt_review_manual_barcode_field'), _code);
    expect(text('receipt_review_manual_name_field'), isNot(_code));
  });
}
