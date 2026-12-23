import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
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
import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';
import 'tray_harness.dart';

// Source: K131 in lib/features/shoppinglist/CRITERIA.md (proposal 2026-12-22,
// K101, K115 applied to stored data). The stored entries are written the way
// the app before the update stored them: no `added_at`, no `done_at`, no
// `recipes`. They are read through the real repository on
// `fake_cloud_firestore`, then the page shows what the repository gave.

Map<String, dynamic> _old(
  String name, {
  bool isDone = false,
  bool isFavorite = false,
  bool isArchived = false,
  int quantity = 1,
  String? note,
  int repeatEveryDays = 0,
  DateTime? nextDueDate,
}) => storedEntry(
  name,
  isDone: isDone,
  isFavorite: isFavorite,
  isArchived: isArchived,
  quantity: quantity,
  note: note,
  repeatEveryDays: repeatEveryDays,
  nextDueDate: nextDueDate,
);

/// Writes [docs] as stored by the old app, reads them through the real
/// repository and opens the page on what it read.
Future<ShoppingAcceptance> _openOldList(
  WidgetTester tester,
  List<Map<String, dynamic>> docs, {
  DateTime? now,
}) async {
  final items = (await tester.runAsync(() async {
    final household = await StoredHousehold.open();
    for (final doc in docs) {
      await household.putEntry(doc);
    }
    return await household.repository.readAll();
  }))!;
  expect(
    {for (final item in items) item.name},
    {for (final doc in docs) doc['name']! as String},
    reason: 'the repository reads every document of the old app',
  );
  return await pumpListPage(
    tester,
    stored: [for (final item in items) item.toJson()],
    now: now,
  );
}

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

/// Opens the page of this phone on the real repository over [household].
/// The test completes [version] when the update status arrives; with
/// [stale] the watch of this phone holds back every snapshot after the first.
Future<ShoppingListRepository> _openPhone(
  WidgetTester tester,
  StoredHousehold household, {
  required Completer<String> version,
  bool stale = false,
}) async {
  await tester.runAsync(
    () => household.firestore.doc('config/app_version').set({
      'min_version': '3.12.0',
      'latest_version': '3.12.0',
    }),
  );
  final repository = stale
      ? _StaleWatchRepository(
          firestore: household.firestore,
          householdCipher: household.householdCipher,
        )
      : ShoppingListRepository(
          firestore: household.firestore,
          householdCipher: household.householdCipher,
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
      firebaseFirestoreProvider.overrideWithValue(household.firestore),
      householdCipherProvider.overrideWithValue(household.householdCipher),
      shoppingListRepositoryProvider.overrideWithValue(repository),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => acceptanceNow),
      appVersionProvider.overrideWith((ref) => version.future),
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
        home: const ShoppingListPage(),
      ),
    ),
  );
  await settle(tester);
  return repository;
}

/// The stored documents of the household list, as they lie in the database.
Future<Map<String, String>> _documents(
  WidgetTester tester,
  StoredHousehold household,
) async => (await tester.runAsync(() async {
  final snapshot = await household.entries.reference.get();
  return {for (final doc in snapshot.docs) doc.id: '${doc.data()}'};
}))!;

