// Harness of E11: the real YamtReceiptStorageGateway over fake repositories
// that can fail part way. Needs the seams of draft_harness.dart (the gateway
// gets `draftStore:`; the receipt carries `draftId`).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/contracts/receipt_storage_gateway.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

import 'draft_harness.dart';

/// Counts write calls over all three repositories and can fail from the Nth
/// call on, optionally after the failing call wrote its data.
class WritePlan {
  int calls = 0;
  int? failFrom;
  bool writeThenThrow = false;

  bool get failingNow => failFrom != null && calls >= failFrom!;
}

/// Vorrat that stops after [itemLimit] items or fails on every write.
class FlakyInventory implements InventoryItemRepository {
  new(this.plan);

  final WritePlan plan;
  List<InventoryItem> items = <InventoryItem>[];

  /// At most this many items are ever stored; a write that would store more
  /// stores up to the limit, then throws.
  int? itemLimit;

  /// Every write throws and stores nothing.
  bool failAll = false;

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    yield List.of(items);
  }

  @override
  Future<List<InventoryItem>> readAll() async => List.of(items);

  @override
  Future<List<InventoryItem>> readAllForChange() async => List.of(items);

  Future<bool> _write(List<InventoryItem> incoming) async {
    plan.calls++;
    if (failAll || (plan.failingNow && !plan.writeThenThrow)) {
      throw Exception('write failed');
    }
    final room = itemLimit == null
        ? incoming.length
        : itemLimit! - items.length;
    final writable = incoming.take(room < 0 ? 0 : room).toList();
    for (final item in writable) {
      items
        ..removeWhere((i) => i.id == item.id)
        ..add(item);
    }
    if (writable.length < incoming.length) throw Exception('connection lost');
    if (plan.failingNow) throw Exception('dropped after writing');
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> items) => _write(items);

  @override
  Future<bool> save(InventoryItem item) => _write([item]);

  /// Deleting fails (returns false) while true.
  bool failDelete = false;

  @override
  Future<bool> delete(String itemId) async {
    if (failDelete) return false;
    items.removeWhere((i) => i.id == itemId);
    return true;
  }
}

/// Catalog that stores by id, like Firestore's set.
class FlakyCatalog implements GlobalFoodItemRepository {
  new(this.plan);

  final WritePlan plan;
  final Map<String, GlobalFoodItem> stored = <String, GlobalFoodItem>{};
  bool failAll = false;

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async {
    plan.calls++;
    if (failAll || (plan.failingNow && !plan.writeThenThrow)) {
      throw Exception('write failed');
    }
    for (final item in items) {
      stored[item.id] = item;
    }
    if (plan.failingNow) throw Exception('dropped after writing');
    return true;
  }

  @override
  Future<bool> saveAll(List<GlobalFoodItem> items) => appendAll(items);

  @override
  Stream<List<GlobalFoodItem>> watchAll() async* {
    yield stored.values.toList();
  }

  @override
  Future<List<GlobalFoodItem>> readAll() async => stored.values.toList();

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async => stored.values.toList();
}

/// Alias store that counts every alias a successful write brought in.
class FlakyAliases implements GlobalFoodReceiptAliasRepository {
  new(this.plan);

  final WritePlan plan;

  /// Every alias written, one entry per write, in order.
  final List<GlobalFoodReceiptAlias> written = <GlobalFoodReceiptAlias>[];
  bool failAll = false;

  int writtenFor(String printedLine) =>
      written.where((a) => a.receiptName == printedLine).length;

  @override
  Future<bool> appendAll(List<GlobalFoodReceiptAlias> aliases) async {
    plan.calls++;
    if (failAll || (plan.failingNow && !plan.writeThenThrow)) {
      throw Exception('write failed');
    }
    written.addAll(aliases);
    if (plan.failingNow) throw Exception('dropped after writing');
    return true;
  }

  @override
  Future<List<GlobalFoodReceiptAlias>> searchCandidates({
    required String normalizedStoreName,
    required String normalizedReceiptName,
    int limit = 5,
  }) async => const [];
}

