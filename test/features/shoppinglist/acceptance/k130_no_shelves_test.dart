import 'dart:async';
import 'dart:convert';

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
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';

import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

// Source: K130 in lib/features/shoppinglist/CRITERIA.md (user decisions
// 2026-12-12, 2026-12-20, 2026-12-22 (#1068); orchestrator rule 2026-12-21).
//
// Part 1: no shelf word on any page of the feature.
// Part 2: the cleanup of the stored shelf choices, on `fake_cloud_firestore`.
//
// ASSUMPTION (question for criteria and builder): the cleanup runs when the
// shopping list page opens ("first start after the update"). The criterion
// says "the app deletes ... once, by itself"; if the cleanup runs at another
// moment of the start, part 2 must open that point instead.
//
// Not tested: "the cleanup fails" (a delete that throws) and "offline": the
// fake database offers no way to make one document's delete fail without
// also breaking the list. The retry is covered by the test "no key yet".

/// Words that name a shelf. A text on the page must not hold one of them.
const _shelfWords = <String>[
  'regal',
  'sonstiges',
  'obst & gemüse',
  'obst &amp; gemüse',
  'trockenware',
  'backwaren',
  'fleisch & fisch',
  'nicht im katalog',
  'tiefkühl',
];

/// Asserts that nothing on the screen names a shelf or has a shelf key.
void _expectNoShelf(WidgetTester tester, String where) {
  final texts = <String>[
    for (final widget in tester.widgetList<Text>(find.byType(Text)))
      (widget.data ?? widget.textSpan?.toPlainText() ?? '').toLowerCase(),
  ];
  for (final text in texts) {
    for (final word in _shelfWords) {
      expect(
        text.contains(word),
        isFalse,
        reason: '$where: the text "$text" names a shelf ("$word")',
      );
    }
  }
  final shelfKeys = find.byWidgetPredicate((widget) {
    final key = widget.key;
    return key is ValueKey<String> && key.value.contains('shelf');
  });
  expect(shelfKeys, findsNothing, reason: '$where: a widget for a shelf');
}

final List<Map<String, dynamic>> _stored = [
  storedEntry('Milch', addedAt: past(1)),
  storedEntry('Bananen', addedAt: past(2)),
  storedEntry('Brot', addedAt: past(3)),
  storedEntry('Zaubertrank', addedAt: past(4)),
  storedEntry('Quark', isDone: true, doneAt: past(5)),
  storedEntry('Eiweißbrot', isFavorite: true, isArchived: true),
];

// ------------------------------------------------------------ own page pump

class _HouseholdPage {
  new(this.household, this.preferences);

  final StoredHousehold household;
  final MemoryAppPreferences preferences;

