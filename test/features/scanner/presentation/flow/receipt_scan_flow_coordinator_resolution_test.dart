import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';

import '../../fakes/receipt_scan_flow_test_harness.dart';

void main() {
  late ReceiptScanFlowTestHarness harness;

  setUp(() {
    harness = ReceiptScanFlowTestHarness();
  });

  group('ReceiptScanFlowCoordinator product resolution', () {
    testWidgets('pre-fills only the own exact alias; others only suggest', (
      tester,
    ) async {
      const exactCandidate = ProductCandidate(
        id: 'p-1',
        name: 'Frische Vollmilch 3.8%',
        source: CandidateSource.aliasExact,
      );
      const fuzzyCandidate = ProductCandidate(id: 'p-2', name: 'Bananen Bio');

      harness.fakeResolver
        ..registerCandidatesForText('VOLLMILCH', [exactCandidate])
        ..registerCandidatesForText('BANANEN', [fuzzyCandidate]);

      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'match-receipt',
        storeName: 'REWE',
        items: [
          ReceiptLineItem(id: '1', rawName: 'VOLLMILCH', totalPrice: 1.09),
          ReceiptLineItem(id: '2', rawName: 'BANANEN', totalPrice: 2.19),
        ],
      );

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/rewe.png'],
            );
          },
          child: const Text('Scan'),
        ),
      );

      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      await harness.openReview(tester);

      expect(find.text('Beleg prüfen'), findsOneWidget);
      // The own exact alias fills the line.
      expect(find.text('Frische Vollmilch 3.8%'), findsOneWidget);
      expect(find.byKey(const Key('receipt_suggestion_1')), findsNothing);
      // Any other first candidate is only a suggestion tile.
      expect(
        find.descendant(
          of: find.byKey(const Key('receipt_suggestion_2')),
          matching: find.text('Bananen Bio'),
        ),
        findsOneWidget,
      );
      expect(find.text('Bananen Bio'), findsOneWidget);
    });

    testWidgets('a suggested line has no product and keeps all candidates', (
      tester,
    ) async {
      const first = ProductCandidate(id: 'p-1', name: 'Bananen lose');
      const second = ProductCandidate(id: 'p-2', name: 'Bananenchips');
      harness.fakeResolver.registerCandidatesForText('BANANEN', [
        first,
        second,
      ]);
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'sugg-receipt',
        storeName: 'REWE',
        items: [ReceiptLineItem(id: '2', rawName: 'BANANEN', totalPrice: 2.19)],
      );

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/rewe.png'],
            );
          },
          child: const Text('Scan'),
        ),
      );
      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      final reviewed = await harness.openReview(tester);

      final line = reviewed.items.single;
      expect(line.status, ReceiptItemStatus.suggested);
      expect(line.matchedProduct, isNull);
      expect(line.candidates, [first, second]);
      expect(line.suggestion, first);
    });

    testWidgets('isPrefilled is true only for the own exact alias', (
      tester,
    ) async {
      harness.fakeResolver
        ..registerCandidatesForText('VOLLMILCH', [
          const ProductCandidate(
            id: 'p-1',
            name: 'Vollmilch',
            source: CandidateSource.aliasExact,
          ),
        ])
        ..registerCandidatesForText('BANANEN', [
          const ProductCandidate(id: 'p-2', name: 'Bananen Bio'),
        ]);
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'prefill-receipt',
        storeName: 'REWE',
        items: [
          ReceiptLineItem(id: '1', rawName: 'VOLLMILCH', totalPrice: 1),
          ReceiptLineItem(id: '2', rawName: 'BANANEN', totalPrice: 1),
          ReceiptLineItem(id: '3', rawName: 'XYZ', totalPrice: 1),
        ],
      );

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/rewe.png'],
            );
          },
          child: const Text('Scan'),
        ),
      );
      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      final reviewed = await harness.openReview(tester);

      final flags = reviewed.items.map((i) => i.isPrefilled);
      expect(flags, [true, false, false]);
      expect(reviewed.items.first.status, ReceiptItemStatus.confirmed);
    });

    testWidgets('a line without candidates stays unmatched', (tester) async {
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'none-receipt',
        storeName: 'REWE',
        items: [ReceiptLineItem(id: '2', rawName: 'XYZ', totalPrice: 1)],
      );

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/rewe.png'],
            );
          },
          child: const Text('Scan'),
        ),
      );
      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      final reviewed = await harness.openReview(tester);

      expect(reviewed.items.single.status, ReceiptItemStatus.unmatched);
      expect(reviewed.items.single.suggestion, isNull);
    });

    testWidgets('keeps ignored non-food lines out of product resolution', (
      tester,
    ) async {
      harness.fakeResolver.registerCandidatesForText('TRAGETASCHE', [
        const ProductCandidate(id: 'p-bag', name: 'Tragetasche Bio'),
      ]);
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'bag-receipt',
        storeName: 'REWE',
        items: [
          ReceiptLineItem(
            id: '1',
            rawName: 'TRAGETASCHE',
            totalPrice: 0.30,
            status: ReceiptItemStatus.ignored,
          ),
        ],
      );

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/rewe.png'],
            );
          },
          child: const Text('Scan'),
        ),
      );

      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      await harness.openReview(tester);

      expect(find.text('Beleg prüfen'), findsOneWidget);
      expect(find.text('TRAGETASCHE'), findsOneWidget);
      expect(find.text('Tragetasche Bio'), findsNothing);
    });

    testWidgets('handles resolver failure gracefully', (tester) async {
      harness.fakeResolver.shouldFail = true;
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'fail-receipt',
        storeName: 'EDEKA',
        items: [ReceiptLineItem(id: '1', rawName: 'BUTTER', totalPrice: 2.29)],
      );

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/edeka.png'],
            );
          },
          child: const Text('Scan'),
        ),
      );

      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      await harness.openReview(tester);

      expect(find.text('Beleg prüfen'), findsOneWidget);
      expect(find.text('BUTTER'), findsOneWidget);
    });

    testWidgets('resolver failure marks every open line as unavailable', (
      tester,
    ) async {
      harness.fakeResolver.shouldFail = true;
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'fail-all-receipt',
        storeName: 'EDEKA',
        items: [
          ReceiptLineItem(id: '1', rawName: 'BUTTER', totalPrice: 2.29),
          ReceiptLineItem(id: '2', rawName: 'MILCH', totalPrice: 1.19),
        ],
      );

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/edeka.png'],
            );
          },
          child: const Text('Scan'),
        ),
      );

      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();
      await harness.openReview(tester);

      expect(
        find.byKey(const Key('receipt_suggestions_unavailable_1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('receipt_suggestions_unavailable_2')),
        findsOneWidget,
      );
    });
  });
}