/// The example receipt of E11: five lines, "Bananen Lose MT" (1 kg) picked
/// as "Bananen", "Hafermilch" picked as a product created in this review,
/// three more lines with existing products.
ScannedReceipt e11Receipt(String draftId) {
  ReceiptLineItem line(
    String id,
    String printed,
    ProductCandidate product, {
    String? unit,
  }) => ReceiptLineItem(
    id: id,
    rawName: printed,
    totalPrice: 1.5,
    unit: unit,
    status: ReceiptItemStatus.confirmed,
    matchedProduct: product,
  );
  return ScannedReceipt(
    id: 'receipt-e11',
    draftId: draftId,
    storeName: 'REWE',
    dateTime: DateTime(2026, 12, 8),
    items: [
      line(
        'l1',
        'Bananen Lose MT',
        const ProductCandidate(id: 'p-bananen', name: 'Bananen'),
        unit: 'kg',
      ),
      line(
        'l2',
        'Hafermilch',
        const ProductCandidate(
          id: 'p-hafermilch',
          name: 'Hafermilch',
          requiresPersistence: true,
        ),
      ),
      line(
        'l3',
        'Butter',
        const ProductCandidate(id: 'p-butter', name: 'Butter'),
      ),
      line('l4', 'Eier', const ProductCandidate(id: 'p-eier', name: 'Eier')),
      line('l5', 'Brot', const ProductCandidate(id: 'p-brot', name: 'Brot')),
    ],
  );
}

/// Three failing leaf repositories and a real draft repository over a temp
/// directory. The gateway comes from `receiptStorageGatewayProvider`, as in
/// the app; each [gateway] call builds a new container, like a restart.
class SaveRig {
  new() {
    inventory = FlakyInventory(plan);
    catalog = FlakyCatalog(plan);
    aliases = FlakyAliases(plan);
  }

  final WritePlan plan = WritePlan();
  late final FlakyInventory inventory;
  late final FlakyCatalog catalog;
  late final FlakyAliases aliases;
  late ReceiptDraftRepository drafts;
  late String draftId;
  late ScannedReceipt receipt;

  /// Makes the draft of the example receipt, with its analysis.
  Future<void> start({
    ScannedReceipt Function(String draftId)? receiptOf,
    int photos = 1,
  }) async {
    final root = await tempRoot();
    final paths = [
      for (var i = 0; i < photos; i++) await writePhoto('p$i.jpg', 'P$i'),
    ];
    drafts = ReceiptDraftRepository(root: root);
    final draft = await drafts.create(
      uid: 'u1',
      sourcePaths: paths,
      takenAt: DateTime(2026, 12, 9, 14, 30),
    );
    draftId = draft.id;
    receipt = (receiptOf ?? e11Receipt)(draftId);
    await drafts.saveAnalysis(draftId, drafts.beginAnalysis(draftId), receipt);
  }

  /// The draft as the repository holds it now.
  Future<ReceiptDraft> draft() async => (await drafts.load(draftId))!;

  /// Overrides that give the production providers the leaf repositories and
  /// the draft repository of this rig.
  List<Override> get overrides => [
    ...leafOverrides,
    receiptDraftRepositoryProvider.overrideWithValue(drafts),
  ];

  /// Only the leaf repositories, for a caller that wires the drafts itself.
  List<Override> get leafOverrides => [
    inventoryItemRepositoryProvider.overrideWithValue(inventory),
    globalFoodItemRepositoryProvider.overrideWithValue(catalog),
    globalFoodReceiptAliasRepositoryProvider.overrideWithValue(aliases),
  ];

  /// The production gateway over the leaf repositories of this rig.
  ReceiptStorageGateway gateway() {
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    return container.read(receiptStorageGatewayProvider);
  }

  /// Saves the example receipt; returns whether the save threw.
  Future<bool> save() async {
    try {
      await gateway().saveReceipt(
        receipt: receipt,
        items: receipt.savableItems,
      );
      return false;
    } on Object {
      return true;
    }
  }

  List<String> get vorratNames => inventory.items.map((i) => i.name).toList();

  int countOf(String name) => vorratNames.where((n) => n == name).length;

  InventoryItem item(String name) =>
      inventory.items.firstWhere((i) => i.name == name);
}
