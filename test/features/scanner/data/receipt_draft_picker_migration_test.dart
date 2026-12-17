import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

import '../acceptance/draft_harness.dart';
import '../acceptance/share_harness.dart';

/// A receipt.json from before 3.12.0: the picker gave every product of the
/// cook the source manualSearch, and its own item id `picker_<n>`.
void main() {
  ProductCandidate candidate(String id) => ProductCandidate(
    id: id,
    name: exampleName,
    barcode: exampleBarcode,
    source: CandidateSource.manualSearch,
  );

  ScannedReceipt receiptOf(String draftId, ProductCandidate product) =>
      ScannedReceipt(
        id: 'receipt-old',
        draftId: draftId,
        storeName: 'REWE',
        dateTime: DateTime(2026, 12, 10),
        items: [
          ReceiptLineItem(
            id: 'l1',
            rawName: printedLine,
            totalPrice: 1.29,
            status: ReceiptItemStatus.confirmed,
            matchedProduct: product,
            candidates: [product],
          ),
        ],
      );

  Future<ScannedReceipt> readBack(ProductCandidate product) async {
    final drafts = ReceiptDraftRepository(root: await tempRoot());
    final photo = await writePhoto('a.jpg', 'A');
    final draft = await drafts.create(
      uid: 'u1',
      sourcePaths: [photo],
      takenAt: DateTime(2026, 12, 10),
    );
    await drafts.saveAnalysis(
      draft.id,
      drafts.beginAnalysis(draft.id),
      receiptOf(draft.id, product),
    );
    return (await drafts.load(draft.id))!.receipt!;
  }

  test('manualSearch with a picker id reads as created, matched product and '
      'candidates', () async {
    final read = await readBack(candidate('picker_123'));

    final line = read.items.single;
    expect(line.matchedProduct!.source, CandidateSource.created);
    expect(line.matchedProduct!.id, 'picker_123');
    expect(line.candidates.single.source, CandidateSource.created);
  });

  test('manualSearch with a catalog id stays', () async {
    final read = await readBack(candidate('cat-1'));

    final line = read.items.single;
    expect(line.matchedProduct!.source, CandidateSource.manualSearch);
    expect(line.candidates.single.source, CandidateSource.manualSearch);
  });

  test(
    'saving such a draft shares nothing and the item has no catalog id',
    () async {
      final rig = ShareRig();
      await rig.save.start(
        receiptOf: (id) => receiptOf(id, candidate('picker_123')),
      );
      rig.save.receipt = (await rig.save.draft()).receipt!;

      expect(await rig.again(), isFalse);

      expect(rig.catalog, isEmpty);
      expect(rig.barcodes.calls, isEmpty);
      final item = rig.save.inventory.items.single;
      // No catalog id: only the pending id of the item itself.
      expect(item.globalFoodItemId, startsWith('pending-'));
      expect(item.globalFoodItemId, isNot('picker_123'));
      expect(item.name, exampleName);
    },
  );
}
