import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_selection_feedback_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';

import '../../fakes/fake_receipt_product_resolver.dart';
import '../../fakes/fake_receipt_storage_gateway.dart';
import '../../fakes/in_memory_draft_repository.dart';

class _FakeOffSelectionFeedbackRepository
    implements OffSelectionFeedbackRepository {
  final List<OffSelectionFeedback> reported = <OffSelectionFeedback>[];

  @override
  Future<void> report(List<OffSelectionFeedback> entries) async {
    reported.addAll(entries);
  }
}

void main() {
  group('ReceiptReviewController', () {
    late FakeReceiptProductResolver fakeResolver;
    late FakeReceiptStorageGateway fakeGateway;
    late _FakeOffSelectionFeedbackRepository fakeFeedback;

    const testMilchCandidate = ProductCandidate(
      id: 'prod-milch-1',
      name: 'Ja! Frische Vollmilch 3,8% 1L',
      brand: 'Ja!',
      barcode: '4311501234567',
      imageUrl: 'https://example.com/milch.jpg',
    );

    const testBrotCandidate = ProductCandidate(
      id: 'prod-brot-2',
      name: 'Harry Vollkornbrot 500g',
      brand: 'Harry',
      barcode: '4009876543210',
    );

    const initialItem1 = ReceiptLineItem(
      id: 'item-1',
      rawName: 'JA! VOLLM. 3.8% 1L',
      totalPrice: 1.19,
      status: ReceiptItemStatus.suggested,
      candidates: [testMilchCandidate],
    );

    const initialItem2 = ReceiptLineItem(
      id: 'item-2',
      rawName: 'UNBEKANNT',
      totalPrice: 2.50,
    );

    const initialItemPfand = ReceiptLineItem(
      id: 'item-pfand',
      rawName: 'PFAND 0,25',
      totalPrice: 0.25,
      isDeposit: true,
      status: ReceiptItemStatus.confirmed,
    );

    const baseReceipt = ScannedReceipt(
      id: 'receipt-123',
      storeName: 'Rewe',
      printedTotal: 3.94, // 1.19 + 2.50 + 0.25 = 3.94
      items: [initialItem1, initialItem2, initialItemPfand],
    );

    ProviderContainer createContainer({ScannedReceipt receipt = baseReceipt}) {
      fakeResolver = FakeReceiptProductResolver();
      fakeGateway = FakeReceiptStorageGateway();
      fakeFeedback = _FakeOffSelectionFeedbackRepository();

      final container = ProviderContainer(
        overrides: [
          receiptDraftRepositoryProvider.overrideWithValue(
            InMemoryDraftStore(),
          ),
          receiptProductResolverProvider.overrideWithValue(fakeResolver),
          receiptStorageGatewayProvider.overrideWithValue(fakeGateway),
          offSelectionFeedbackRepositoryProvider.overrideWithValue(
            fakeFeedback,
          ),
        ],
      );

      addTearDown(container.dispose);
      return container;
    }

    test('Initialer Zustand spiegelt den übergebenen Beleg wider', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      );

      expect(controller.state.receipt.id, 'receipt-123');
      expect(controller.state.receipt.items.length, 3);
      expect(controller.state.isSaving, isFalse);
      expect(controller.state.isResolving, isFalse);
      expect(controller.state.saveSuccess, isFalse);
      expect(controller.state.saveFailed, isFalse);
    });

    test('updateStoreName und updateDateTime aktualisieren Kopfdaten', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      );

      final newDate = DateTime(2026, 9, 13, 10, 30);
      controller
        ..updateStoreName('Lidl')
        ..updateDateTime(newDate);

      expect(controller.state.receipt.storeName, 'Lidl');
      expect(controller.state.receipt.dateTime, newDate);
    });

    test('updateItem ersetzt Position vollständig', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      );

      final modifiedItem = initialItem1.copyWith(
        rawName: 'VOLLMILCH 3.8% KORRIGIERT',
        totalPrice: 1.09,
      );

      controller.updateItem(modifiedItem);

      expect(
        controller.state.receipt.items.first.rawName,
        'VOLLMILCH 3.8% KORRIGIERT',
      );
      expect(controller.state.receipt.items.first.totalPrice, 1.09);
    });

    test('updateQuantity passt Menge und Rechensumme an', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      )..updateQuantity('item-1', 3);

      final updatedItem = controller.state.receipt.items.first;
      expect(updatedItem.quantity, 3);
    });

    test('updatePrice passt Zeilenpreis an', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      )..updatePrice('item-1', 1.29);

      final updatedItem = controller.state.receipt.items.first;
      expect(updatedItem.totalPrice, 1.29);
      expect(controller.state.receipt.calculatedTotal, closeTo(4.04, 0.001));
    });

    test('selectCandidate bestätigt Artikel mit gewähltem Produkt', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      )..selectCandidate('item-2', testBrotCandidate);

      final item2 = controller.state.receipt.items[1];
      expect(item2.status, ReceiptItemStatus.confirmed);
      expect(item2.matchedProduct, testBrotCandidate);
      expect(item2.displayName, 'Harry Vollkornbrot 500g');
    });

    test('clearProduct lets a line with candidates suggest again', () {
      final container = createContainer();
      final controller =
          container.read(receiptReviewControllerProvider(baseReceipt).notifier)
            ..selectCandidate('item-1', testMilchCandidate)
            ..clearProduct('item-1');

      final item1 = controller.state.receipt.items.first;
      expect(item1.status, ReceiptItemStatus.suggested);
      expect(item1.matchedProduct, isNull);
      expect(item1.suggestion, testMilchCandidate);
    });

    test('clearProduct sets a line without candidates to unmatched', () {
      final container = createContainer();
      final controller =
          container.read(receiptReviewControllerProvider(baseReceipt).notifier)
            ..selectCandidate('item-2', testBrotCandidate)
            ..clearProduct('item-2');

      final item2 = controller.state.receipt.items[1];
      expect(item2.status, ReceiptItemStatus.unmatched);
      expect(item2.matchedProduct, isNull);
    });

    test('toggleIgnore ignoriert Artikel und stellt ihn wieder her', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      )..toggleIgnore('item-2');
      expect(
        controller.state.receipt.items[1].status,
        ReceiptItemStatus.ignored,
      );

      // Zweites Toggeln -> Wiederhergestellt (unmatched)
      controller.toggleIgnore('item-2');
      expect(
        controller.state.receipt.items[1].status,
        ReceiptItemStatus.unmatched,
      );
    });

    test('removeItem entfernt Position komplett', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      )..removeItem('item-pfand');

      expect(controller.state.receipt.items.length, 2);
      expect(
        controller.state.receipt.items.any((i) => i.id == 'item-pfand'),
        isFalse,
      );
    });

    test('addItem fügt vergessenen Artikel hinzu', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      );

      const newItem = ReceiptLineItem(
        id: 'new-item',
        rawName: 'APFEL',
        totalPrice: 0.99,
        status: ReceiptItemStatus.confirmed,
        matchedProduct: ProductCandidate(id: 'apfel', name: 'Apfel'),
      );

      controller.addItem(newItem);

      expect(controller.state.receipt.items.length, 4);
      expect(controller.state.receipt.calculatedTotal, closeTo(4.93, 0.001));
    });

    test('selectCandidate accepts the suggestion of a line', () {
      final container = createContainer();
      final controller = container.read(
        receiptReviewControllerProvider(baseReceipt).notifier,
      );
      final before = controller.state.receipt.items[0];
      expect(before.status, ReceiptItemStatus.suggested);
      expect(before.matchedProduct, isNull);
      expect(before.suggestion, testMilchCandidate);

      controller.selectCandidate('item-1', before.suggestion!);

      final after = controller.state.receipt.items[0];
      expect(after.status, ReceiptItemStatus.confirmed);
      expect(after.matchedProduct, testMilchCandidate);
      expect(after.suggestion, isNull);
      expect(
        controller.state.receipt.items[1].status,
        ReceiptItemStatus.unmatched,
      );
    });

    test('toggleIgnore returns a line to suggested, matched or unmatched', () {
      const matched = ReceiptLineItem(
        id: 'm',
        rawName: 'M',
        totalPrice: 1,
        status: ReceiptItemStatus.confirmed,
        matchedProduct: testMilchCandidate,
        candidates: [testMilchCandidate],
      );
      const receipt = ScannedReceipt(
        id: 'toggle',
        items: [initialItem1, initialItem2, matched],
      );
      final container = createContainer(receipt: receipt);
      final controller = container.read(
        receiptReviewControllerProvider(receipt).notifier,
      );

      ['item-1', 'item-2', 'm'].forEach(controller.toggleIgnore);
      expect(
        controller.state.receipt.items.map((i) => i.status),
        everyElement(ReceiptItemStatus.ignored),
      );

      ['item-1', 'item-2', 'm'].forEach(controller.toggleIgnore);
      final items = controller.state.receipt.items;
      expect(items[0].status, ReceiptItemStatus.suggested);
      expect(items[0].suggestion, testMilchCandidate);
      expect(items[1].status, ReceiptItemStatus.unmatched);
      expect(items[2].status, ReceiptItemStatus.confirmed);
    });

    test(
      'saveReceipt blockiert, wenn noch offene Positionen existieren',
      () async {
        final container = createContainer();
        final controller = container.read(
          receiptReviewControllerProvider(baseReceipt).notifier,
        );

        // item-2 ist noch 'unmatched'
        final success = await controller.saveReceipt();

        expect(success, isFalse);
        expect(fakeGateway.savedReceipts, isEmpty);
        expect(controller.state.openItemsBlockSave, isTrue);
      },
    );

    test(
      'saveReceipt delegiert die vollständige Speicherung an das Gateway',
      () async {
        final container = createContainer();
        final controller =
            container.read(
                receiptReviewControllerProvider(baseReceipt).notifier,
              )
              ..selectCandidate('item-1', testMilchCandidate)
              ..toggleIgnore('item-2');

        // Jetzt ist der Beleg fertig geprüft (isReadyToSave == true)
        expect(controller.state.receipt.isReadyToSave, isTrue);

        final success = await controller.saveReceipt();

        expect(success, isTrue);
        expect(controller.state.saveSuccess, isTrue);
        expect(controller.state.isSaving, isFalse);

        // Gateway prüfen:
        expect(fakeGateway.savedReceipts.length, 1);
        final savedData = fakeGateway.savedReceipts.first;
        expect(savedData.receipt.id, 'receipt-123');

        // Nur item-1 darf gespeichert werden
        // (item-2 ignoriert, Pfand gefiltert).
        expect(savedData.items.length, 1);
        expect(savedData.items.first.id, 'item-1');

        // Aliases are persisted as part of the gateway's save transaction.
        expect(fakeGateway.learnedAliases, isEmpty);
      },
    );

    test('saveReceipt meldet die gewählten Produkte an die Suche', () async {
      const receipt = ScannedReceipt(
        id: 'receipt-netto',
        storeName: 'NETTO MARKEN-DISCOUNT',
        items: [
          ReceiptLineItem(
            id: 'item-1',
            rawName: 'GL Weidemilch 1,5% 1L',
            rawBrand: 'GL',
            packageWeight: '1L',
            totalPrice: 1.19,
            status: ReceiptItemStatus.suggested,
            candidates: [testMilchCandidate, testBrotCandidate],
          ),
          ReceiptLineItem(
            id: 'item-2',
            rawName: 'UNBEKANNT',
            totalPrice: 2.50,
            status: ReceiptItemStatus.suggested,
            candidates: [ProductCandidate(id: 'local-1', name: 'Eigenes')],
          ),
        ],
      );
      final container = createContainer(receipt: receipt);
      final controller =
          container.read(receiptReviewControllerProvider(receipt).notifier)
            ..selectCandidate('item-1', testBrotCandidate)
            ..selectCandidate(
              'item-2',
              const ProductCandidate(id: 'local-1', name: 'Eigenes'),
            );

      expect(await controller.saveReceipt(), isTrue);

      // Only the item with a barcode; the other one has no OFF product.
      expect(fakeFeedback.reported, hasLength(1));
      expect(fakeFeedback.reported.single.toJson(), <String, Object>{
        'raw': 'GL Weidemilch 1,5% 1L',
        'code': '4009876543210',
        'store': 'Netto',
        'brand': 'GL',
        'weight': '1L',
        'rank': 1,
      });
    });

    test('saveReceipt meldet die Zeile eines allgemeinen Lebensmittels nicht, '
        'die eines Produkts mit Barcode im selben Beleg schon', () async {
      const plainFood = ProductCandidate(
        id: 'p-reis',
        name: 'Reis, roh',
        source: CandidateSource.plainFood,
        iconName: 'reis',
      );
      const receipt = ScannedReceipt(
        id: 'receipt-plain',
        storeName: 'Netto',
        items: [
          ReceiptLineItem(
            id: 'item-1',
            rawName: 'REIS 1KG',
            totalPrice: 1.99,
            status: ReceiptItemStatus.confirmed,
            matchedProduct: plainFood,
            candidates: [plainFood],
          ),
          ReceiptLineItem(
            id: 'item-2',
            rawName: 'HARRY VOLLKORN',
            totalPrice: 2.50,
            status: ReceiptItemStatus.suggested,
            candidates: [testBrotCandidate],
          ),
        ],
      );
      final container = createContainer(receipt: receipt);
      final controller = container.read(
        receiptReviewControllerProvider(receipt).notifier,
      )..selectCandidate('item-2', testBrotCandidate);

      expect(await controller.saveReceipt(), isTrue);

      expect(fakeFeedback.reported.map((entry) => entry.receiptLine), [
        'HARRY VOLLKORN',
      ]);
    });

    test('saveReceipt meldet nichts, wenn das Speichern scheitert', () async {
      final container = createContainer();
      fakeGateway.errorToThrowOnSave = Exception('Firestore offline');
      final controller =
          container.read(receiptReviewControllerProvider(baseReceipt).notifier)
            ..selectCandidate('item-1', testMilchCandidate)
            ..toggleIgnore('item-2');

      await controller.saveReceipt();

      expect(fakeFeedback.reported, isEmpty);
    });

    test('saveReceipt fängt Speicherfehler sauber ab', () async {
      final container = createContainer();
      fakeGateway.errorToThrowOnSave = Exception('Firestore offline');

      final controller =
          container.read(receiptReviewControllerProvider(baseReceipt).notifier)
            ..selectCandidate('item-1', testMilchCandidate)
            ..toggleIgnore('item-2');

      final success = await controller.saveReceipt();

      expect(success, isFalse);
      expect(controller.state.saveSuccess, isFalse);
      expect(controller.state.isSaving, isFalse);
      expect(controller.state.saveFailed, isTrue);
    });
  });
}
