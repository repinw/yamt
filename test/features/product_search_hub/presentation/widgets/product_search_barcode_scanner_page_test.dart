import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/barcode_scanner/barcode_scanner_support.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_barcode_lookup_candidate.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_barcode_candidate_picker_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

GlobalBarcodeCandidate _learnedCandidate({
  required String id,
  required String globalFoodItemId,
  required String barcode,
  required String name,
  String? brand,
  String? packageWeight,
}) {
  final now = DateTime.parse('2026-04-13T10:00:00Z');
  final item = GlobalFoodItem.create(
    id: globalFoodItemId,
    name: name,
    now: now,
    brand: brand,
    barcode: barcode,
    packageWeight: packageWeight,
  );
  return GlobalBarcodeCandidate(
    id: id,
    barcode: barcode,
    globalFoodItemId: globalFoodItemId,
    selectionCount: 1,
    uniqueUserCount: 1,
    completenessScore: computeGlobalBarcodeCandidateCompletenessScore(item),
    globalFoodItem: item,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('mergeInventoryBarcodeCandidates keeps distinct learned candidates', () {
    final merged = mergeInventoryBarcodeCandidates(
      learnedCandidates: <GlobalBarcodeCandidate>[
        _learnedCandidate(
          id: 'candidate-a',
          globalFoodItemId: 'milk-a',
          barcode: '4006381333931',
          name: 'Milk',
          brand: 'Acme',
        ),
        _learnedCandidate(
          id: 'candidate-b',
          globalFoodItemId: 'milk-b',
          barcode: '4006381333931',
          name: 'Milk',
          brand: 'Acme',
        ),
      ],
      offCandidates: const <OffProductSearchResult>[],
    );

    expect(merged, hasLength(2));
    expect(
      merged.where(
        (candidate) =>
            candidate.source == InventoryBarcodeLookupCandidateSource.learned,
      ),
      hasLength(2),
    );
  });

  test(
    'mergeInventoryBarcodeCandidates keeps learned and OFF source variants',
    () {
      final merged = mergeInventoryBarcodeCandidates(
        learnedCandidates: <GlobalBarcodeCandidate>[
          _learnedCandidate(
            id: 'candidate-a',
            globalFoodItemId: 'milk-a',
            barcode: '4006381333931',
            name: 'Milk',
            packageWeight: '1 l',
          ),
        ],
        offCandidates: const <OffProductSearchResult>[
          OffProductSearchResult(
            code: '4006381333931',
            name: 'Milk',
            brand: '',
            packageWeight: '1000 ml',
            score: 100,
          ),
        ],
      );

      expect(merged, hasLength(2));
      expect(
        merged.map((candidate) => candidate.source),
        <InventoryBarcodeLookupCandidateSource>[
          InventoryBarcodeLookupCandidateSource.learned,
          InventoryBarcodeLookupCandidateSource.off,
        ],
      );
    },
  );

  test(
    'inventoryBarcodeCandidateDedupeKey normalizes empty and missing brand',
    () {
      final learned = InventoryBarcodeLookupCandidate.fromLearned(
        _learnedCandidate(
          id: 'candidate-a',
          globalFoodItemId: 'milk-a',
          barcode: '4006381333931',
          name: 'Milk',
        ),
      );
      final off = InventoryBarcodeLookupCandidate.fromOffProduct(
        const OffProductSearchResult(
          code: '4006381333931',
          name: 'Milk',
          brand: '',
          score: 100,
        ),
      );

      expect(
        inventoryBarcodeCandidateDedupeKey(learned),
        inventoryBarcodeCandidateDedupeKey(off),
      );
    },
  );

  test(
    'inventoryBarcodeCandidateDedupeKey keeps different weights distinct',
    () {
      final first = InventoryBarcodeLookupCandidate.fromOffProduct(
        const OffProductSearchResult(
          code: '4006381333931',
          name: 'Milk',
          brand: 'Acme',
          packageWeight: '500 ml',
          score: 90,
        ),
      );
      final second = InventoryBarcodeLookupCandidate.fromOffProduct(
        const OffProductSearchResult(
          code: '4006381333931',
          name: 'Milk',
          brand: 'Acme',
          packageWeight: '1000 ml',
          score: 95,
        ),
      );

      expect(
        inventoryBarcodeCandidateDedupeKey(first),
        isNot(inventoryBarcodeCandidateDedupeKey(second)),
      );
    },
  );

  test(
    'mergeInventoryBarcodeCandidates hides weaker OFF duplicate by barcode',
    () {
      final merged = mergeInventoryBarcodeCandidates(
        learnedCandidates: const <GlobalBarcodeCandidate>[],
        offCandidates: const <OffProductSearchResult>[
          OffProductSearchResult(
            code: '4006381333931',
            name: 'Milk',
            brand: 'Acme',
            packageWeight: '1 l',
            score: 100,
            nutrition: GlobalFoodNutrition(
              qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
              per100Kcal: 64,
              per100Fat: 3.5,
              per100Carbs: 4.8,
              per100Protein: 3.4,
            ),
          ),
          OffProductSearchResult(
            code: '4006381333931',
            name: 'Milk',
            brand: 'Acme',
            packageWeight: '1000 ml',
            score: 90,
            nutrition: GlobalFoodNutrition(
              qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
              per100Kcal: 64,
              per100Fat: 3.5,
              per100SaturatedFat: 2.2,
              per100Carbs: 4.8,
              per100Sugar: 4.8,
              per100Protein: 3.4,
              per100Salt: 0.12,
            ),
          ),
        ],
      );

      expect(merged, hasLength(1));
      expect(
        merged.single.nutrition?.hasEuMandatoryNutritionDeclaration,
        isTrue,
      );
    },
  );

  testWidgets(
    'barcode picker hides action buttons when explicit actions are disabled',
    (tester) async {
      final candidate = InventoryBarcodeLookupCandidate.fromOffProduct(
        const OffProductSearchResult(
          code: '4006381333931',
          name: 'Milk',
          brand: 'Acme',
          packageWeight: '1 l',
          score: 100,
        ),
      );
      InventoryBarcodeLookupCandidate? selectedCandidate;
      InventoryBarcodeCandidateAction? selectedAction;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: InventoryBarcodeCandidatePickerSheet(
                candidates: <InventoryBarcodeLookupCandidate>[candidate],
                showActionButtons: false,
                onSelect: (nextCandidate, action) {
                  selectedCandidate = nextCandidate;
                  selectedAction = action;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(
          Key(
            'inventory_barcode_candidate_store_button_'
            '${inventoryBarcodeCandidateWidgetKeySuffix(candidate)}',
          ),
        ),
        findsNothing,
      );
      expect(
        find.byKey(
          Key(
            'inventory_barcode_candidate_eat_button_'
            '${inventoryBarcodeCandidateWidgetKeySuffix(candidate)}',
          ),
        ),
        findsNothing,
      );

      await tester.tap(find.text('Milk'));
      await tester.pump();

      expect(selectedCandidate?.barcode, candidate.barcode);
      expect(selectedAction, InventoryBarcodeCandidateAction.addToInventory);
    },
  );

  testWidgets('barcode picker can request manual product creation', (
    tester,
  ) async {
    final candidate = InventoryBarcodeLookupCandidate.fromOffProduct(
      const OffProductSearchResult(
        code: '4006381333931',
        name: 'Milk',
        brand: 'Acme',
        packageWeight: '1 l',
        score: 100,
      ),
    );
    var createTapped = 0;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: InventoryBarcodeCandidatePickerSheet(
              candidates: <InventoryBarcodeLookupCandidate>[candidate],
              onCreateManual: () => createTapped += 1,
              onSelect: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(
      find.byKey(const Key('inventory_barcode_candidate_create_manual_button')),
    );
    await tester.pump();

    expect(createTapped, 1);
    expect(find.text('Manuell erstellen'), findsOneWidget);
  });

  test('isBarcodeScanThrottled throttles identical barcode within window', () {
    final now = DateTime.now();
    expect(
      isBarcodeScanThrottled(
        barcode: '4006381333931',
        lastScannedBarcode: '4006381333931',
        lastScannedAt: now.subtract(const Duration(milliseconds: 500)),
      ),
      isTrue,
    );
    expect(
      isBarcodeScanThrottled(
        barcode: '4006381333931',
        lastScannedBarcode: '4006381333931',
        lastScannedAt: now.subtract(const Duration(milliseconds: 2000)),
      ),
      isFalse,
    );
    expect(
      isBarcodeScanThrottled(
        barcode: '4006381333931',
        lastScannedBarcode: '7613035987654',
        lastScannedAt: now.subtract(const Duration(milliseconds: 500)),
      ),
      isFalse,
    );
  });

  test(
    'extractValidBarcodeFromCapture ignores 2D codes and invalid barcodes',
    () {
      const qrCapture = BarcodeCapture(
        barcodes: [
          Barcode(
            rawValue: 'https://example.com',
            format: BarcodeFormat.qrCode,
          ),
        ],
      );
      expect(extractValidBarcodeFromCapture(qrCapture), isNull);

      const invalidChecksumCapture = BarcodeCapture(
        barcodes: [
          Barcode(rawValue: '4006381333939', format: BarcodeFormat.ean13),
        ],
      );
      expect(extractValidBarcodeFromCapture(invalidChecksumCapture), isNull);

      const validCapture = BarcodeCapture(
        barcodes: [
          Barcode(rawValue: '4006381333931', format: BarcodeFormat.ean13),
        ],
      );
      expect(extractValidBarcodeFromCapture(validCapture), '4006381333931');
    },
  );
}
