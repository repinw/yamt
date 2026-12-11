import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/household/application/household_access_lost_notice.dart';

import '../../../helpers/fake_signed_in_user.dart';

void main() {
  late ProviderContainer container;
  late HouseholdAccessLostNotice notice;
  late StreamController<User?> auth;

  setUp(() {
    auth = StreamController<User?>.broadcast();
    addTearDown(auth.close);
    container = ProviderContainer(
      overrides: [authStateChangesProvider.overrideWith((ref) => auth.stream)],
    );
    addTearDown(container.dispose);
    container.listen(householdAccessLostNoticeProvider, (_, _) {});
    notice = container.read(householdAccessLostNoticeProvider.notifier);
  });

  bool raised() => container.read(householdAccessLostNoticeProvider).raised;

  String? leaving() =>
      container.read(householdAccessLostNoticeProvider).leavingHouseholdId;

  test('it starts without a notice', () {
    expect(raised(), isFalse);
  });

  test('raiseUnlessLeft raises the notice', () {
    notice.raiseUnlessLeft('shared');

    expect(raised(), isTrue);
  });

  test('the leaving household raises no notice and the marker is used '
      'up', () {
    notice
      ..markLeaving('shared')
      ..raiseUnlessLeft('shared');

    expect(raised(), isFalse);
    expect(leaving(), isNull);

    notice.raiseUnlessLeft('shared');

    expect(raised(), isTrue);
  });

  test('the marker of another household does not suppress the notice', () {
    notice
      ..markLeaving('other')
      ..raiseUnlessLeft('shared');

    expect(raised(), isTrue);
    expect(leaving(), 'other');
  });

  test('acknowledge resets the notice', () {
    notice
      ..raiseUnlessLeft('shared')
      ..acknowledge();

    expect(raised(), isFalse);
  });

  group('a new account starts over', () {
    Future<void> signIn(User? user) async {
      auth.add(user);
      await pumpEventQueue();
    }

    test('a uid change from A to B drops the notice and the marker', () async {
      await signIn(FakeSignedInUser('a'));
      notice
        ..markLeaving('other')
        ..raiseUnlessLeft('shared');
      expect(raised(), isTrue);

      await signIn(FakeSignedInUser('b'));

      expect(raised(), isFalse);
      expect(leaving(), isNull);
    });

    test(
      'a sign-out from A to nobody drops the notice and the marker',
      () async {
        await signIn(FakeSignedInUser('a'));
        notice
          ..markLeaving('other')
          ..raiseUnlessLeft('shared');
        expect(raised(), isTrue);

        await signIn(null);

        expect(raised(), isFalse);
        expect(leaving(), isNull);
      },
    );

    test('the same account again keeps the notice', () async {
      await signIn(FakeSignedInUser('a'));
      notice.raiseUnlessLeft('shared');

      await signIn(FakeSignedInUser('a'));

      expect(raised(), isTrue);
    });
  });
}