Future<StoredHousehold> _oldHousehold(
  WidgetTester tester,
  List<Map<String, dynamic>> docs,
) async {
  final household = (await tester.runAsync(StoredHousehold.open))!;
  await tester.runAsync(() async {
    for (final doc in docs) {
      await household.putEntry(doc);
    }
  });
  return household;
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

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K131: open entries without a time stand by name A to Z, before '
      'what is added later', (tester) async {
    await _openOldList(tester, [_old('Milch'), _old('Eier')]);

    expect(titleCount(tester), '2 offen');
    expect(homeNames(tester), ['Eier', 'Milch']);

    await addInTray(tester, 'Käse');

    expect(homeNames(tester), ['Eier', 'Milch', 'Käse']);
  });

  testWidgets('K131: "Brot" ticked in the cart stands under "Zuletzt '
      'verwendet", with amount and note kept', (tester) async {
    final app = await _openOldList(tester, [
      _old('Brot', isDone: true, quantity: 3, note: '500 g'),
      _old('Milch'),
    ]);

    expect(homeNames(tester), ['Milch'], reason: 'Brot is not on the list');
    expect(keyed('shopping_list_tray_tiles'), findsOneWidget);
    expect(trayNames(tester), ['Brot']);
    final stored = await app.storedNamed('Brot');
    expect(stored!.quantity, 3);
    expect(stored.note, '500 g');
  });

  testWidgets('K131: ticked "Zucker" and "Butter": "Butter" first, after what '
      'is ticked since the update', (tester) async {
    await _openOldList(tester, [
      _old('Zucker', isDone: true),
      _old('Butter', isDone: true),
      _old('Milch'),
    ]);
    expect(trayNames(tester), ['Butter', 'Zucker']);

    await showShop(tester);
    await tickOff(tester, 'Milch');
    await showHome(tester);

    expect(trayNames(tester), ['Milch', 'Butter', 'Zucker']);
  });

  testWidgets('K131: "Zucker" ticked before the update, "Apfel" ticked after '
      'it: "Apfel" first, then "Zucker"', (tester) async {
    await _openOldList(tester, [
      _old('Zucker', isDone: true),
      storedTicked('Apfel', at: past(10)),
      _old('Milch'),
    ]);

    expect(trayNames(tester), ['Apfel', 'Zucker']);
  });

  testWidgets('K131: a favorite taken off the list by the old finish page '
      'stands under "Favoriten", without a check', (tester) async {
    await _openOldList(tester, [
      _old('Eiweißbrot', isFavorite: true, isArchived: true),
      _old('Milch'),
    ]);

    await pickTrayWord(tester, TrayWord.favorites);

    expect(trayNames(tester), ['Eiweißbrot']);
    expect(keyed('shopping_list_tray_check_Eiweißbrot'), findsNothing);
    expect(homeNames(tester), ['Milch']);
  });

  testWidgets('K131: a standing order taken off by the old finish page is in '
      'no word of the tray, and comes back as the newest when due', (
    tester,
  ) async {
    final due = acceptanceNow.add(const Duration(days: 1));
    final docs = [
      _old('Butter', isArchived: true, repeatEveryDays: 7, nextDueDate: due),
      _old('Milch'),
    ];
    final app = await _openOldList(tester, docs);

    expect(homeNames(tester), ['Milch']);
    for (final word in TrayWord.values) {
      await pickTrayWord(tester, word);
      expect(
        trayNames(tester),
        isNot(contains('Butter')),
        reason: 'Butter is not in the tray under ${word.name}',
      );
    }
    expect(keyed('shopping_list_tray'), findsOneWidget);

    // Two days later it is due.
    app.clock.advance(const Duration(days: 2));
    await app.leaveAndReopen(tester);

    expect(homeNames(tester), ['Milch', 'Butter']);
  });

  testWidgets('K131: opening the list for the first time writes no document '
      'of the list', (tester) async {
    final household = await _oldHousehold(tester, [
      _old('Milch'),
      _old('Brot', isDone: true),
      _old('Eiweißbrot', isFavorite: true, isArchived: true),
    ]);
    final before = await _documents(tester, household);

    await _openPhone(
      tester,
      household,
      version: Completer<String>()..complete('3.12.0'),
    );
    await settle(tester);
    await _comeBackToTheApp(tester);

    expect(homeNames(tester), ['Milch']);
    expect(await _documents(tester, household), before);
  });

  testWidgets('K131: another phone ticks "Milch", deletes "Brot" and adds '
      '"Salz" while this phone still knows the old state: nothing of it is '
      'lost', (tester) async {
    final household = await _oldHousehold(tester, [
      _old('Milch'),
      _old('Brot'),
      _old('Eier'),
    ]);
    final version = Completer<String>();
    final phone = await _openPhone(
      tester,
      household,
      version: version,
      stale: true,
    ) as _StaleWatchRepository;
    expect(homeNames(tester), ['Eier', 'Brot', 'Milch'].toList()..sort());

    // The other phone, after the first snapshot of this one.
    await tester.runAsync(() async {
      await household.putEntry(
        storedEntry('Milch', isDone: true, doneAt: past(30)),
      );
      await household.entries.reference.doc('Brot').delete();
      await household.putEntry(storedEntry('Salz', addedAt: past(40)));
    });
    // This phone learns its version: any rewrite of the old state would run
    // now, on what it knew at its first snapshot.
    version.complete('3.12.0');
    await settle(tester);
    await settle(tester);
    await _comeBackToTheApp(tester);
    phone.release();
    await settle(tester);
    await _comeBackToTheApp(tester);

    final stored = (await tester.runAsync(household.repository.readAll))!;
    final byName = {for (final item in stored) item.name: item};
    expect(byName.keys.toSet(), {
      'Milch',
      'Eier',
      'Salz',
    }, reason: 'Brot is gone');
    expect(byName['Milch']!.isDone, isTrue, reason: 'Milch stays ticked');
    expect(homeNames(tester), isNot(contains('Brot')));
    expect(homeNames(tester), contains('Salz'));
    expect(homeNames(tester), isNot(contains('Milch')));
    expect(trayNames(tester), contains('Milch'));
  });
}
