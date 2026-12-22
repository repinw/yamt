import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/global_food_item_matcher.dart';
import 'package:yamt/features/inventory/application/global_food_local_candidate_matcher.dart';
import 'package:yamt/features/inventory/application/off_product_candidate_source.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_match_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

class _SearchCall {
  const new({
    required this.query,
    required this.store,
    required this.brand,
    required this.weight,
    required this.limit,
    required this.isReceiptLine,
    this.readableName,
  });

  final String query;
  final String? store;
  final String? brand;
  final String? weight;
  final int limit;
  final bool isReceiptLine;
  final String? readableName;
}

class _GlobalSearchCall {
  const new({
    required this.normalizedName,
    required this.normalizedStoreName,
    required this.barcode,
    required this.foodFingerprint,
    required this.searchTokens,
    required this.limit,
  });

  final String? normalizedName;
  final String? normalizedStoreName;
  final String? barcode;
  final String? foodFingerprint;
  final List<String> searchTokens;
  final int limit;
}

class _AliasSearchCall {
  const new({
    required this.normalizedStoreName,
    required this.normalizedReceiptName,
    required this.limit,
  });

  final String normalizedStoreName;
  final String normalizedReceiptName;
  final int limit;
}

class _FakeOffProductSearchRepository implements OffProductSearchRepository {
  new({
    this.fallbackResults = const <OffProductSearchResult>[],
    this._resultsByQuery = const <String, List<OffProductSearchResult>>{},
    this.fails = false,
  });

  final bool fails;

  final List<OffProductSearchResult> fallbackResults;
  final Map<String, List<OffProductSearchResult>> _resultsByQuery;
  final List<_SearchCall> calls = <_SearchCall>[];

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
    calls.add(
      _SearchCall(
        query: query,
        store: store,
        brand: brand,
        weight: weight,
        limit: limit,
        isReceiptLine: isReceiptLine,
        readableName: readableName,
      ),
    );
    if (fails) throw StateError('product search failed');
    final results = _resultsByQuery[query] ?? fallbackResults;
    return results.take(limit).toList(growable: false);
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
    return _resultsByQuery[barcode] ?? fallbackResults;
  }
}

class _FakeGlobalFoodItemRepository implements GlobalFoodItemRepository {
  new({this.fallbackResults = const <GlobalFoodItem>[], this.fails = false})
    : _onSearch = null;

  final bool fails;

  final List<GlobalFoodItem> fallbackResults;
  final Future<List<GlobalFoodItem>> Function(_GlobalSearchCall call)?
  _onSearch;
  final List<_GlobalSearchCall> calls = <_GlobalSearchCall>[];

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    final call = _GlobalSearchCall(
      normalizedName: normalizedName,
      normalizedStoreName: normalizedStoreName,
      barcode: barcode,
      foodFingerprint: foodFingerprint,
      searchTokens: searchTokens,
      limit: limit,
    );
    calls.add(call);
    if (fails) throw StateError('catalog search failed');
    final onSearch = _onSearch;
    final results = onSearch == null ? fallbackResults : await onSearch(call);
    return results.take(limit).toList(growable: false);
  }

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async {
    return true;
  }
}

class _FakeGlobalFoodReceiptAliasRepository
    implements GlobalFoodReceiptAliasRepository {
  new({this.fallbackResults = const <GlobalFoodReceiptAlias>[]});

  final List<GlobalFoodReceiptAlias> fallbackResults;
  final List<_AliasSearchCall> calls = <_AliasSearchCall>[];

  @override
  Future<bool> appendAll(List<GlobalFoodReceiptAlias> aliases) async {
    return true;
  }

  @override
  Future<List<GlobalFoodReceiptAlias>> searchCandidates({
    required String normalizedStoreName,
    required String normalizedReceiptName,
    int limit = 5,
  }) async {
    calls.add(
      _AliasSearchCall(
        normalizedStoreName: normalizedStoreName,
        normalizedReceiptName: normalizedReceiptName,
        limit: limit,
      ),
    );
    return fallbackResults.take(limit).toList(growable: false);
  }
}

InventoryItem _inventoryItem({
  required String id,
  required String name,
  String storeName = 'Store',
  String? brand,
  String? ocrName,
  String? weight,
}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime.parse('2026-03-01T12:00:00Z'),
    storeName: storeName,
    quantity: 1,
    brand: brand,
    ocrName: ocrName,
    weight: weight,
  );
}

OffProductSearchResult _offResult({
  required String code,
  required String name,
  String? brand,
  String? packageWeight,
  String? imageUrl,
  GlobalFoodNutrition? nutrition,
  double score = 0,
}) {
  return OffProductSearchResult(
    code: code,
    name: name,
    brand: brand,
    packageWeight: packageWeight,
    imageUrl: imageUrl,
    nutrition: nutrition,
    score: score,
  );
}

GlobalFoodItem _globalItem({
  required String id,
  required String name,
  String? storeName,
  String? brand,
  String? barcode,
}) {
  return GlobalFoodItem.create(
    id: id,
    name: name,
    storeName: storeName,
    brand: brand,
    barcode: barcode,
    now: DateTime.parse('2026-03-01T10:00:00Z'),
  );
}

