import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';

import '../../../helpers/fake_item_icon_requests.dart';
import 'app_root_harness.dart';
import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

// Source: G20, G21 and G22 in lib/core/widgets/CRITERIA.md (#967, changed
// 2026-12-28). Every test starts the REAL app root `YAMT` (lib/app.dart):
// the root closes the gate before anything loads and opens it only once the
// choice of the signed-in account is read as on. The choice of an account is
// a fake of the repository seam `ItemIconRequestsRepository`
// (`itemIconRequestsRepositoryProvider`); the controller, the gate and the
// features are real. The Vorrat items come from the real repositories on the
// fake Firestore.

/// The choices of the accounts, by uid. An account that is not signed in (or
/// not yet known) reads nothing.
class _Choices {
  final _byUid = <String, FakeItemIconRequests>{};

  FakeItemIconRequests of(String uid) =>
      _byUid.putIfAbsent(uid, FakeItemIconRequests.new);

  Override get override =>
      itemIconRequestsRepositoryProvider.overrideWith((ref) {
        final uid = ref.watch(authStateChangesProvider).value?.uid;
        return uid == null ? FakeItemIconRequests() : of(uid);
      });
}

Future<void> _waitFor(WidgetTester tester, bool Function() done) async {
  await pumpUntil(tester, done, limit: const Duration(seconds: 6));
  await settle(tester);
}

void _expectNoMessage() {
  expect(find.byType(SnackBar), findsNothing);
  expect(find.byType(MaterialBanner), findsNothing);
  expect(find.byType(AlertDialog), findsNothing);
}

