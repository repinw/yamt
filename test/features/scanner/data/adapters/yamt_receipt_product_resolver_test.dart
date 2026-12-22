import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/global_food_item_matcher.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_match_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/data/adapters/yamt_receipt_product_resolver.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';

class _FakeMatcher extends GlobalFoodItemMatcher {
  List<GlobalFoodMatchCandidate> candidatesToReturn =
      const <GlobalFoodMatchCandidate>[];
  final List<InventoryItem> recordedItems = <InventoryItem>[];
  bool sourceFailed = false;
  Map<String, String> recordedReadableNames = const <String, String>{};

  @override
  Future<Map<String, GlobalFoodCandidateLookup>> findCandidatesByItemId(
    Iterable<InventoryItem> items, {
    Map<String, String> readableNames = const <String, String>{},
  }) async {
    recordedReadableNames = readableNames;
    recordedItems.addAll(items);
    return {
      for (final item in items)
        item.id: (candidates: candidatesToReturn, sourceFailed: sourceFailed),
    };
  }
}

class _FakeOffSearchRepo implements OffProductSearchRepository {
  List<OffProductSearchResult> searchResults = const <OffProductSearchResult>[];
  List<OffProductSearchResult> barcodeResults =
      const <OffProductSearchResult>[];
  String? recordedStore;
  String? recordedBrand;
  String? recordedWeight;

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
    recordedStore = store;
    recordedBrand = brand;
    recordedWeight = weight;
    return searchResults;
  }

  @override
  Future<
    ({List<OffProductSearchResult> products, List<GenericFood> genericFoods})
  >
  searchWithGenericFoods({
    required String query,
    required GenericFoodOrder order,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
  }) async => (
    products: await search(
      query: query,
      store: store,
      brand: brand,
      weight: weight,
      limit: limit,
    ),
    genericFoods: const <GenericFood>[],
  );

  @override
  Future<List<OffProductSearchResult>> lookupCandidatesByBarcode({
    required String barcode,
  }) async {
    return barcodeResults;
  }
}

