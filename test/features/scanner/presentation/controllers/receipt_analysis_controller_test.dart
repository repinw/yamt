import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';

import '../../fakes/fake_user_changes_auth.dart';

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
    final n = notifier(c);
    final run = n.start('d1');

    expect(n.end('d1', run, receipt), isTrue);

    expect(read(c).running, isEmpty);
    expect(read(c).ended, [(draftId: 'd1', receipt: receipt)]);
  });

  test('end with null records a failure', () {
    final c = makeContainer();
    final n = notifier(c);
    final run = n.start('d1');
    expect(n.end('d1', run, null), isTrue);
    expect(read(c).ended.single.receipt, isNull);
  });

  test('end returns false and changes nothing after forget', () {
    final c = makeContainer();
    final n = notifier(c);
    final run = n.start('d1');
    n.forget('d1');

    expect(n.end('d1', run, receipt), isFalse);

    expect(read(c).running, isEmpty);
    expect(read(c).ended, isEmpty);
  });

  test('end returns false for a draft that never started', () {
    final c = makeContainer();
    expect(notifier(c).end('d9', 1, receipt), isFalse);
    expect(read(c).ended, isEmpty);
  });

  test('ended keeps the order in which the analyses ended', () {
    final c = makeContainer();
    final n = notifier(c);
    final r1 = n.start('d1');
    final r2 = n.start('d2');
    final r3 = n.start('d3');
    n
      ..end('d2', r2, receipt)
      ..end('d3', r3, null)
      ..end('d1', r1, receipt);

    expect(read(c).ended.map((e) => e.draftId), ['d2', 'd3', 'd1']);
    expect(read(c).running, isEmpty);
  });

  test('start clears a pending end of the same draft', () {
    final c = makeContainer();
    final n = notifier(c);
    final r1 = n.start('d1');
    final r2 = n.start('d2');
    n
      ..end('d1', r1, null)
      ..end('d2', r2, receipt)
      ..start('d1');

    expect(read(c).running, {'d1'});
    expect(read(c).ended.map((e) => e.draftId), ['d2']);
  });

  test('forget removes the running state and the pending end', () {
    final c = makeContainer();
    final n = notifier(c)..start('d1');
    final r2 = n.start('d2');
    n
      ..end('d2', r2, receipt)
      ..forget('d1')
      ..forget('d2');
    expect(read(c).running, isEmpty);
    expect(read(c).ended, isEmpty);
  });

  test('start returns a new run token every time', () {
    final n = notifier(makeContainer());
    final first = n.start('d1');
    final second = n.start('d1');
    expect(second, isNot(first));
  });

  test('the end of a stale run returns false and changes nothing', () {
    final c = makeContainer();
    final n = notifier(c);
    final older = n.start('d1');
    final newer = n.start('d1');

    expect(n.end('d1', older, receipt), isFalse);

    expect(read(c).running, {'d1'});
    expect(read(c).ended, isEmpty);
    expect(n.end('d1', newer, null), isTrue);
  });

  test('the end of a stale failed run does not hide the newer run', () {
    final c = makeContainer();
    final n = notifier(c);
    final older = n.start('d1');
    final newer = n.start('d1');

    expect(n.end('d1', newer, receipt), isTrue);
    expect(n.end('d1', older, null), isFalse);

    expect(read(c).ended, [(draftId: 'd1', receipt: receipt)]);
    expect(read(c).running, isEmpty);
  });

  test('the newer run ends after the older one was refused', () {
    final c = makeContainer();
    final n = notifier(c);
    final older = n.start('d1');
    final newer = n.start('d1');

    n.end('d1', older, null);
    expect(n.end('d1', newer, receipt), isTrue);

    expect(read(c).ended, [(draftId: 'd1', receipt: receipt)]);
    expect(read(c).running, isEmpty);
  });

  test(
    'the end after an account change returns false and changes nothing',
    () async {
      final auth = FakeUserChangesAuth('u1');
      final c = ProviderContainer(
        overrides: [firebaseAuthProvider.overrideWithValue(auth)],
      );
      addTearDown(c.dispose);
      c.listen(authStateChangesProvider, (_, _) {}, fireImmediately: true);
      await Future<void>.delayed(Duration.zero);
      final n = notifier(c);
      final run = n.start('d1');
      expect(read(c).running, {'d1'});

      auth.signIn('u2');
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(read(c).running, isEmpty);
      expect(notifier(c).end('d1', run, receipt), isFalse);
      expect(read(c).ended, isEmpty);
      expect(read(c).running, isEmpty);
    },
  );
}