  /// Opens the page on the real list repository of [household]. [withKey]
  /// false: the household key is not ready, as at a start without a network.
  ///
  /// The cleanup waits until the app knows that its version is new enough
  /// (project rule for migrations): [appVersion] is the version of the app,
  /// [minVersion] the minimum version that the store config names, and
  /// [versionKnown] false means the app does not know its version yet.
  Future<void> open(
    WidgetTester tester, {
    bool withKey = true,
    String appVersion = '3.12.0',
    String minVersion = '3.12.0',
    bool versionKnown = true,
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
      () => household.firestore.doc('config/app_version').set({
        'min_version': minVersion,
        'latest_version': '3.12.0',
      }),
    );
    final container = ProviderContainer(
      overrides: [
        authStateChangesProvider.overrideWith(
          (ref) => Stream<User?>.value(_user),
        ),
        userProfileProvider.overrideWith(
          (ref) => Stream.value(
            const UserProfile(uid: 'user-1', householdId: 'household-1'),
          ),
        ),
        firebaseFirestoreProvider.overrideWithValue(household.firestore),
        householdCipherProvider.overrideWithValue(
          withKey ? household.householdCipher : null,
        ),
        shoppingListRepositoryProvider.overrideWithValue(
          ShoppingListRepository(
            firestore: household.firestore,
            householdCipher: household.householdCipher,
          ),
        ),
        appPreferencesProvider.overrideWithValue(preferences),
        clockProvider.overrideWithValue(() => acceptanceNow),
        appVersionProvider.overrideWith(
          (ref) => versionKnown
              ? Future.value(appVersion)
              : Completer<String>().future,
        ),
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
    await settle(tester);
  }

  Future<bool> hasShelfChoices(WidgetTester tester) async =>
      (await tester.runAsync(household.hasShelfChoices))!;
}

Future<_HouseholdPage> _household(WidgetTester tester) async {
  final household = (await tester.runAsync(StoredHousehold.open))!;
  await tester.runAsync(() async {
    for (final doc in _stored) {
      await household.putEntry(doc);
    }
    await household.putShelfChoices();
  });
  return _HouseholdPage(household, MemoryAppPreferences());
}

void main() {
  setUpAll(loadAppFonts);

  group('K130: no shelf on any page', () {
    testWidgets('K130: "Zuhause" and "Im Laden" show no shelf', (tester) async {
      await pumpListPage(tester, stored: _stored);

      expect(homeNames(tester), ['Milch', 'Bananen', 'Brot', 'Zaubertrank']);
      _expectNoShelf(tester, 'Zuhause');

      await showShop(tester);

      expect(shopNames(tester), ['Milch', 'Bananen', 'Brot', 'Zaubertrank']);
      _expectNoShelf(tester, 'Im Laden');
    });

    testWidgets('K130: the tray, its three words and the hits show no shelf', (
      tester,
    ) async {
      await pumpListPage(tester, stored: _stored);
      expect(keyed('shopping_list_tray'), findsOneWidget);

      for (final word in TrayWord.values) {
        await pickTrayWord(tester, word);
        _expectNoShelf(tester, 'the tray under ${word.name}');
      }
      await typeInTray(tester, 'Milch');
      expect(keyed('shopping_list_tray_tiles'), findsOneWidget);
      _expectNoShelf(tester, 'the hits of the tray');
    });

    testWidgets('K130: the details sheet shows no row "Regal" and no picker', (
      tester,
    ) async {
      await pumpListPage(tester, stored: _stored);

      await openEntrySheet(tester, 'Zaubertrank');

      expect(find.text('Zaubertrank'), findsWidgets);
      _expectNoShelf(tester, 'the details sheet');
    });

    testWidgets('K130: the sheet of a tray tile shows no shelf', (
      tester,
    ) async {
      await pumpListPage(tester, stored: _stored);
      expect(trayTile('Quark'), findsOneWidget);

      await longPressAndSettle(tester, trayTile('Quark'));

      expect(sheetIsOpen, isTrue);
      _expectNoShelf(tester, 'the sheet of a tray tile');
    });

    testWidgets('K130: the import page and its review show no shelf, though '
        'the reading still returns one', (tester) async {
      await pumpListPage(tester, stored: _stored);
      expect(keyed('shopping_list_import_button'), findsOneWidget);

      await tapAndSettle(tester, keyed('shopping_list_import_button'));

      expect(find.text('Liste importieren'), findsOneWidget);
      _expectNoShelf(tester, 'the import page');
    });

    testWidgets('K130: the review of an import ignores the shelf of the '
        'reading', (tester) async {
      useTallScreen(tester);
      final answer = jsonEncode({
        'items': [
          {'name': 'Zaubertrank', 'quantity': 1, 'shelf': 'other'},
          {'name': 'Gurke', 'quantity': 1, 'shelf': 'produce'},
        ],
        'skipped': <String>[],
      });
      await pumpShoppingPage(tester, aiAnswer: answer, appTheme: true);
      await tapAndSettle(tester, keyed('shopping_list_import_button'));
      await tester.enterText(
        find.byType(TextField).first,
        '- Zaubertrank\n- Gurke',
      );
      await settle(tester);
      await tapAndSettle(tester, find.text('Mit KI auslesen'));

      expect(find.text('Erkannte Artikel'), findsOneWidget);
      expect(find.textContaining('Zaubertrank'), findsWidgets);
      _expectNoShelf(tester, 'the review page');
    });
  });

  group('K130: the stored shelf choices are deleted', () {
    testWidgets('K130: first start after the update, online: the stored '
        'choices are gone, and the entries stay', (tester) async {
      final page = await _household(tester);
      expect(await page.hasShelfChoices(tester), isTrue);

      await page.open(tester);

      expect(find.byType(SnackBar), findsNothing, reason: 'no message');
      expect(await page.hasShelfChoices(tester), isFalse);
      final stored = (await tester.runAsync(
        page.household.repository.readAll,
      ))!;
      expect(
        {for (final item in stored) item.name},
        {for (final doc in _stored) doc['name']! as String},
        reason: 'the cleanup loses no entry, favorite or ticked entry',
      );
      expect(homeNames(tester), ['Milch', 'Bananen', 'Brot', 'Zaubertrank']);
    });

    testWidgets('K130: later starts of the same household delete nothing '
        'again', (tester) async {
      final page = await _household(tester);
      await page.open(tester);
      expect(await page.hasShelfChoices(tester), isFalse);

      await tester.runAsync(page.household.putShelfChoices);
      await page.open(tester);

      expect(
        await page.hasShelfChoices(tester),
        isTrue,
        reason: 'the cleanup ran once, a later start leaves a new document',
      );
    });

    testWidgets('K130: a start without the household key: the list opens as '
        'usual, no message; a later start deletes', (tester) async {
      final page = await _household(tester);

      await page.open(tester, withKey: false);

      expect(find.byType(SnackBar), findsNothing, reason: 'no message');
      expect(find.textContaining('Fehler'), findsNothing);
      expect(homeNames(tester), ['Milch', 'Bananen', 'Brot', 'Zaubertrank']);
      expect(await page.hasShelfChoices(tester), isTrue);

      await page.open(tester);

      expect(
        await page.hasShelfChoices(tester),
        isFalse,
        reason: 'the cleanup is tried again at a later start',
      );
    });

    testWidgets('K130: the app does not know its version yet: nothing is '
        'deleted, the list works as usual; a later opening deletes', (
      tester,
    ) async {
      final page = await _household(tester);

      await page.open(tester, versionKnown: false);

      expect(find.byType(SnackBar), findsNothing, reason: 'no message');
      expect(homeNames(tester), ['Milch', 'Bananen', 'Brot', 'Zaubertrank']);
      expect(await page.hasShelfChoices(tester), isTrue);

      await page.open(tester);

      expect(await page.hasShelfChoices(tester), isFalse);
    });

    testWidgets('K130: the version is below the minimum version: nothing is '
        'deleted, the list works as usual; a later opening with a new enough '
        'version deletes', (tester) async {
      final page = await _household(tester);

      await page.open(tester, appVersion: '3.11.0');

      expect(find.byType(SnackBar), findsNothing, reason: 'no message');
      expect(homeNames(tester), ['Milch', 'Bananen', 'Brot', 'Zaubertrank']);
      expect(await page.hasShelfChoices(tester), isTrue);

      await page.open(tester);

      expect(await page.hasShelfChoices(tester), isFalse);
    });
  });
}

class _MockUser extends Mock implements User {
  @override
  String get uid => 'user-1';
}

final User _user = _MockUser();
