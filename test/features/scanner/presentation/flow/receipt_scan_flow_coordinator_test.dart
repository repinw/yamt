import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';

import '../../fakes/receipt_scan_flow_test_harness.dart';

void main() {
  late ReceiptScanFlowTestHarness harness;

  setUp(() {
    harness = ReceiptScanFlowTestHarness();
  });

  group('ReceiptScanFlowCoordinator inputs & errors', () {
    testWidgets('startCameraFlow returns false when picker returns null', (
      tester,
    ) async {
      bool? flowResult;
      harness.cameraPicker = () async => null;
      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            final coordinator = ref.read(receiptScanFlowCoordinatorProvider);
            flowResult = await coordinator.startCameraFlow(context);
          },
          child: const Text('Camera'),
        ),
      );

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(flowResult, isFalse);
      expect(harness.fakeReceiptAi.parsedPathsHistory, isEmpty);
    });

    testWidgets('startCameraFlow shows a snackbar when the camera fails', (
      tester,
    ) async {
      bool? flowResult;
      harness.cameraPicker = () async => throw StateError('camera denied');
      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            final coordinator = ref.read(receiptScanFlowCoordinatorProvider);
            flowResult = await coordinator.startCameraFlow(context);
          },
          child: const Text('Camera'),
        ),
      );

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(flowResult, isFalse);
      expect(harness.fakeReceiptAi.parsedPathsHistory, isEmpty);
      expect(
        find.text('Kamera für den Beleg konnte nicht geöffnet werden.'),
        findsOneWidget,
      );
    });

    testWidgets('startCameraFlow analyses; the bar opens the review', (
      tester,
    ) async {
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'img-receipt',
        storeName: 'ALDI',
        items: [ReceiptLineItem(id: '1', rawName: 'MILCH', totalPrice: 1.19)],
      );

      harness.cameraPicker = () async => ['/tmp/photo.jpg'];
      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref
                .read(receiptScanFlowCoordinatorProvider)
                .startCameraFlow(context);
          },
          child: const Text('Camera'),
        ),
      );

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(harness.fakeReceiptAi.parsedPathsHistory, [
        ['/tmp/photo.jpg'],
      ]);
      // The review step does not open by itself; the bar offers it.
      expect(find.text('Beleg prüfen'), findsNothing);
      expect(find.text('Analyse ist fertig'), findsOneWidget);

      final opened = await harness.openReview(tester);
      expect(opened.storeName, 'ALDI');
      expect(find.text('Beleg prüfen'), findsOneWidget);
      expect(find.text('ALDI'), findsOneWidget);
    });

    testWidgets('startFilePickerFlow returns false when picker returns empty', (
      tester,
    ) async {
      bool? flowResult;
      harness.filesPicker = () async => <String>[];
      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            final coordinator = ref.read(receiptScanFlowCoordinatorProvider);
            flowResult = await coordinator.startFilePickerFlow(context);
          },
          child: const Text('Pick'),
        ),
      );

      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();
      expect(flowResult, isFalse);
      expect(harness.fakeReceiptAi.parsedPathsHistory, isEmpty);
    });

    testWidgets('startFilePickerFlow sends the picked PDF to the AI', (
      tester,
    ) async {
      harness.fakeReceiptAi.nextReceipt = const ScannedReceipt(
        id: 'pdf-receipt',
        storeName: 'LIDL',
        items: [ReceiptLineItem(id: '1', rawName: 'SAFT', totalPrice: 1.49)],
      );

      harness.filesPicker = () async => ['/documents/lidl.pdf'];
      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref
                .read(receiptScanFlowCoordinatorProvider)
                .startFilePickerFlow(context);
          },
          child: const Text('Pick PDF'),
        ),
      );

      await tester.tap(find.text('Pick PDF'));
      await tester.pumpAndSettle();
      expect(harness.fakeReceiptAi.parsedPathsHistory, [
        ['/documents/lidl.pdf'],
      ]);
      expect(find.text('Beleg prüfen'), findsNothing);
      await harness.openReview(tester);
      expect(find.text('Beleg prüfen'), findsOneWidget);
    });

    testWidgets('a failed analysis shows the failed bar, no snackbar', (
      tester,
    ) async {
      harness.fakeReceiptAi.shouldFail = true;

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/broken.png'],
            );
          },
          child: const Text('Broken'),
        ),
      );

      await tester.tap(find.text('Broken'));
      await tester.pumpAndSettle();
      expect(find.text('Beleg prüfen'), findsNothing);
      expect(find.text('Analyse fehlgeschlagen'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(ReceiptAnalysisBar.primaryActionKey),
          matching: find.text('Erneut analysieren'),
        ),
        findsOneWidget,
      );
      expect(find.byType(AppSnackBarView), findsNothing);
      expect(find.text('Beleg konnte nicht verarbeitet werden.'), findsNothing);
      expect(find.textContaining('Parsing failed'), findsNothing);
    });

    testWidgets('the analysis shows no dialog while it runs', (tester) async {
      final gate = Completer<void>();
      harness.fakeReceiptAi.gate = gate.future;

      await harness.pump(
        tester,
        builder: (context, ref) => ElevatedButton(
          onPressed: () async {
            await ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
              context,
              ['/tmp/receipt.jpg'],
            );
          },
          child: const Text('Scan'),
        ),
      );

      await tester.tap(find.text('Scan'));
      await tester.pump();
      await tester.pump();

      expect(harness.fakeReceiptAi.parsedPathsHistory, hasLength(1));
      expect(find.byType(Dialog), findsNothing);
      expect(
        find.byKey(const Key('receipt_analysis_cancel_button')),
        findsNothing,
      );
      expect(find.text('Beleg wird analysiert…'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Beleg prüfen'), findsNothing);
      expect(find.text('Analyse ist fertig'), findsOneWidget);
    });
  });
}
