import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

class _FakeGlobalFoodItemStore implements GlobalFoodItemStore {
  new({List<GlobalFoodItemDocument>? initialDocuments})
    : _documents = initialDocuments ?? <GlobalFoodItemDocument>[];

  List<GlobalFoodItemDocument> _documents;

  /// The barcode of the last search.
  String? lastSearchedBarcode;

  bool upsertAllShouldFail = false;
  bool searchShouldThrow = false;
  Duration upsertDelay = Duration.zero;
  int _activeUpserts = 0;
  int maxConcurrentUpserts = 0;

  @override
  Future<List<GlobalFoodItemDocument>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    if (searchShouldThrow) {
      throw StateError('search failed');
    }
    lastSearchedBarcode = barcode;

    final normalizedTokenSet = searchTokens
        .map((token) => token.trim())
        .toSet();
    return _copyDocuments()
        .where(
          (document) =>
              (normalizedName != null &&
                  document.data['normalized_name'] == normalizedName) ||
              (normalizedStoreName != null &&
                  document.data['normalized_store_name'] ==
                      normalizedStoreName) ||
              (barcode != null && document.data['barcode'] == barcode) ||
              (foodFingerprint != null &&
                  document.data['food_fingerprint'] == foodFingerprint) ||
              _matchesAnyToken(
                document: document,
                searchTokens: normalizedTokenSet,
              ),
        )
        .take(limit)
        .toList(growable: false);
  }

  @override
  Future<bool> upsertAll({
    required Map<String, Map<String, dynamic>> documentsById,
  }) async {
    if (upsertAllShouldFail) {
      return false;
    }

    _activeUpserts++;
    if (_activeUpserts > maxConcurrentUpserts) {
      maxConcurrentUpserts = _activeUpserts;
    }

    try {
      if (upsertDelay > Duration.zero) {
        await Future<void>.delayed(upsertDelay);
      }

      final mergedById = <String, GlobalFoodItemDocument>{
        for (final document in _copyDocuments()) document.id: document,
      };
      for (final entry in documentsById.entries) {
        if (mergedById.containsKey(entry.key)) {
          continue;
        }
        mergedById[entry.key] = GlobalFoodItemDocument(
          id: entry.key,
          data: Map<String, dynamic>.from(entry.value),
        );
      }
      _documents = mergedById.values.toList(growable: false);
      return true;
    } finally {
      _activeUpserts--;
    }
  }

  List<GlobalFoodItemDocument> _copyDocuments() {
    return _documents
        .map(
          (document) => GlobalFoodItemDocument(
            id: document.id,
            data: Map<String, dynamic>.from(document.data),
          ),
        )
        .toList(growable: false);
  }

  bool _matchesAnyToken({
    required GlobalFoodItemDocument document,
    required Set<String> searchTokens,
  }) {
    final rawTokens = document.data['search_tokens'];
    if (rawTokens is! List) {
      return false;
    }
    return rawTokens
        .whereType<String>()
        .map((token) => token.trim())
        .any(searchTokens.contains);
  }
}

GlobalFoodItem _item(String id) {
  return GlobalFoodItem(
    id: id,
    foodFingerprint: '',
    name: ' Whole Milk ',
    normalizedName: '',
    searchTokens: const <String>[],
    status: GlobalFoodItemStatus.active,
    createdAt: DateTime.parse('2026-03-01T10:00:00Z'),
    updatedAt: DateTime.parse('2026-03-01T10:00:00Z'),
    brand: ' Acme ',
    category: ' Dairy ',
    barcode: ' 123456 ',
  );
}

