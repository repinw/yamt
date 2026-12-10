import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';

void main() {
  const receipt = ScannedReceipt(id: 'r1', storeName: 'REWE');

  ProviderContainer makeContainer() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  ReceiptAnalysisState read(ProviderContainer c) =>
      c.read(receiptAnalysisControllerProvider);

  ReceiptAnalysisController notifier(ProviderContainer c) =>
      c.read(receiptAnalysisControllerProvider.notifier);

  test('starts with nothing running and nothing ended', () {
    final state = read(makeContainer());
    expect(state.running, isEmpty);
    expect(state.ended, isEmpty);
  });

  test('start marks the draft as running', () {
    final c = makeContainer();
    notifier(c)
      ..start('d1')
      ..start('d2');
    expect(read(c).running, {'d1', 'd2'});
    expect(read(c).ended, isEmpty);
  });

  test('end moves a running draft to ended and returns true', () {
    final c = makeContainer();
    final n = notifier(c)..start('d1');

    expect(n.end('d1', receipt), isTrue);

    expect(read(c).running, isEmpty);
    expect(read(c).ended, [(draftId: 'd1', receipt: receipt)]);
  });

  test('end with null records a failure', () {
    final c = makeContainer();
    final n = notifier(c)..start('d1');
    expect(n.end('d1', null), isTrue);
    expect(read(c).ended.single.receipt, isNull);
  });

  test('end returns false and changes nothing after forget', () {
    final c = makeContainer();
    final n = notifier(c)
      ..start('d1')
      ..forget('d1');

    expect(n.end('d1', receipt), isFalse);

    expect(read(c).running, isEmpty);
    expect(read(c).ended, isEmpty);
  });

  test('end returns false for a draft that never started', () {
    final c = makeContainer();
    expect(notifier(c).end('d9', receipt), isFalse);
    expect(read(c).ended, isEmpty);
  });

  test('ended keeps the order in which the analyses ended', () {
    final c = makeContainer();
    notifier(c)
      ..start('d1')
      ..start('d2')
      ..start('d3')
      ..end('d2', receipt)
      ..end('d3', null)
      ..end('d1', receipt);

    expect(read(c).ended.map((e) => e.draftId), ['d2', 'd3', 'd1']);
    expect(read(c).running, isEmpty);
  });

  test('start clears a pending end of the same draft', () {
    final c = makeContainer();
    notifier(c)
      ..start('d1')
      ..start('d2')
      ..end('d1', null)
      ..end('d2', receipt)
      ..start('d1');

    expect(read(c).running, {'d1'});
    expect(read(c).ended.map((e) => e.draftId), ['d2']);
  });

  test('forget removes the running state and the pending end', () {
    final c = makeContainer();
    notifier(c)
      ..start('d1')
      ..start('d2')
      ..end('d2', receipt)
      ..forget('d1')
      ..forget('d2');
    expect(read(c).running, isEmpty);
    expect(read(c).ended, isEmpty);
  });
}
