import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';

import '../../../helpers/fake_item_icon_server.dart';
import 'icon_storage_harness.dart';

// G16 in lib/core/widgets/CRITERIA.md (#967) for the Vorrat: the icons are
// stored in groups, and a change of the user never waits for them. The page
// runs over the real repository on a fake Firestore.

InventoryItem _food(int number) => food('f$number', 'Artikel $number');

void main() {
  testWidgets('G16: 60 items without a picture, two answers of the server: '
      'one write per answer, not one per item', (tester) async {
    final names = [for (var i = 1; i <= 60; i++) 'Artikel $i'];
    final server = FakeItemIconServer(answerForOthers: 'ei')..hold();
    final app = await pumpVorratOnFirestore(
      tester,
      server: server,
      items: [for (var i = 1; i <= 60; i++) _food(i)],
    );
    await pumpUntil(tester, () => server.askedNames.length >= 60);

    server.release();
    final stored = await realUntil(tester, () async {
      final items = await storedItems(tester, app);
      return items.where((item) => item.icon?.name == 'ei').length == 60;
    });

    expect(stored, isTrue, reason: 'all 60 icons are stored');
    expect(server.askedBatches.map((batch) => batch.length), [50, 10]);
    expect(server.askedNames.toSet(), names.toSet());
    expect(
      app.firestore.writeOps,
      inInclusiveRange(1, 2),
      reason: 'one write per answer of the server: ${app.firestore.writeSites}',
    );
  });

  testWidgets('G16: a save of the user while an icon write hangs is '
      'finished at once', (tester) async {
    final server = FakeItemIconServer(answers: {'Artikel 1': 'ei'})..hold();
    final app = await pumpVorratOnFirestore(
      tester,
      server: server,
      items: [_food(1), _food(2)],
    );
    final hang = Completer<void>();
    addTearDown(() {
      if (!hang.isCompleted) hang.complete();
    });
    app.firestore.hangNextWrite = hang;

    server.release();
    final started = await realUntil(
      tester,
      () async => app.firestore.writeOps > 0,
    );
    expect(started, isTrue, reason: 'the icon write has started');

    var saved = false;
    final controller = app.container.read(
      inventoryItemsControllerProvider.notifier,
    );
    unawaited(
      controller
          .updateItem(_food(2).copyWith(storeName: 'Lidl'))
          .then((_) => saved = true),
    );
    final done = await realUntil(tester, () async => saved);

    expect(done, isTrue, reason: 'the save does not wait for the icon write');
    final items = await storedItems(tester, app);
    expect(items.firstWhere((item) => item.id == 'f2').storeName, 'Lidl');
  });
}