void main() {
  group('G22: no name goes out until the app knows my choice', () {
    testWidgets('G22: my choice is on and is read after a while; '
        '"Hafermilch" waits, then goes out once', (tester) async {
      final server = FakeItemIconServer(answers: {'Hafermilch': 'milch'});
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      await startAppRoot(tester, world, extra: [choices.override]);

      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty, reason: 'not read yet: nothing');
      _expectNoMessage();
      expect(find.byType(CircularProgressIndicator), findsNothing);

      choices.of('user-1').emit(true);
      await _waitFor(tester, () => server.askedNames.isNotEmpty);
      await pumpForAsking(tester);

      expect(server.askedNames, ['Hafermilch']);
      _expectNoMessage();
      await drain(tester);
    });

    testWidgets('G22: the item shows its letter while the choice is not '
        'known (the app does not wait for it)', (tester) async {
      final server = FakeItemIconServer(answers: {'Hafermilch': 'milch'});
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      await startAppRoot(tester, world, extra: [choices.override]);
      await pumpForAsking(tester);

      expect(find.text('Hafermilch'), findsWidgets);
      expect(letterIn(find.byType(Scaffold).first, 'H'), findsWidgets);
      await drain(tester);
    });

    testWidgets('G22: my choice is off and is read after a while: none, '
        'before or after', (tester) async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      await startAppRoot(tester, world, extra: [choices.override]);
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);

      choices.of('user-1').emit(false);
      await settle(tester);
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
      _expectNoMessage();
      await drain(tester);
    });

    testWidgets('G22: this phone read "on" before: the choice is there at '
        'once, the name goes out', (tester) async {
      final server = FakeItemIconServer(answers: {'Hafermilch': 'milch'});
      final choices = _Choices();
      choices.of('user-1').emit(true);
      final world = await IconWorld.open(tester, server: server);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      await startAppRoot(tester, world, extra: [choices.override]);

      await _waitFor(tester, () => server.askedNames.isNotEmpty);

      expect(server.askedNames, ['Hafermilch']);
      await drain(tester);
    });

    testWidgets('G22: my choice cannot be read: none, no message', (
      tester,
    ) async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      await startAppRoot(tester, world, extra: [choices.override]);

      choices.of('user-1').fail();
      await settle(tester);
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
      _expectNoMessage();
      await drain(tester);
    });

    testWidgets('G22: unreadable in one start, read as on in the next: the '
        'open names are asked then', (tester) async {
      final server = FakeItemIconServer(answers: {'Hafermilch': 'milch'});
      final failing = _Choices();
      final world = await IconWorld.open(tester, server: server);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      await startAppRoot(tester, world, extra: [failing.override]);
      failing.of('user-1').fail();
      await settle(tester);
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);

      // The next start.
      await tester.pumpWidget(const SizedBox.shrink());
      final next = _Choices();
      next.of('user-1').emit(true);
      await startAppRoot(tester, world, extra: [next.override]);
      await _waitFor(tester, () => server.askedNames.isNotEmpty);

      expect(server.askedNames, ['Hafermilch']);
      await drain(tester);
    });

    testWidgets("G22: account A is on; B signs in and B's choice is still "
        "being read: a new name is not sent until B's choice reads on", (
      tester,
    ) async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(true);
      final phone = await startAppRoot(
        tester,
        world,
        extra: [choices.override],
      );
      await pumpForAsking(tester);

      // A signs out and B signs in; B's choice is not read yet.
      await phone.signInAs(tester, 'user-2');
      await phone.addVorrat(tester, [vorratItem('Hafermilch')]);
      await settle(tester);
      await pumpForAsking(tester);
      expect(
        server.askedNames,
        isEmpty,
        reason: 'the "on" of the account before does not count for B',
      );

      choices.of('user-2').emit(true);
      await _waitFor(tester, () => server.askedNames.isNotEmpty);
      await pumpForAsking(tester);

      expect(server.askedNames, ['Hafermilch']);
      await drain(tester);
    });

    testWidgets("G22: A is off, signs out; B never set the switch: B's names "
        'go out once B\'s choice is read; A\'s "off" does not count for B', (
      tester,
    ) async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(false);
      final phone = await startAppRoot(
        tester,
        world,
        extra: [choices.override],
      );
      await pumpForAsking(tester);

      await phone.signInAs(tester, null);
      await phone.signInAs(tester, 'user-2');
      await phone.addVorrat(tester, [vorratItem('Hafermilch')]);
      await settle(tester);
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty, reason: 'B is not read yet');

      choices.of('user-2').emit(true);
      await _waitFor(tester, () => server.askedNames.isNotEmpty);

      expect(server.askedNames, ['Hafermilch']);
      await drain(tester);
    });

    testWidgets('G22: B is on; I sign in after B and my choice is off: none '
        'for me, B\'s "on" does not count', (tester) async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-2').emit(true);
      final phone = await startAppRoot(
        tester,
        world,
        uid: 'user-2',
        extra: [choices.override],
      );
      await pumpForAsking(tester);

      await phone.signInAs(tester, 'user-1');
      await phone.addVorrat(tester, [vorratItem('Hafermilch')]);
      await settle(tester);
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty, reason: 'while my choice is read');

      choices.of('user-1').emit(false);
      await settle(tester);
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty, reason: 'my "off" counts');
      await drain(tester);
    });
  });

  group('G20: turning the switch off counts at once', () {
    testWidgets('G20: names are collected and waiting; I turn the switch '
        'off: none of them goes out', (tester) async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(true);
      final phone = await startAppRoot(
        tester,
        world,
        extra: [choices.override],
      );
      await pumpForAsking(tester);
      final icons = phone.container.read(itemIconsProvider.notifier)
        ..holdAsking('test-hold');
      await phone.addVorrat(tester, [
        vorratItem('Hafermilch'),
        vorratItem('Halloumi'),
      ]);
      await settle(tester);
      expect(server.askedNames, isEmpty, reason: 'they wait for the hold');

      choices.of('user-1').emit(false);
      await settle(tester);
      icons.releaseAsking('test-hold');
      await settle(tester);
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
      await drain(tester);
    });

    testWidgets('G20: on, then off, then a new name: "Brot" is not asked', (
      tester,
    ) async {
      final server = FakeItemIconServer(answers: {'Hafermilch': 'milch'});
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(true);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      final phone = await startAppRoot(
        tester,
        world,
        extra: [choices.override],
      );
      await _waitFor(tester, () => server.askedNames.isNotEmpty);
      expect(server.askedNames, ['Hafermilch']);

      choices.of('user-1').emit(false);
      await settle(tester);
      await phone.addVorrat(tester, [vorratItem('Brot')]);
      await settle(tester);
      await pumpForAsking(tester);

      expect(server.askedNames, ['Hafermilch'], reason: '"Brot" stays home');
      await drain(tester);
    });
  });

  group('G21: turning the switch on asks the open names without a restart', () {
    testWidgets('G21: "Hafermilch" and "Halloumi" are asked once, '
        '"Pandanblatt" (nothing fits, generation 1) is not; the icons '
        'replace the letters without a tap and without a message', (
      tester,
    ) async {
      final server = FakeItemIconServer(
        answers: {'Hafermilch': 'milch', 'Halloumi': 'kaese'},
      );
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(false);
      await world.seed(
        tester,
        vorrat: [
          vorratItem('Hafermilch'),
          vorratItem('Halloumi'),
          withStoredIcon(vorratItem('Pandanblatt'), null),
        ],
      );
      await startAppRoot(tester, world, extra: [choices.override]);
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty, reason: 'off: nothing');

      choices.of('user-1').emit(true);
      await _waitFor(tester, () => server.askedNames.length >= 2);
      await pumpForAsking(tester);

      expect(server.askedNames.toSet(), {'Hafermilch', 'Halloumi'});
      expect(server.askedNames, hasLength(2), reason: 'each once');
      expect(iconOnScreen('milch'), findsWidgets);
      expect(iconOnScreen('kaese'), findsWidgets);
      _expectNoMessage();
      await drain(tester);
    });

    testWidgets('G21: 120 open names are asked in 3 requests: 50, 50 and 20', (
      tester,
    ) async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(false);
      await world.seed(
        tester,
        vorrat: [for (var i = 0; i < 120; i++) vorratItem('Artikel $i')],
      );
      await startAppRoot(tester, world, extra: [choices.override]);
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);

      choices.of('user-1').emit(true);
      await _waitFor(tester, () => server.askedNames.length >= 120);
      await pumpForAsking(tester);

      expect(server.askedBatches.map((batch) => batch.length), [50, 50, 20]);
      await drain(tester);
    });

    testWidgets('G21: the phone is offline: the letters stay, no message', (
      tester,
    ) async {
      final server = FakeItemIconServer()
        ..postFault = IconServerFault.unreachable;
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(false);
      await world.seed(tester, vorrat: [vorratItem('Hafermilch')]);
      await startAppRoot(tester, world, extra: [choices.override]);

      choices.of('user-1').emit(true);
      await _waitFor(tester, () => server.posts.isNotEmpty);
      await pumpForAsking(tester);

      expect(letterIn(find.byType(Scaffold).first, 'H'), findsWidgets);
      _expectNoMessage();
      await drain(tester);
    });

    testWidgets('G21: off, on, off, on: each open name is sent at most once '
        'while it waits for its answer', (tester) async {
      final server = FakeItemIconServer(answerForOthers: 'milch')..hold();
      final choices = _Choices();
      final world = await IconWorld.open(tester, server: server);
      choices.of('user-1').emit(false);
      await world.seed(
        tester,
        vorrat: [vorratItem('Hafermilch'), vorratItem('Halloumi')],
      );
      await startAppRoot(tester, world, extra: [choices.override]);
      await pumpForAsking(tester);

      for (final on in [true, false, true, false, true]) {
        choices.of('user-1').emit(on);
        await settle(tester);
      }
      await pumpForAsking(tester);
      server.release();
      await settle(tester);
      await pumpForAsking(tester);

      expect(server.askedNames.toSet(), {'Hafermilch', 'Halloumi'});
      expect(server.askedNames, hasLength(2), reason: 'each at most once');
      await drain(tester);
    });
  });
}
