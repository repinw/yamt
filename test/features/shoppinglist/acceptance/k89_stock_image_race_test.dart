import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/hooked_fake_firestore.dart';
import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';
import 'shopping_icons_harness.dart' show expectNoMessage;
import 'tray_harness.dart';

// Source: K89 in lib/features/shoppinglist/CRITERIA.md ("a later or new image
// of the Vorrat item shows on the list too") and the rule that opening the
// list stores only the image of the entries of that Vorrat item, never the
// whole list from what this phone knew at its first snapshot.
//
// The page is opened with no image known; this phone's watch holds back every
// snapshot after the first (`_StaleWatchRepository`). Another phone changes
// the list. Then the images of the Vorrat items arrive (as they do when the
// Vorrat has loaded), and only then the held snapshots are let through.

const _old = 'https://example.com/old.png';
const _new = 'https://example.com/new.png';

class _MockUser extends Mock implements User {
  @override
  String get uid => 'user-1';
}

/// The repository of this phone, whose watch hands out its first snapshot at
/// once and holds every later one back until the test releases them: this
/// phone still knows the old state while another phone writes.
class _StaleWatchRepository extends ShoppingListRepository {
  new({required super.firestore, required super.householdCipher});

  final _release = Completer<void>();

  /// Lets the later snapshots through.
  void release() => _release.complete();

  @override
  Stream<List<ShoppingListItem>> watchAll() async* {
    var first = true;
    await for (final items in super.watchAll()) {
      if (!first) await _release.future;
      first = false;
      yield items;
    }
  }
}

/// Opens the page of this phone on [repository] over [firestore]; the page
/// gets the images of [images], and a new value reaches it as a new map of
/// the Vorrat does.
Future<void> _openPhone(
  WidgetTester tester,
  FakeFirebaseFirestore firestore,
  HouseholdCipher householdCipher,
  ShoppingListRepository repository,
  ValueNotifier<Map<String, String>> images,
) async {
  await tester.runAsync(
    () => firestore.doc('config/app_version').set({
      'min_version': '3.12.0',
      'latest_version': '3.12.0',
    }),
  );
  final container = ProviderContainer(
    overrides: [
      authStateChangesProvider.overrideWith(
        (ref) => Stream<User?>.value(_MockUser()),
      ),
      userProfileProvider.overrideWith(
        (ref) => Stream.value(
          const UserProfile(uid: 'user-1', householdId: 'household-1'),
        ),
      ),
      firebaseFirestoreProvider.overrideWithValue(firestore),
      householdCipherProvider.overrideWithValue(householdCipher),
      shoppingListRepositoryProvider.overrideWithValue(repository),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => acceptanceNow),
      appVersionProvider.overrideWith((ref) => Future.value('3.12.0')),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: ValueListenableBuilder<Map<String, String>>(
          valueListenable: images,
          builder: (context, stockImages, _) =>
              ShoppingListPage(stockImages: stockImages),
        ),
      ),
    ),
  );
  await settle(tester);
}

Future<void> _comeBackToTheApp(WidgetTester tester) async {
  tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
  await settle(tester);
  tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await settle(tester);
}

Map<String, dynamic> _entry(
  String name, {
  int quantity = 1,
  bool isDone = false,
  DateTime? doneAt,
}) => storedEntry(
  name,
  quantity: quantity,
  isDone: isDone,
  doneAt: doneAt,
  addedAt: past(1),
  stockItemId: 'v-${name.toLowerCase()}',
  imageUrl: _old,
);

Future<StoredHousehold> _household(WidgetTester tester) async {
  final household = (await tester.runAsync(StoredHousehold.open))!;
  await tester.runAsync(() async {
    for (final name in ['Milch', 'Brot', 'Eier']) {
      await household.putEntry(_entry(name));
    }
  });
  return household;
}