void main() {
  test(
    'searchCandidates falls back to document id when payload id is missing',
    () async {
      final itemJson = Map<String, dynamic>.from(
        _item('doc-a').copyWith(normalizedName: 'whole milk').toJson(),
      )..remove('id');
      final store = _FakeGlobalFoodItemStore(
        initialDocuments: <GlobalFoodItemDocument>[
          GlobalFoodItemDocument(id: 'doc-a', data: itemJson),
        ],
      );
      final repository = FirestoreGlobalFoodItemRepository(store: store);

      final items = await repository.searchCandidates(
        normalizedName: 'whole milk',
      );

      expect(items.single.id, 'doc-a');
    },
  );

  test('appendAll normalizes and upserts global food items', () async {
    final store = _FakeGlobalFoodItemStore();
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    final saved = await repository.appendAll(<GlobalFoodItem>[
      _item('milk').copyWith(storeName: ' ALDI Süd '),
    ]);
    final items = await repository.searchCandidates(
      normalizedName: 'whole milk',
    );

    expect(saved, isTrue);
    expect(items, hasLength(1));
    expect(items.single.name, 'Whole Milk');
    expect(items.single.normalizedName, 'whole milk');
    expect(items.single.normalizedBrand, 'acme');
    expect(items.single.storeName, 'Aldi');
    expect(items.single.normalizedStoreName, 'aldi');
    expect(items.single.barcode, '123456');
    expect(items.single.searchTokens, containsAll(<String>['whole', 'milk']));
    expect(items.single.foodFingerprint, items.single.resolvedFoodFingerprint);
  });

  test('appendAll does not overwrite existing global food items', () async {
    final existing = _item('milk').copyWith(
      name: 'Existing Milk',
      normalizedName: 'existing milk',
      searchTokens: const <String>['existing', 'milk'],
      barcode: '999',
    );
    final store = _FakeGlobalFoodItemStore(
      initialDocuments: <GlobalFoodItemDocument>[
        GlobalFoodItemDocument(id: 'milk', data: existing.toJson()),
      ],
    );
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    final saved = await repository.appendAll(<GlobalFoodItem>[_item('milk')]);
    final items = await repository.searchCandidates(
      normalizedName: 'existing milk',
    );

    expect(saved, isTrue);
    expect(items, hasLength(1));
    expect(items.single.name, 'Existing Milk');
    expect(items.single.barcode, '999');
  });

  test('appendAll serializes concurrent writes', () async {
    final store = _FakeGlobalFoodItemStore()
      ..upsertDelay = const Duration(milliseconds: 25);
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    final first = repository.appendAll(<GlobalFoodItem>[_item('a')]);
    final second = repository.appendAll(<GlobalFoodItem>[_item('b')]);
    final result = await Future.wait<bool>(<Future<bool>>[first, second]);

    expect(result, everyElement(isTrue));
    expect(store.maxConcurrentUpserts, 1);
  });

  test('searchCandidates returns normalized matching items', () async {
    final store = _FakeGlobalFoodItemStore(
      initialDocuments: <GlobalFoodItemDocument>[
        GlobalFoodItemDocument(
          id: 'milk',
          data: _item('milk').copyWith(normalizedName: 'whole milk').toJson(),
        ),
      ],
    );
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    final items = await repository.searchCandidates(
      normalizedName: 'whole milk',
      searchTokens: const <String>['milk'],
    );

    expect(items, hasLength(1));
    expect(items.single.id, 'milk');
    expect(items.single.normalizedName, 'whole milk');
  });

  test('searchCandidates keeps the author of an item', () async {
    final store = _FakeGlobalFoodItemStore(
      initialDocuments: <GlobalFoodItemDocument>[
        GlobalFoodItemDocument(
          id: 'milk',
          data: <String, dynamic>{
            ..._item('milk').copyWith(searchTokens: ['milk']).toJson(),
            'created_by_uid': 'author',
          },
        ),
      ],
    );
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    final items = await repository.searchCandidates(
      searchTokens: const <String>['milk'],
    );

    expect(items.single.createdByUid, 'author');
  });

  test('searchCandidates supports normalized store matches', () async {
    final store = _FakeGlobalFoodItemStore(
      initialDocuments: <GlobalFoodItemDocument>[
        GlobalFoodItemDocument(
          id: 'milk',
          data: _item('milk')
              .copyWith(storeName: 'Aldi', normalizedStoreName: 'aldi')
              .toJson(),
        ),
      ],
    );
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    final items = await repository.searchCandidates(
      normalizedStoreName: 'aldi',
    );

    expect(items, hasLength(1));
    expect(items.single.id, 'milk');
    expect(items.single.storeName, 'Aldi');
  });

  test('searchCandidates throws when store search fails', () async {
    final store = _FakeGlobalFoodItemStore()..searchShouldThrow = true;
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    await expectLater(
      repository.searchCandidates(
        normalizedName: 'milk',
        searchTokens: const <String>['milk'],
      ),
      throwsA(anything),
    );
  });

  test('appendAll stores the barcode without separators', () async {
    final store = _FakeGlobalFoodItemStore();
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    await repository.appendAll(<GlobalFoodItem>[
      _item('milk').copyWith(barcode: ' 4000 4171-23 '),
    ]);
    final items = await repository.searchCandidates(barcode: '4000417123');

    expect(items.single.barcode, '4000417123');
  });

  test('searchCandidates looks up the barcode without separators', () async {
    final store = _FakeGlobalFoodItemStore();
    final repository = FirestoreGlobalFoodItemRepository(store: store);

    await repository.searchCandidates(barcode: ' 4000 4171-23 ');

    expect(store.lastSearchedBarcode, '4000417123');
  });
}
