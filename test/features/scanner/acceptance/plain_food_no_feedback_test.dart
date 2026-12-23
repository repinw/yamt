// GF6 / scanner B7: nothing of a plain food reaches other users, so a receipt
// line with a plain food sends no selection feedback, also when the cook typed
// a barcode for it. A line with an ordinary product still sends its feedback.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/off_selection_feedback_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/scanner/data/adapters/'
    'yamt_receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';

import '../../inventory/support/generic_food_ways_support.dart';
import 'share_harness.dart';

class _RecordingFeedback implements OffSelectionFeedbackRepository {
  final List<OffSelectionFeedback> sent = [];

  @override
  Future<void> report(List<OffSelectionFeedback> entries) async =>
      sent.addAll(entries);
}

const _plainBarcode = '4000000000031';
const _plainLine = 'REIS 1KG';
const _productLine = 'BOOSTER MATE MANGO';

Future<ProductCandidate> _plainFoodWithTypedBarcode() async {
  final picked = YamtReceiptManualProductPicker.mapResultToCandidate(
    await plainFoodResult(
      serverReisRoh,
      name: 'Reis, roh',
      amount: const GenericFoodMeasure(100),
    ),
  );
  // The cook types a barcode for it in the editor.
  return picked.copyWith(barcode: _plainBarcode);
}

ScannedReceipt Function(String) _receiptOf(List<ReceiptLineItem> lines) =>
    (draftId) => ScannedReceipt(
      id: 'receipt-gf6',
      draftId: draftId,
      storeName: 'REWE',
      dateTime: DateTime(2026, 12, 23),
      items: lines,
    );

Future<({ShareRig rig, _RecordingFeedback feedback})> _saveThroughController(
  List<ReceiptLineItem> lines,
) async {
  final rig = ShareRig();
  await rig.save.start(receiptOf: _receiptOf(lines));
  final feedback = _RecordingFeedback();
  final container = ProviderContainer(
    overrides: [
      ...rig.save.overrides,
      globalBarcodeCandidateRepositoryProvider.overrideWithValue(rig.barcodes),
      offSelectionFeedbackRepositoryProvider.overrideWithValue(feedback),
    ],
  );
  addTearDown(container.dispose);
  final provider = receiptReviewControllerProvider(rig.save.receipt);
  container.listen(provider, (_, _) {});
  final saved = await container.read(provider.notifier).saveReceipt();
  expect(saved, isTrue, reason: 'the save worked');
  await Future<void>.delayed(Duration.zero);
  return (rig: rig, feedback: feedback);
}

ReceiptLineItem _line(String id, String printed, ProductCandidate product) =>
    ReceiptLineItem(
      id: id,
      rawName: printed,
      totalPrice: 1.99,
      status: ReceiptItemStatus.confirmed,
      matchedProduct: product,
    );

void main() {
  test('GF6: a plain food with a typed barcode sends no selection feedback, '
      'an ordinary product on the same receipt still does', () async {
    final result = await _saveThroughController([
      _line('l1', _plainLine, await _plainFoodWithTypedBarcode()),
      _line('l2', _productLine, serverHit()),
    ]);

    final sent = result.feedback.sent;
    expect(
      sent.where((f) => f.receiptLine == _plainLine || f.code == _plainBarcode),
      isEmpty,
      reason: 'nothing of the plain food is sent',
    );
    expect(sent, hasLength(1), reason: 'only the ordinary product');
    expect(sent.single.receiptLine, _productLine);
    expect(sent.single.code, exampleBarcode);
  });

  test('GF6: the plain food with a typed barcode is saved as a plain food '
      'that shares nothing', () async {
    final result = await _saveThroughController([
      _line('l1', _plainLine, await _plainFoodWithTypedBarcode()),
    ]);

    final items = result.rig.save.inventory.items;
    expect(items, hasLength(1));
    expect(items.single.genericFood, isNotNull, reason: 'the plain food');
    expect(result.rig.catalog, isEmpty, reason: 'nothing in the catalog');
    expect(result.rig.barcodes.calls, isEmpty, reason: 'no barcode record');
    expect(result.feedback.sent, isEmpty, reason: 'no selection feedback');
  });

  test('GF6: control, an ordinary product alone sends its feedback', () async {
    final result = await _saveThroughController([
      _line('l2', _productLine, serverHit()),
    ]);

    expect(result.feedback.sent, hasLength(1));
    expect(result.feedback.sent.single.code, exampleBarcode);
  });
}