/// Opens this phone on the old state, lets [otherPhone] change the list, then
/// gives this phone the new images of all three Vorrat items and lets the
/// held snapshots through. Returns what is stored then, by name.
Future<Map<String, ShoppingListItem>> _race(
  WidgetTester tester,
  StoredHousehold household,
  Future<void> Function() otherPhone,
) async {
  final images = ValueNotifier<Map<String, String>>(const {});
  addTearDown(images.dispose);
  final phone = _StaleWatchRepository(
    firestore: household.firestore,
    householdCipher: household.householdCipher,
  );
  await _openPhone(
    tester,
    household.firestore,
    household.householdCipher,
    phone,
    images,
  );
  expect(homeNames(tester), hasLength(3), reason: 'the old state shows');

  await tester.runAsync(otherPhone);
  images.value = {
    for (final name in ['milch', 'brot', 'eier']) 'v-$name': _new,
  };
  await settle(tester);
  await settle(tester);
  phone.release();
  await settle(tester);
  await _comeBackToTheApp(tester);

  final stored = (await tester.runAsync(household.repository.readAll))!;
  return {for (final item in stored) item.name: item};
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K89: another phone sets "Milch" to 3, ticks "Eier", deletes '
      '"Brot" and adds "Salz" while this phone knows the old state: the new '
      'image is stored, nothing of the other phone is lost', (tester) async {
    final household = await _household(tester);

    final byName = await _race(tester, household, () async {
      await household.putEntry(_entry('Milch', quantity: 3));
      await household.putEntry(_entry('Eier', isDone: true, doneAt: past(30)));
      await household.entries.reference.doc('Brot').delete();
      await household.putEntry(storedEntry('Salz', addedAt: past(40)));
    });

    expect(byName.keys.toSet(), {'Milch', 'Eier', 'Salz'}, reason: 'no Brot');
    expect(byName['Milch']!.quantity, 3, reason: 'the quantity of the other');
    expect(byName['Milch']!.stock!.imageUrl, _new, reason: 'the new image');
    expect(byName['Eier']!.isDone, isTrue, reason: 'Eier stays ticked');
    expect(byName['Eier']!.stock!.imageUrl, _new);
    expect(homeNames(tester), contains('Salz'));
    expect(homeNames(tester), isNot(contains('Brot')));
    expect(imageIn(homeTile('Milch'), _new), findsWidgets);
    expect(trayNames(tester), contains('Eier'));
  });

  testWidgets('K89: another phone deletes "Milch" itself: it stays gone, '
      'though its Vorrat item got a new image', (tester) async {
    final household = await _household(tester);

    final byName = await _race(tester, household, () async {
      await household.entries.reference.doc('Milch').delete();
    });

    expect(byName.keys.toSet(), {'Brot', 'Eier'}, reason: 'no Milch');
    expect(byName['Brot']!.stock!.imageUrl, _new);
    expect(homeNames(tester), isNot(contains('Milch')));
  });

  testWidgets('K89: another member removes "Milch" through the app, with a '
      'save of the whole list that still knows the old image: it stays '
      'gone', (tester) async {
    final household = await _household(tester);

    final byName = await _race(tester, household, () async {
      final theirs = household.repository;
      final list = await theirs.readAll();
      await theirs.saveAll([
        for (final item in list)
          if (item.name != 'Milch') item,
      ]);
    });

    expect(byName.keys.toSet(), {'Brot', 'Eier'}, reason: 'no Milch');
    expect(byName['Eier']!.stock!.imageUrl, _new);
    expect(homeNames(tester), isNot(contains('Milch')));
  });

  testWidgets('K89: no connection when I open the list: nothing is stored, '
      'no message shows; the next opening with a connection stores the new '
      'picture', (tester) async {
    final firestore = HookedFakeFirestore();
    final key = await tester.runAsync(PayloadCipher.newDataKey);
    final cipher = (
      householdId: 'household-1',
      key: key!,
      cipher: PayloadCipher(key),
    );
    final repository = ShoppingListRepository(
      firestore: firestore,
      householdCipher: cipher,
    );
    await tester.runAsync(
      () => repository.saveAll([
        ShoppingListItem.fromJson(_entry('Milch')),
        ShoppingListItem.fromJson(_entry('Brot')),
      ]),
    );
    final images = ValueNotifier<Map<String, String>>(const {});
    addTearDown(images.dispose);
    await _openPhone(tester, firestore, cipher, repository, images);

    firestore.offline = true;
    images.value = {'v-milch': _new, 'v-brot': _new};
    await settle(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await settle(tester);

    expectNoMessage();
    expect(find.byType(ShoppingListPage), findsOneWidget);
    expect(homeNames(tester), containsAll(['Milch', 'Brot']));
    expect(firestore.queuedWrites, 0, reason: 'nothing waits to be written');
    var stored = (await tester.runAsync(repository.readAll))!;
    expect(
      stored.map((item) => item.stock!.imageUrl),
      everyElement(_old),
      reason: 'nothing is stored',
    );

    // The next opening, with a connection.
    firestore.offline = false;
    await tester.pumpWidget(const SizedBox.shrink());
    final reopened = ValueNotifier<Map<String, String>>(images.value);
    addTearDown(reopened.dispose);
    await _openPhone(tester, firestore, cipher, repository, reopened);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await settle(tester);

    stored = (await tester.runAsync(repository.readAll))!;
    expect(stored.map((item) => item.stock!.imageUrl), everyElement(_new));
    expectNoMessage();
  });
}