GlobalFoodReceiptAlias _receiptAlias({
  required String id,
  required String receiptName,
  required GlobalFoodItem item,
  required int selectionCount,
  int uniqueUserCount = 1,
  bool isOwnChoice = false,
}) {
  return GlobalFoodReceiptAlias.tryCreate(
    storeName: item.storeName ?? 'Aldi',
    receiptName: receiptName,
    globalFoodItem: item,
    now: DateTime.parse('2026-03-01T11:00:00Z'),
  )!.copyWith(
    id: id,
    selectionCount: selectionCount,
    uniqueUserCount: uniqueUserCount,
    isOwnChoice: isOwnChoice,
    updatedAt: DateTime.parse('2026-03-01T11:00:00Z'),
  );
}

void main() {
  test('local matcher builds normalized query input', () {
    const matcher = GlobalFoodLocalCandidateMatcher();

    final input = matcher.buildLocalMatchInput(
      _inventoryItem(
        id: 'item-1',
        name: 'Bio Hafer Drink Schoko',
        brand: 'Milsani',
        storeName: 'Aldi Süd',
      ),
    );
    final query = GlobalFoodLocalCandidateMatcher.buildQuery(input);

    expect(input.normalizedName, 'bio hafer drink schoko');
    expect(input.normalizedBrand, 'milsani');
    expect(input.normalizedStoreName, 'aldi');
    expect(input.nameTokens, containsAll(<String>['hafer', 'drink']));
    expect(query, isNotNull);
    expect(query!.normalizedName, 'bio hafer drink schoko');
    expect(query.normalizedStoreName, 'aldi');
  });

  test('local matcher returns no query for empty inventory items', () {
    const matcher = GlobalFoodLocalCandidateMatcher();

    final input = matcher.buildLocalMatchInput(
      _inventoryItem(id: 'item-1', name: '   ', storeName: ''),
    );

    expect(GlobalFoodLocalCandidateMatcher.buildQuery(input), isNull);
  });

  test('OFF source handles missing repository and blank query', () async {
    const sourceWithoutRepository = OffProductCandidateSource(repository: null);
    final blankRepository = _FakeOffProductSearchRepository();
    final sourceWithRepository = OffProductCandidateSource(
      repository: blankRepository,
    );

    expect(
      await sourceWithoutRepository.search(
        _inventoryItem(id: 'item-1', name: 'Milk'),
      ),
      isEmpty,
    );
    expect(
      await sourceWithRepository.search(
        _inventoryItem(id: 'item-2', name: '   '),
      ),
      isEmpty,
    );
    expect(blankRepository.calls, isEmpty);
  });

  test('OFF source builds fallback ids for barcode-less results', () {
    const source = OffProductCandidateSource(repository: null);

    expect(
      source.productIdFor(
        _offResult(code: '', name: 'Bio Apfel', brand: 'NaturGut'),
      ),
      'off-bio apfel-naturgut',
    );
    expect(
      source.productIdFor(_offResult(code: '', name: '   ')),
      'off-product',
    );
  });

  test('lookUpCandidates reports a failed source when catalog and search fail '
      'and no alias exists', () async {
    final lookup = await GlobalFoodItemMatcher(
      globalFoodItemRepository: _FakeGlobalFoodItemRepository(fails: true),
      offProductSearchRepository: _FakeOffProductSearchRepository(fails: true),
    ).lookUpCandidates(_inventoryItem(id: 'item-1', name: 'Whole Milk'));

    expect(lookup.candidates, isEmpty);
    expect(lookup.sourceFailed, isTrue);
  });

  test('lookUpCandidates skips OFF search for empty names', () async {
    final repository = _FakeOffProductSearchRepository();
    final matcher = GlobalFoodItemMatcher(
      offProductSearchRepository: repository,
    );

    final candidates = (await matcher.lookUpCandidates(
      _inventoryItem(id: 'item-1', name: '   '),
    )).candidates;

    expect(candidates, isEmpty);
    expect(repository.calls, isEmpty);
    expect(matcher.defaultSelectionFor(candidates), isNull);
    expect(matcher.defaultSelectionNeedsReviewFor(candidates), isFalse);
  });

  test('lookUpCandidates maps OFF results into review candidates', () async {
    final repository = _FakeOffProductSearchRepository(
      fallbackResults: <OffProductSearchResult>[
        _offResult(
          code: '4061458029995',
          name: 'Waffelhörnchen Haselnuss-Vanille',
          brand: 'Aldi, Froneri, Mucci',
          packageWeight: '110 ml',
          imageUrl:
              'https://images.openfoodfacts.org/images/products/'
              '406/145/802/9995/front_de.3.400.jpg',
          nutrition: const GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 215,
          ),
          score: 34,
        ),
      ],
    );
    final matcher = GlobalFoodItemMatcher(
      offProductSearchRepository: repository,
    );

    final candidates = (await matcher.lookUpCandidates(
      _inventoryItem(
        id: 'item-1',
        name: 'Waffelh Edb/Nuss',
        storeName: 'Aldi Süd',
      ),
    )).candidates;

    expect(candidates, hasLength(1));
    expect(candidates.first.item.id, 'off-4061458029995');
    expect(candidates.first.reason, GlobalFoodMatchReason.externalSearch);
    expect(candidates.first.requiresPersistence, isTrue);
    expect(candidates.first.score, 34.0);
    expect(candidates.first.item.imageUrl, isNotNull);
    expect(candidates.first.item.packageWeight, '110 ml');
    expect(candidates.first.item.nutrition?.per100Kcal, 215);
    expect(matcher.defaultSelectionFor(candidates), 'off-4061458029995');
    expect(matcher.defaultSelectionNeedsReviewFor(candidates), isFalse);
  });

  test('lookUpCandidates reports sourceFailed for a failing catalog', () async {
    final matcher = GlobalFoodItemMatcher(
      globalFoodItemRepository: _FakeGlobalFoodItemRepository(fails: true),
      offProductSearchRepository: _FakeOffProductSearchRepository(),
    );

    final lookup = await matcher.lookUpCandidates(
      _inventoryItem(id: 'item-1', name: 'Whole Milk'),
    );

    expect(lookup.sourceFailed, isTrue);
  });

  test(
    'lookUpCandidates reports sourceFailed for a failing product search',
    () async {
      final matcher = GlobalFoodItemMatcher(
        globalFoodItemRepository: _FakeGlobalFoodItemRepository(),
        offProductSearchRepository: _FakeOffProductSearchRepository(
          fails: true,
        ),
      );

      final lookup = await matcher.lookUpCandidates(
        _inventoryItem(id: 'item-1', name: 'Whole Milk'),
      );

      expect(lookup.sourceFailed, isTrue);
    },
  );

  test(
    'lookUpCandidates does not report sourceFailed when both answer',
    () async {
      final matcher = GlobalFoodItemMatcher(
        globalFoodItemRepository: _FakeGlobalFoodItemRepository(),
        offProductSearchRepository: _FakeOffProductSearchRepository(),
      );

      final lookup = await matcher.lookUpCandidates(
        _inventoryItem(id: 'item-1', name: 'Whole Milk'),
      );

      expect(lookup.sourceFailed, isFalse);
    },
  );

  test(
    'lookUpCandidates keeps OFF candidates when the catalog fails',
    () async {
      final matcher = GlobalFoodItemMatcher(
        globalFoodItemRepository: _FakeGlobalFoodItemRepository(fails: true),
        offProductSearchRepository: _FakeOffProductSearchRepository(
          fallbackResults: <OffProductSearchResult>[
            _offResult(
              code: '222',
              name: 'Whole Milk',
              brand: 'Milsani',
              score: 20,
            ),
          ],
        ),
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Whole Milk',
          brand: 'Milsani',
          storeName: 'Aldi Süd',
        ),
      )).candidates;

      expect(candidates.map((candidate) => candidate.item.id), ['off-222']);
    },
  );

  test(
    'lookUpCandidates keeps learned aliases when the catalog fails',
    () async {
      final learnedItem = _globalItem(
        id: 'cheese',
        name: 'Gouda Scheiben',
        storeName: 'Aldi',
        brand: 'Milsani',
      );
      final matcher = GlobalFoodItemMatcher(
        globalFoodItemRepository: _FakeGlobalFoodItemRepository(fails: true),
        globalFoodReceiptAliasRepository: _FakeGlobalFoodReceiptAliasRepository(
          fallbackResults: <GlobalFoodReceiptAlias>[
            _receiptAlias(
              id: 'alias-cheese',
              receiptName: 'KAESE SCHEIBEN 150G',
              item: learnedItem,
              selectionCount: 4,
            ),
          ],
        ),
        offProductSearchRepository: _FakeOffProductSearchRepository(),
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Kaese Scheiben',
          ocrName: 'KAESE SCHEIBEN',
          brand: 'Milsani',
          storeName: 'Aldi',
        ),
      )).candidates;

      expect(candidates, isNotEmpty);
      expect(candidates.first.item.id, 'cheese');
    },
  );

  test('lookUpCandidates keeps catalog candidates when the product search '
      'fails', () async {
    final matcher = GlobalFoodItemMatcher(
      globalFoodItemRepository: _FakeGlobalFoodItemRepository(
        fallbackResults: <GlobalFoodItem>[
          _globalItem(
            id: 'global-1',
            name: 'Whole Milk',
            storeName: 'Aldi',
            brand: 'Milsani',
            barcode: '111',
          ),
        ],
      ),
      offProductSearchRepository: _FakeOffProductSearchRepository(fails: true),
    );

    final candidates = (await matcher.lookUpCandidates(
      _inventoryItem(
        id: 'item-1',
        name: 'Whole Milk',
        brand: 'Milsani',
        storeName: 'Aldi',
      ),
    )).candidates;

    expect(candidates.map((candidate) => candidate.item.id), ['global-1']);
  });

  test('lookUpCandidates keeps learned aliases when the product search '
      'fails', () async {
    final learnedItem = _globalItem(
      id: 'cheese',
      name: 'Gouda Scheiben',
      storeName: 'Aldi',
      brand: 'Milsani',
    );
    final matcher = GlobalFoodItemMatcher(
      globalFoodItemRepository: _FakeGlobalFoodItemRepository(),
      globalFoodReceiptAliasRepository: _FakeGlobalFoodReceiptAliasRepository(
        fallbackResults: <GlobalFoodReceiptAlias>[
          _receiptAlias(
            id: 'alias-cheese',
            receiptName: 'KAESE SCHEIBEN 150G',
            item: learnedItem,
            selectionCount: 4,
          ),
        ],
      ),
      offProductSearchRepository: _FakeOffProductSearchRepository(fails: true),
    );

    final candidates = (await matcher.lookUpCandidates(
      _inventoryItem(
        id: 'item-1',
        name: 'Kaese Scheiben',
        ocrName: 'KAESE SCHEIBEN',
        brand: 'Milsani',
        storeName: 'Aldi',
      ),
    )).candidates;

    expect(candidates, isNotEmpty);
    expect(candidates.first.item.id, 'cheese');
  });

  test(
    'lookUpCandidates queries global items and still keeps OFF candidates',
    () async {
      final globalRepository = _FakeGlobalFoodItemRepository(
        fallbackResults: <GlobalFoodItem>[
          _globalItem(
            id: 'global-1',
            name: 'Whole Milk',
            storeName: 'Aldi',
            brand: 'Milsani',
            barcode: '111',
          ),
        ],
      );
      final offRepository = _FakeOffProductSearchRepository(
        fallbackResults: <OffProductSearchResult>[
          _offResult(
            code: '222',
            name: 'Whole Milk',
            brand: 'Milsani',
            score: 20,
          ),
        ],
      );
      final matcher = GlobalFoodItemMatcher(
        globalFoodItemRepository: globalRepository,
        offProductSearchRepository: offRepository,
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Whole Milk',
          brand: 'Milsani',
          storeName: 'Aldi Süd',
        ),
      )).candidates;

      expect(globalRepository.calls, hasLength(1));
      expect(globalRepository.calls.single.normalizedName, 'whole milk');
      expect(globalRepository.calls.single.normalizedStoreName, 'aldi');
      expect(offRepository.calls, hasLength(1));
      expect(candidates, hasLength(2));
      expect(candidates.first.item.id, 'global-1');
      expect(candidates.first.requiresPersistence, isFalse);
      expect(candidates.last.item.id, 'off-222');
      expect(candidates.last.requiresPersistence, isTrue);
    },
  );

  test('lookUpCandidates puts receipt alias matches '
      'ahead of generic global matches', () async {
    final aliasMilk = _globalItem(
      id: 'alias-milk',
      name: 'Whole Milk',
      storeName: 'Aldi',
      brand: 'Milsani',
    );
    final aliasRepository = _FakeGlobalFoodReceiptAliasRepository(
      fallbackResults: <GlobalFoodReceiptAlias>[
        _receiptAlias(
          id: 'alias-1',
          receiptName: 'MLK 3.5%',
          item: aliasMilk,
          selectionCount: 5,
          uniqueUserCount: 2,
        ),
      ],
    );
    final globalRepository = _FakeGlobalFoodItemRepository(
      fallbackResults: <GlobalFoodItem>[
        _globalItem(
          id: 'global-milk',
          name: 'Milch 3,5%',
          storeName: 'Aldi',
          brand: 'OwnBrand',
        ),
      ],
    );
    final matcher = GlobalFoodItemMatcher(
      globalFoodItemRepository: globalRepository,
      globalFoodReceiptAliasRepository: aliasRepository,
      offProductSearchRepository: _FakeOffProductSearchRepository(),
    );

    final candidates = (await matcher.lookUpCandidates(
      _inventoryItem(
        id: 'item-1',
        name: 'Milch 3,5%',
        ocrName: 'MLK 3.5%',
        brand: 'Milsani',
        storeName: 'ALDI SUED',
      ),
    )).candidates;

    expect(aliasRepository.calls, hasLength(1));
    expect(aliasRepository.calls.single.normalizedStoreName, 'aldi');
    expect(aliasRepository.calls.single.normalizedReceiptName, 'mlk 3 5');
    expect(candidates, hasLength(2));
    expect(candidates.first.item.id, 'alias-milk');
    expect(
      candidates.first.reason,
      GlobalFoodMatchReason.receiptAliasOthersExact,
    );
    expect(candidates[1].item.id, 'global-milk');
  });

  test(
    'lookUpCandidates ranks more frequently chosen aliases higher',
    () async {
      final lessChosen = _globalItem(
        id: 'milk-low',
        name: 'Whole Milk',
        storeName: 'Aldi',
        brand: 'Milsani',
        barcode: '111',
      );
      final moreChosen = _globalItem(
        id: 'milk-high',
        name: 'Whole Milk',
        storeName: 'Aldi',
        brand: 'Milsani',
        barcode: '222',
      );
      final aliasRepository = _FakeGlobalFoodReceiptAliasRepository(
        fallbackResults: <GlobalFoodReceiptAlias>[
          _receiptAlias(
            id: 'alias-low',
            receiptName: 'MLK 3.5%',
            item: lessChosen,
            selectionCount: 2,
          ),
          _receiptAlias(
            id: 'alias-high',
            receiptName: 'MLK 3.5%',
            item: moreChosen,
            selectionCount: 8,
          ),
        ],
      );
      final matcher = GlobalFoodItemMatcher(
        globalFoodReceiptAliasRepository: aliasRepository,
        offProductSearchRepository: _FakeOffProductSearchRepository(),
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Milch 3,5%',
          ocrName: 'MLK 3.5%',
          storeName: 'Aldi',
        ),
      )).candidates;

      expect(candidates.take(2).map((item) => item.item.id), <String>[
        'milk-high',
        'milk-low',
      ]);
    },
  );

  test(
    'lookUpCandidates suggests learned aliases for similar OCR names',
    () async {
      final learnedItem = _globalItem(
        id: 'cheese',
        name: 'Gouda Scheiben',
        storeName: 'Aldi',
        brand: 'Milsani',
      );
      final aliasRepository = _FakeGlobalFoodReceiptAliasRepository(
        fallbackResults: <GlobalFoodReceiptAlias>[
          _receiptAlias(
            id: 'alias-cheese',
            receiptName: 'KAESE SCHEIBEN 150G',
            item: learnedItem,
            selectionCount: 4,
          ),
        ],
      );
      final matcher = GlobalFoodItemMatcher(
        globalFoodReceiptAliasRepository: aliasRepository,
        offProductSearchRepository: _FakeOffProductSearchRepository(),
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Kaese Scheiben',
          ocrName: 'KAESE SCHEIBEN',
          brand: 'Milsani',
          storeName: 'Aldi',
        ),
      )).candidates;

      expect(candidates, isNotEmpty);
      expect(candidates.first.item.id, 'cheese');
      // Similar, not the same text: suggested first, but not confirmed.
      expect(
        candidates.first.reason,
        GlobalFoodMatchReason.receiptAliasSuggestion,
      );
    },
  );

  test(
    'lookUpCandidates does not match unrelated items sharing only tax code B',
    () async {
      final creamCheese = _globalItem(
        id: 'frischkaese',
        name: 'Frischkäse Natur',
        storeName: 'Aldi',
      );
      final aliasRepository = _FakeGlobalFoodReceiptAliasRepository(
        fallbackResults: <GlobalFoodReceiptAlias>[
          _receiptAlias(
            id: 'alias-frischkaese',
            receiptName: 'FRISCHKAESE B',
            item: creamCheese,
            selectionCount: 5,
          ),
        ],
      );
      final matcher = GlobalFoodItemMatcher(
        globalFoodReceiptAliasRepository: aliasRepository,
        offProductSearchRepository: _FakeOffProductSearchRepository(),
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Milch 1,5%',
          ocrName: 'MILCH 1,5% B',
          storeName: 'Aldi',
        ),
      )).candidates;

      expect(
        candidates.any((candidate) => candidate.item.id == 'frischkaese'),
        isFalse,
      );
    },
  );

  test('lookUpCandidates rejects legacy alias matches based solely on short '
      'single-letter token overlap', () async {
    final creamCheese = _globalItem(
      id: 'frischkaese',
      name: 'Frischkäse Natur',
      storeName: 'Aldi',
    );
    final legacyAlias =
        _receiptAlias(
          id: 'alias-frischkaese',
          receiptName: 'FRISCHKAESE B',
          item: creamCheese,
          selectionCount: 10,
        ).copyWith(
          // Simulates old alias stored in Firestore prior to token filtering
          receiptSearchTokens: <String>[
            'frischkaese b',
            'frischkaeseb',
            'frischkaese',
            'b',
          ],
        );
    final aliasRepository = _FakeGlobalFoodReceiptAliasRepository(
      fallbackResults: <GlobalFoodReceiptAlias>[legacyAlias],
    );
    final matcher = GlobalFoodItemMatcher(
      globalFoodReceiptAliasRepository: aliasRepository,
      offProductSearchRepository: _FakeOffProductSearchRepository(),
    );

    final candidates = (await matcher.lookUpCandidates(
      _inventoryItem(
        id: 'item-1',
        name: 'Butter',
        ocrName: 'BUTTER B',
        storeName: 'Aldi',
      ),
    )).candidates;

    expect(
      candidates.any((candidate) => candidate.item.id == 'frischkaese'),
      isFalse,
    );
  });

  test('lookUpCandidates keeps local and OFF buckets '
      'separate even for same barcode', () async {
    final globalRepository = _FakeGlobalFoodItemRepository(
      fallbackResults: <GlobalFoodItem>[
        _globalItem(
          id: 'global-111',
          name: 'Whole Milk',
          storeName: 'Aldi',
          brand: 'Milsani',
          barcode: '111',
        ),
      ],
    );
    final offRepository = _FakeOffProductSearchRepository(
      fallbackResults: <OffProductSearchResult>[
        _offResult(
          code: '111',
          name: 'Whole Milk',
          brand: 'Milsani',
          score: 80,
        ),
      ],
    );
    final matcher = GlobalFoodItemMatcher(
      globalFoodItemRepository: globalRepository,
      offProductSearchRepository: offRepository,
    );

    final candidates = (await matcher.lookUpCandidates(
      _inventoryItem(
        id: 'item-1',
        name: 'Whole Milk',
        brand: 'Milsani',
        storeName: 'Aldi',
      ),
    )).candidates;

    expect(candidates, hasLength(2));
    expect(candidates.first.item.id, 'global-111');
    expect(candidates.first.requiresPersistence, isFalse);
    expect(candidates.last.item.id, 'off-111');
    expect(candidates.last.requiresPersistence, isTrue);
  });

  test(
    'lookUpCandidates prefers same-store local matches over other stores',
    () async {
      final globalRepository = _FakeGlobalFoodItemRepository(
        fallbackResults: <GlobalFoodItem>[
          _globalItem(
            id: 'aldi-milk',
            name: 'Whole Milk',
            storeName: 'Aldi',
            brand: 'Milsani',
          ),
          _globalItem(
            id: 'lidl-milk',
            name: 'Whole Milk',
            storeName: 'Lidl',
            brand: 'Milsani',
          ),
        ],
      );
      final matcher = GlobalFoodItemMatcher(
        globalFoodItemRepository: globalRepository,
        offProductSearchRepository: _FakeOffProductSearchRepository(),
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Whole Milk',
          brand: 'Milsani',
          storeName: 'ALDI SUED',
        ),
      )).candidates;

      expect(candidates, hasLength(1));
      expect(candidates.first.item.id, 'aldi-milk');
      expect(matcher.defaultSelectionFor(candidates), 'aldi-milk');
    },
  );

  test(
    'lookUpCandidates returns at most five local and five OFF candidates',
    () async {
      final globalRepository = _FakeGlobalFoodItemRepository(
        fallbackResults: List<GlobalFoodItem>.generate(
          6,
          (index) => _globalItem(
            id: 'global-$index',
            name: 'Whole Milk $index',
            storeName: 'Aldi',
            brand: 'Brand $index',
          ),
        ),
      );
      final offRepository = _FakeOffProductSearchRepository(
        fallbackResults: List<OffProductSearchResult>.generate(
          6,
          (index) => _offResult(
            code: '200$index',
            name: 'Whole Milk OFF $index',
            brand: 'OffBrand $index',
            score: 90 - index.toDouble(),
          ),
        ),
      );
      final matcher = GlobalFoodItemMatcher(
        globalFoodItemRepository: globalRepository,
        offProductSearchRepository: offRepository,
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Whole Milk',
          brand: 'Milsani',
          storeName: 'Aldi',
        ),
      )).candidates;

      expect(candidates, hasLength(10));
      expect(
        candidates.take(5).every((candidate) => !candidate.requiresPersistence),
        isTrue,
      );
      expect(
        candidates.skip(5).every((candidate) => candidate.requiresPersistence),
        isTrue,
      );
    },
  );

  test(
    'lookUpCandidates preserves duplicate OFF barcode results in server order',
    () async {
      final repository = _FakeOffProductSearchRepository(
        fallbackResults: <OffProductSearchResult>[
          _offResult(
            code: '4316268538503',
            name: 'Sonnenblumenkerne',
            brand: 'BioBio',
            score: 10,
          ),
          _offResult(
            code: '4316268538503',
            name: 'Sonnenblumenkerne',
            brand: 'BioBio',
            score: 80,
          ),
        ],
      );
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(id: 'item-1', name: 'Sonnenblumenkerne'),
      )).candidates;

      expect(candidates, hasLength(2));
      expect(candidates.first.item.id, 'off-4316268538503');
      expect(candidates.first.score, 10);
      expect(candidates.last.score, 80);
    },
  );

  test(
    'lookUpCandidates preserves duplicate barcode-less OFF results',
    () async {
      final repository = _FakeOffProductSearchRepository(
        fallbackResults: <OffProductSearchResult>[
          _offResult(code: '', name: 'Bio Apfel', brand: 'NaturGut', score: 20),
          _offResult(
            code: '   ',
            name: 'BIO APFEL',
            brand: 'naturgut',
            score: 60,
          ),
        ],
      );
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      final candidates = (await matcher.lookUpCandidates(
        _inventoryItem(id: 'item-1', name: 'Bio Apfel'),
      )).candidates;

      expect(candidates, hasLength(2));
      expect(candidates.first.item.name, 'Bio Apfel');
      expect(candidates.first.item.brand, 'NaturGut');
      expect(candidates.first.score, 20);
      expect(candidates.last.item.name, 'BIO APFEL');
      expect(candidates.last.item.brand, 'naturgut');
      expect(candidates.last.score, 60);
    },
  );

  test(
    'lookUpCandidates forwards Netto brand and weight to OFF search',
    () async {
      final repository = _FakeOffProductSearchRepository();
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Lasagne Bolognese',
          brand: 'Cucina',
          storeName: 'Netto Marken-Discount',
          weight: '1000 g',
        ),
      );

      expect(repository.calls, hasLength(1));
      expect(repository.calls.single.query, 'Lasagne Bolognese');
      expect(repository.calls.single.store, 'Netto');
      expect(repository.calls.single.brand, 'Cucina');
      expect(repository.calls.single.weight, '1000 g');
      expect(repository.calls.single.limit, 5);
      expect(repository.calls.single.isReceiptLine, isTrue);
    },
  );

  test(
    'lookUpCandidates sends the receipt line with brand and weight unchanged',
    () async {
      final repository = _FakeOffProductSearchRepository();
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'SG GGN Raeucherlachs 200g',
          brand: 'SG GGN',
          storeName: 'Netto',
          weight: '200g',
        ),
      );

      expect(repository.calls.single.query, 'SG GGN Raeucherlachs 200g');
      expect(repository.calls.single.store, 'Netto');
      expect(repository.calls.single.brand, 'SG GGN');
      expect(repository.calls.single.weight, '200g');
    },
  );

  test(
    'lookUpCandidates derives Aldi from the OCR brand when needed',
    () async {
      final repository = _FakeOffProductSearchRepository();
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'TK Snack-Sortiment',
          brand: 'Aldi Süd',
          storeName: 'Unknown',
        ),
      );

      expect(repository.calls.single.store, 'Aldi');
      // The server ignores a brand that only names the store.
      expect(repository.calls.single.brand, 'Aldi Süd');
      expect(repository.calls.single.weight, isNull);
    },
  );

  test('lookUpCandidates leaves a Netto brand that '
      'repeats the store to the server', () async {
    final repository = _FakeOffProductSearchRepository();
    final matcher = GlobalFoodItemMatcher(
      offProductSearchRepository: repository,
    );

    await matcher.lookUpCandidates(
      _inventoryItem(
        id: 'item-1',
        name: 'R-Hackfleisc',
        brand: 'Netto Marken-Discount',
        storeName: 'Netto',
        weight: '800g',
      ),
    );

    expect(repository.calls.single.store, 'Netto');
    expect(repository.calls.single.brand, 'Netto Marken-Discount');
    expect(repository.calls.single.weight, '800g');
  });

  test(
    'lookUpCandidates forwards brand and optional weight for DE fallback',
    () async {
      final repository = _FakeOffProductSearchRepository();
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Pils Stubbi',
          brand: 'Bitburger',
          storeName: 'Kaufland',
          weight: '20x0.33l',
        ),
      );

      expect(repository.calls.single.store, 'Kaufland');
      expect(repository.calls.single.brand, 'Bitburger');
      expect(repository.calls.single.weight, '20x0.33l');
    },
  );

  test(
    'lookUpCandidates sends a canonical receipt store to OFF search',
    () async {
      final repository = _FakeOffProductSearchRepository();
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Weidemilch',
          storeName: 'NETTO MARKEN-DISCOUNT Filiale 123',
        ),
      );

      expect(repository.calls.single.store, 'Netto');
    },
  );

  test(
    'lookUpCandidates leaves a brand that repeats the store to the server',
    () async {
      final repository = _FakeOffProductSearchRepository();
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      await matcher.lookUpCandidates(
        _inventoryItem(
          id: 'item-1',
          name: 'Cashews Sour Creme Onion',
          brand: 'Kaufland',
          storeName: 'Kaufland',
        ),
      );

      expect(repository.calls.single.store, 'Kaufland');
      expect(repository.calls.single.brand, 'Kaufland');
      expect(repository.calls.single.weight, isNull);
    },
  );

  test(
    'lookUpCandidatesByItemId keeps each OFF response tied to its item',
    () async {
      final repository = _FakeOffProductSearchRepository(
        resultsByQuery: <String, List<OffProductSearchResult>>{
          'Milk': <OffProductSearchResult>[
            _offResult(code: '1', name: 'Milk', score: 80),
          ],
          'Bread': <OffProductSearchResult>[
            _offResult(code: '2', name: 'Bread', score: 70),
          ],
        },
      );
      final matcher = GlobalFoodItemMatcher(
        offProductSearchRepository: repository,
      );

      final results = await matcher.findCandidatesByItemId(<InventoryItem>[
        _inventoryItem(id: 'item-1', name: 'Milk'),
        _inventoryItem(id: 'item-2', name: 'Bread'),
      ]);

      expect(results['item-1']?.candidates.single.item.id, 'off-1');
      expect(results['item-2']?.candidates.single.item.id, 'off-2');
      expect(
        results['item-1']?.candidates.single.item.name,
        isNot(results['item-2']?.candidates.single.item.name),
      );
      expect(repository.calls, hasLength(2));
    },
  );

  group('exact aliases rank before any score', () {
    final line = _inventoryItem(
      id: 'item-1',
      name: 'Milch 3,5%',
      ocrName: 'MLK 3.5%',
      brand: 'Milsani',
      storeName: 'ALDI SUED',
    );

    GlobalFoodItem alias(String id, String name, {String? barcode}) =>
        _globalItem(
          id: id,
          name: name,
          storeName: 'Aldi',
          brand: 'Milsani',
          barcode: barcode,
        );

    GlobalFoodItemMatcher matcherWith({
      required List<GlobalFoodReceiptAlias> aliases,
      List<GlobalFoodItem> catalog = const <GlobalFoodItem>[],
      List<OffProductSearchResult> server = const <OffProductSearchResult>[],
    }) => GlobalFoodItemMatcher(
      globalFoodItemRepository: _FakeGlobalFoodItemRepository(
        fallbackResults: catalog,
      ),
      globalFoodReceiptAliasRepository: _FakeGlobalFoodReceiptAliasRepository(
        fallbackResults: aliases,
      ),
      offProductSearchRepository: _FakeOffProductSearchRepository(
        fallbackResults: server,
      ),
    );

    test('a similar alias with many users does not displace the own exact '
        'alias of the same product', () async {
      final milk = alias('milk', 'Whole Milk');
      final candidates = (await matcherWith(
        aliases: [
          _receiptAlias(
            id: 'similar',
            receiptName: 'MLK 3.5% BIO',
            item: milk,
            selectionCount: 9,
            uniqueUserCount: 9,
          ),
          _receiptAlias(
            id: 'own',
            receiptName: 'MLK 3.5%',
            item: milk,
            selectionCount: 1,
            isOwnChoice: true,
          ),
        ],
      ).lookUpCandidates(line)).candidates;

      expect(candidates.first.item.id, 'milk');
      expect(
        candidates.first.reason,
        GlobalFoodMatchReason.receiptAliasOwnExact,
      );
      expect(candidates.where((c) => c.item.id == 'milk'), hasLength(1));
    });

    test(
      'the cut keeps the own exact alias although others score higher',
      () async {
        final candidates = (await matcherWith(
          aliases: [
            _receiptAlias(
              id: 'own',
              receiptName: 'MLK 3.5%',
              item: alias('milk', 'Whole Milk'),
              selectionCount: 1,
              isOwnChoice: true,
            ),
          ],
          catalog: [
            for (var i = 0; i < 8; i++)
              alias('global-$i', 'Milch 3,5%', barcode: '400000000000$i'),
          ],
        ).lookUpCandidates(line)).candidates;

        expect(candidates.first.item.id, 'milk');
        expect(
          candidates.first.reason,
          GlobalFoodMatchReason.receiptAliasOwnExact,
        );
      },
    );

    test(
      "others' exact alias beats a higher score, own exact stays first",
      () async {
        final candidates = (await matcherWith(
          aliases: [
            _receiptAlias(
              id: 'others',
              receiptName: 'MLK 3.5%',
              item: alias('bio', 'Bio Milch'),
              selectionCount: 9,
              uniqueUserCount: 9,
            ),
            _receiptAlias(
              id: 'own',
              receiptName: 'MLK 3.5%',
              item: alias('milk', 'Whole Milk'),
              selectionCount: 1,
              isOwnChoice: true,
            ),
          ],
          catalog: [
            for (var i = 0; i < 8; i++)
              alias('global-$i', 'Milch 3,5%', barcode: '400000000000$i'),
          ],
        ).lookUpCandidates(line)).candidates;

        expect(candidates[0].item.id, 'milk');
        expect(candidates[1].item.id, 'bio');
        expect(
          candidates[1].reason,
          GlobalFoodMatchReason.receiptAliasOthersExact,
        );
      },
    );

    test(
      'a server hit with the barcode of an exact alias is dropped',
      () async {
        final candidates = (await matcherWith(
          aliases: [
            _receiptAlias(
              id: 'own',
              receiptName: 'MLK 3.5%',
              item: alias('milk', 'Whole Milk', barcode: '4000000000099'),
              selectionCount: 1,
              isOwnChoice: true,
            ),
          ],
          server: [
            _offResult(code: '4000000000099', name: 'Whole Milk'),
            _offResult(code: '4000000000098', name: 'Other Milk'),
          ],
        ).lookUpCandidates(line)).candidates;

        final barcodes = candidates.map((c) => c.item.normalizedBarcode);
        expect(barcodes.where((b) => b == '4000000000099'), hasLength(1));
        expect(candidates.first.item.id, 'milk');
        expect(candidates.map((c) => c.item.name), contains('Other Milk'));
      },
    );

    test('a server hit with the barcode of a similar alias is kept', () async {
      final candidates = (await matcherWith(
        aliases: [
          _receiptAlias(
            id: 'similar',
            receiptName: 'MLK 3.5% BIO',
            item: alias('milk', 'Whole Milk', barcode: '4000000000099'),
            selectionCount: 1,
          ),
        ],
        server: [_offResult(code: '4000000000099', name: 'Whole Milk')],
      ).lookUpCandidates(line)).candidates;

      expect(candidates, isNotEmpty);
    });
  });
}