void main() {
  group('YamtReceiptProductResolver', () {
    late _FakeMatcher matcher;
    late _FakeOffSearchRepo searchRepo;
    late YamtReceiptProductResolver resolver;

    final testGlobalItem = GlobalFoodItem(
      id: 'g_123',
      name: 'Vollmilch 3.8%',
      normalizedName: 'vollmilch 3 8',
      brand: 'Ja!',
      barcode: '4311501234567',
      category: 'Milch',
      imageUrl: 'https://example.com/milch.png',
      packageWeight: '1L',
      foodFingerprint: 'vollmilch__ja',
      searchTokens: const ['vollmilch'],
      status: GlobalFoodItemStatus.active,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
        per100Kcal: 64,
        per100Protein: 3.3,
        per100Carbs: 4.8,
        per100Fat: 3.8,
        per100Sugar: 4.8,
        per100SaturatedFat: 2.4,
        per100Salt: 0.13,
        per100Fiber: 0.1,
      ),
    );

    setUp(() {
      matcher = _FakeMatcher();
      searchRepo = _FakeOffSearchRepo();
      resolver = YamtReceiptProductResolver(
        matcher: matcher,
        searchRepository: searchRepo,
      );
    });

    test('resolveBatch maps candidates and nutrition cleanly', () async {
      matcher.candidatesToReturn = [
        GlobalFoodMatchCandidate(
          item: testGlobalItem,
          score: 0.95,
          reason: GlobalFoodMatchReason.receiptAliasOwnExact,
          requiresPersistence: true,
        ),
      ];

      final batch = await resolver.resolveBatch(
        items: const [
          ReceiptLineItem(
            id: 'milk',
            rawName: 'JA! VOLLMILCH 1L',
            totalPrice: 1,
          ),
        ],
        storeName: 'REWE',
      );
      final result = batch.candidates['milk']!;

      expect(result.length, 1);
      final candidate = result.first;
      expect(candidate.id, 'g_123');
      expect(candidate.name, 'Vollmilch 3.8%');
      expect(candidate.brand, 'Ja!');
      expect(candidate.confidence, 0.95);
      expect(candidate.source, CandidateSource.aliasExact);
      expect(candidate.requiresPersistence, isTrue);
      expect(candidate.nutrition, testGlobalItem.nutrition);
      expect(
        candidate.nutrition?.qualityStatus,
        GlobalFoodNutritionQualityStatus.unverified,
      );
      expect(candidate.kcal, 64);
      expect(candidate.protein, 3.3);
      expect(candidate.nutrition?.per100Sugar, 4.8);
      expect(candidate.nutrition?.per100SaturatedFat, 2.4);
      expect(candidate.nutrition?.per100Salt, 0.13);
      expect(candidate.nutrition?.per100Fiber, 0.1);
      expect(matcher.recordedItems.first.storeName, 'REWE');
    });

    test('resolveBatch lists a line with failed source and no candidate as '
        'unavailable, a line with a candidate not', () async {
      matcher.sourceFailed = true;
      final empty = await resolver.resolveBatch(
        items: const [
          ReceiptLineItem(id: 'a', rawName: 'BANANEN', totalPrice: 1),
        ],
      );
      expect(empty.unavailableItemIds, <String>{'a'});

      matcher.candidatesToReturn = [
        GlobalFoodMatchCandidate(
          item: testGlobalItem,
          score: 0.9,
          reason: GlobalFoodMatchReason.receiptAliasOwnExact,
        ),
      ];
      final withHit = await resolver.resolveBatch(
        items: const [
          ReceiptLineItem(id: 'a', rawName: 'BANANEN', totalPrice: 1),
        ],
      );
      expect(withHit.unavailableItemIds, isEmpty);

      matcher
        ..sourceFailed = false
        ..candidatesToReturn = const <GlobalFoodMatchCandidate>[];
      final noFail = await resolver.resolveBatch(
        items: const [
          ReceiptLineItem(id: 'a', rawName: 'BANANEN', totalPrice: 1),
        ],
      );
      expect(noFail.unavailableItemIds, isEmpty);
    });

    test('resolveBatch resolves multiple line items', () async {
      matcher.candidatesToReturn = [
        GlobalFoodMatchCandidate(
          item: testGlobalItem,
          score: 0.88,
          reason: GlobalFoodMatchReason.nameExact,
        ),
      ];

      final batchResult = await resolver.resolveBatch(
        items: const [
          ReceiptLineItem(
            id: 'milk',
            rawName: 'JA! VOLLMILCH 1L',
            totalPrice: 1.49,
            rawBrand: 'Ja!',
            packageWeight: '1L',
          ),
          ReceiptLineItem(
            id: 'bananas',
            rawName: 'BANANEN BIO',
            totalPrice: 2.29,
          ),
        ],
        storeName: 'ALDI',
      );

      expect(batchResult.candidates.length, 2);
      expect(
        batchResult.candidates['milk']?.first.source,
        CandidateSource.history,
      );
      expect(batchResult.candidates['bananas']?.first.id, 'g_123');
      final milkLookup = matcher.recordedItems.firstWhere(
        (item) => item.id == 'milk',
      );
      expect(milkLookup.storeName, 'ALDI');
      expect(milkLookup.brand, 'Ja!');
      expect(milkLookup.weight, '1L');
    });

    test(
      'resolveBatch hands the readable names of the lines to the matcher',
      () async {
        await resolver.resolveBatch(
          items: const [
            ReceiptLineItem(
              id: 'a',
              rawName: 'Bananen Lose MT',
              productName: 'Bananen lose',
              totalPrice: 1,
            ),
            ReceiptLineItem(id: 'b', rawName: 'Milch', totalPrice: 1),
          ],
          storeName: 'REWE',
        );

        expect(matcher.recordedReadableNames, {'a': 'Bananen lose'});
      },
    );

    test(
      'lists candidates in four groups: own, others, server, rest',
      () async {
        GlobalFoodMatchCandidate candidate(
          String id,
          GlobalFoodMatchReason reason,
        ) => GlobalFoodMatchCandidate(
          item: GlobalFoodItem.create(id: id, name: id, now: DateTime(2026)),
          score: 1,
          reason: reason,
        );
        matcher.candidatesToReturn = [
          candidate('name-hit', GlobalFoodMatchReason.nameTokenMatch),
          candidate('server-1', GlobalFoodMatchReason.externalSearch),
          candidate('history-hit', GlobalFoodMatchReason.nameExact),
          candidate('others', GlobalFoodMatchReason.receiptAliasOthersExact),
          candidate('server-2', GlobalFoodMatchReason.externalSearch),
          candidate('own', GlobalFoodMatchReason.receiptAliasOwnExact),
          candidate('similar', GlobalFoodMatchReason.receiptAliasSuggestion),
        ];
        const items = [
          ReceiptLineItem(id: 'l', rawName: 'Bananen Lose MT', totalPrice: 1),
        ];
        const expected = [
          'own',
          'others',
          'server-1',
          'server-2',
          'name-hit',
          'history-hit',
          'similar',
        ];

        final batch = await resolver.resolveBatch(
          items: items,
          storeName: 'REWE',
        );

        expect(batch.candidates['l']!.map((c) => c.id), expected);
      },
    );

    test(
      'only the own exact alias maps to CandidateSource.aliasExact',
      () async {
        GlobalFoodMatchCandidate candidate(GlobalFoodMatchReason reason) =>
            GlobalFoodMatchCandidate(
              item: testGlobalItem,
              score: 1,
              reason: reason,
            );

        Future<CandidateSource> sourceOf(GlobalFoodMatchReason reason) async {
          matcher.candidatesToReturn = [candidate(reason)];
          final result = await resolver.resolveBatch(
            items: const [
              ReceiptLineItem(id: 'l', rawName: 'x y z', totalPrice: 1),
            ],
          );
          return result.candidates['l']!.single.source;
        }

        expect(
          await sourceOf(GlobalFoodMatchReason.receiptAliasOwnExact),
          CandidateSource.aliasExact,
        );
        expect(
          await sourceOf(GlobalFoodMatchReason.receiptAliasOthersExact),
          isNot(CandidateSource.aliasExact),
        );
        expect(
          await sourceOf(GlobalFoodMatchReason.receiptAliasSuggestion),
          isNot(CandidateSource.aliasExact),
        );
      },
    );

    test(
      'resolveByBarcode handles empty and present barcode lookups',
      () async {
        final emptyResult = await resolver.resolveByBarcode('');
        expect(emptyResult, isNull);

        const offNutrition = GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
          per100Kcal: 249,
          per100Protein: 8.9,
          per100Carbs: 48.4,
          per100Fat: 1.5,
          per100Sugar: 3.1,
          per100SaturatedFat: 0.4,
          per100Salt: 1.4,
          per100Fiber: 6.5,
        );
        searchRepo.barcodeResults = [
          const OffProductSearchResult(
            code: '4008300001018',
            name: 'Bauernbrot 500g',
            score: 1,
            brand: 'Harry',
            nutrition: offNutrition,
          ),
        ];

        final found = await resolver.resolveByBarcode('4008300001018');
        expect(found, isNotNull);
        expect(found!.name, 'Bauernbrot 500g');
        expect(found.brand, 'Harry');
        expect(found.source, CandidateSource.barcode);
        expect(found.requiresPersistence, isTrue);
        expect(found.nutrition, offNutrition);
        expect(
          found.nutrition?.qualityStatus,
          GlobalFoodNutritionQualityStatus.unverified,
        );
        expect(found.nutrition?.per100Sugar, 3.1);
        expect(found.nutrition?.per100SaturatedFat, 0.4);
        expect(found.nutrition?.per100Salt, 1.4);
        expect(found.nutrition?.per100Fiber, 6.5);
      },
    );

    test('searchByName returns mapped search results', () async {
      final empty = await resolver.searchByName('  ');
      expect(empty, isEmpty);

      searchRepo.searchResults = [
        const OffProductSearchResult(
          code: '4000521005018',
          name: 'Haferflocken',
          score: 0.85,
          brand: 'Kölln',
        ),
      ];

      final results = await resolver.searchByName(
        'Haferflocken',
        storeName: 'Netto',
        brand: 'SG GGN',
        weight: '200g',
      );
      expect(results.length, 1);
      expect(results.first.name, 'Haferflocken');
      expect(results.first.requiresPersistence, isTrue);
      expect(results.first.brand, 'Kölln');
      expect(results.first.source, CandidateSource.manualSearch);
      expect(searchRepo.recordedStore, 'Netto');
      expect(searchRepo.recordedBrand, 'SG GGN');
      expect(searchRepo.recordedWeight, '200g');
    });
  });
}
