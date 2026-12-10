import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yamt/features/inventory/data/off_selection_feedback_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/contracts/receipt_storage_gateway.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';

import '../../acceptance/draft_harness.dart';
import '../../fakes/fake_receipt_storage_gateway.dart';
import '../../fakes/in_memory_draft_repository.dart';

void main() {
  late InMemoryDraftStore drafts;
  late FakeReceiptStorageGateway gateway;
  late ProviderContainer container;
  late ScannedReceipt receipt;

  setUp(() async {
    drafts = InMemoryDraftStore();
    gateway = FakeReceiptStorageGateway();
    final draft = await drafts.create(
      uid: 'u1',
      sourcePaths: const ['a.jpg'],
      takenAt: DateTime(2026, 12, 9),
    );
    receipt = sampleReceipt(draftId: draft.id);
    await keepAnalysis(drafts, draft.id, receipt);
    container = ProviderContainer(
      overrides: [
        receiptDraftRepositoryProvider.overrideWithValue(drafts),
        receiptStorageGatewayProvider.overrideWithValue(gateway),
        offSelectionFeedbackRepositoryProvider.overrideWithValue(
          HttpOffSelectionFeedbackRepository(
            client: MockClient((_) async => http.Response('{}', 200)),
            feedbackUri: Uri.parse('https://search.test/feedback'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(receiptReviewControllerProvider(receipt), (_, _) {});
  });

  ReceiptReviewController controller() =>
      container.read(receiptReviewControllerProvider(receipt).notifier);

  ScannedReceipt stored() => drafts.current('u1').single.receipt!;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('every change is written to the draft at once', () async {
    controller()
      ..updateQuantity('l1', 3)
      ..updatePrice('l1', 2.49)
      ..toggleIgnore('l3')
      ..updateStoreName('Edeka')
      ..updateDateTime(DateTime(2026, 12, 7))
      ..addItem(
        const ReceiptLineItem(id: 'hand', rawName: 'Zeitung', totalPrice: 2),
      );
    await settle();

    final saved = stored();
    expect(saved.items.firstWhere((l) => l.id == 'l1').quantity, 3);
    expect(saved.items.firstWhere((l) => l.id == 'l1').totalPrice, 2.49);
    expect(
      saved.items.firstWhere((l) => l.id == 'l3').status,
      ReceiptItemStatus.ignored,
    );
    expect(saved.storeName, 'Edeka');
    expect(saved.dateTime, DateTime(2026, 12, 7));
    expect(saved.items.map((l) => l.id), contains('hand'));
  });

  test('a picked product and a removed line reach the draft', () async {
    controller()
      ..selectCandidate(
        'l3',
        const ProductCandidate(id: 'p-b', name: 'Bananen'),
      )
      ..removeItem('l2');
    await settle();

    final saved = stored();
    expect(saved.items.map((l) => l.id), ['l1', 'l3']);
    expect(
      saved.items.firstWhere((l) => l.id == 'l3').matchedProduct?.name,
      'Bananen',
    );
  });

  test('a receipt without a draft writes nothing', () async {
    final plain = sampleReceipt();
    container.listen(receiptReviewControllerProvider(plain), (_, _) {});

    container
        .read(receiptReviewControllerProvider(plain).notifier)
        .updateQuantity('l1', 5);
    await settle();

    expect(stored().items.first.quantity, 1);
  });

  ScannedReceipt ready() => receipt.copyWith(
    items: [
      for (final l in receipt.items)
        l.copyWith(
          status: ReceiptItemStatus.confirmed,
          matchedProduct:
              l.matchedProduct ?? const ProductCandidate(id: 'p', name: 'P'),
        ),
    ],
  );

  test('a successful save ends the draft', () async {
    final readyReceipt = ready();
    container.listen(receiptReviewControllerProvider(readyReceipt), (_, _) {});
    final c = container.read(
      receiptReviewControllerProvider(readyReceipt).notifier,
    );

    final saved = await c.saveReceipt();

    expect(saved, isTrue);
    expect(gateway.savedReceipts, hasLength(1));
    expect(drafts.finished, [readyReceipt.draftId]);
    expect(drafts.current('u1'), isEmpty);
  });

  test('a failed save keeps the draft and sets saveFailed', () async {
    final readyReceipt = ready();
    container.listen(receiptReviewControllerProvider(readyReceipt), (_, _) {});
    final c = container.read(
      receiptReviewControllerProvider(readyReceipt).notifier,
    );
    gateway.errorToThrowOnSave = Exception('offline');

    final saved = await c.saveReceipt();

    final state = container.read(receiptReviewControllerProvider(readyReceipt));
    expect(saved, isFalse);
    expect(state.saveFailed, isTrue);
    expect(state.isSaving, isFalse);
    expect(state.saveSuccess, isFalse);
    expect(drafts.finished, isEmpty);
    expect(drafts.current('u1'), hasLength(1));

    gateway.errorToThrowOnSave = null;
    expect(await c.saveReceipt(), isTrue);
    expect(
      container.read(receiptReviewControllerProvider(readyReceipt)).saveFailed,
      isFalse,
    );
  });

  test('leaving the review during the save still ends the draft', () async {
    final slow = _SlowGateway();
    final readyReceipt = ready();
    final scoped = ProviderContainer(
      overrides: [
        receiptDraftRepositoryProvider.overrideWithValue(drafts),
        receiptStorageGatewayProvider.overrideWithValue(slow),
        offSelectionFeedbackRepositoryProvider.overrideWithValue(
          HttpOffSelectionFeedbackRepository(
            client: MockClient((_) async => http.Response('{}', 200)),
            feedbackUri: Uri.parse('https://search.test/feedback'),
          ),
        ),
      ],
    );
    addTearDown(scoped.dispose);
    final page = scoped.listen(
      receiptReviewControllerProvider(readyReceipt),
      (_, _) {},
    );
    final saving = scoped
        .read(receiptReviewControllerProvider(readyReceipt).notifier)
        .saveReceipt();

    page.close(); // the cook leaves the page
    await settle();
    slow.finish.complete();
    final saved = await saving;

    expect(saved, isTrue);
    expect(slow.saved, isTrue);
    expect(drafts.finished, [readyReceipt.draftId]);
    expect(drafts.current('u1'), isEmpty);
  });
}

/// A gateway whose save waits until the test lets it finish.
class _SlowGateway implements ReceiptStorageGateway {
  final Completer<void> finish = Completer<void>();
  bool saved = false;

  @override
  Future<void> saveReceipt({
    required ScannedReceipt receipt,
    required List<ReceiptLineItem> items,
  }) async {
    await finish.future;
    saved = true;
  }

  @override
  Future<void> removeSavedLines({
    required String draftId,
    required Set<String> lineIds,
  }) async {}

  @override
  Future<void> learnAlias({
    required String rawLineText,
    required String productId,
    String? storeName,
  }) async {}
}
