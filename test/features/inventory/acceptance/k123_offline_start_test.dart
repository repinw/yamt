import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/own_serving_portion_repository.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/offline_phone_firestore.dart';
import 'acceptance_harness.dart' show VorratAcceptance, pumpVorrat;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart' show stockFood;

// Source: K123 in lib/features/inventory/CRITERIA.md (#1062, phone test
// 2026-12-24, finding 33): without a connection the page starts as with one.
//
// The serving repository of the app is the REAL one, over a Firestore that
// behaves like a phone without a connection (`OfflinePhoneFirestore`): a read
// without a source fails or hangs, a read from the cache answers with what
// the phone loaded once, a write reaches the cache at once and never
// completes. "The app closed and opened again" is a new app over the same
// phone. Nothing in these tests waits for a timeout: every wait is a bounded
// number of frames, so a page that waits for the server fails on the missing
// dock, never by running out of time.

const _user = 'user-1';
final String _skyrFingerprint = computeFoodFingerprint(name: 'Skyr Natur');

/// "Skyr Natur" in the Vorrat, [left] g left, no pack size known.
InventoryItem _skyr({int left = 300}) =>
    stockFood('Skyr Natur', id: 'skyr', left: left);

/// A phone whose server knows my portions "Löffel 15 g" and "Schüssel 250 g"
/// and that I ate 50 g of the Skyr last time; its cache is still empty.
Future<OfflinePhoneFirestore> _phoneWithMemory(WidgetTester tester) async {
  final phone = OfflinePhoneFirestore();
  final repository = FirestoreGlobalFoodServingSuggestionRepository(
    firestore: phone.server,
    currentUserId: _user,
  );
  final own = OwnServingPortionRepository(
    firestore: phone.server,
    currentUserId: _user,
  );
  final at = DateTime(2026, 12, 20, 12);
  for (final (label, grams) in [('Löffel', 15.0), ('Schüssel', 250.0)]) {
    await own.save(
      foodFingerprint: _skyrFingerprint,
      amount: grams,
      unit: ConsumedUnit.grams,
      label: label,
      savedAt: at,
    );
  }
  await repository.recordSelection(
    foodFingerprint: _skyrFingerprint,
    amount: 50,
    totalAmount: 50,
    unit: ConsumedUnit.grams,
    selectedAt: at,
  );
  // The writes of the batch go out in the background.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  return phone;
}

/// Opens the app over [items] on [phone] and the page of the Skyr.
Future<VorratAcceptance> _openPage(
  WidgetTester tester,
  OfflinePhoneFirestore phone, {
  List<InventoryItem>? items,
}) async {
  final world = await pumpVorrat(
    tester,
    items: items ?? [_skyr()],
    openItemId: 'skyr',
    extraOverrides: [
      globalFoodServingSuggestionRepositoryProvider.overrideWithValue(
        FirestoreGlobalFoodServingSuggestionRepository(
          firestore: phone,
          currentUserId: _user,
        ),
      ),
      ownServingPortionRepositoryProvider.overrideWithValue(
        OwnServingPortionRepository(firestore: phone, currentUserId: _user),
      ),
      appVersionProvider.overrideWithValue(const AsyncData('1.0.0+1')),
    ],
  );
  await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
  await dockSettle(tester);
  expect(
    find.byKey(eatDockKey),
    findsOneWidget,
    reason: 'the page shows without waiting for the server',
  );
  return world;
}

/// Closes the app; the phone, with its cache, stays.
Future<void> _closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

const List<OfflinePhoneMode> _modes = [
  OfflinePhoneMode.failing,
  OfflinePhoneMode.hanging,
];

const _fullList = [
  'Gramm',
  'Löffel (15 g)',
  'Schüssel (250 g)',
  'Zuletzt (50 g)',
  'Alles (300 g)',
  '+ Neue Portion',
];

void main() {
  testWidgets('K123: with a connection: 50, "Gramm", the list from the top is '
      'Gramm, Löffel 15 g, Schüssel 250 g, Zuletzt 50 g, Alles 300 g, + Neue '
      'Portion', (tester) async {
    final phone = await _phoneWithMemory(tester);
    await _openPage(tester, phone);

    expect(numberText(tester), '50');
    expect(portionFieldText(tester), 'Gramm');
    expect(await listOf(tester), _fullList);
  });

  for (final mode in _modes) {
    group('K123 ($mode)', () {
      testWidgets('K123: no connection, app closed and opened again: 50, '
          '"Gramm", the same list', (tester) async {
        final phone = await _phoneWithMemory(tester);
        await _openPage(tester, phone);
        expect(await listOf(tester), _fullList, reason: 'loaded once');
        await _closeApp(tester);

        phone.mode = mode;
        await _openPage(tester, phone);

        expect(numberText(tester), '50');
        expect(portionFieldText(tester), 'Gramm');
        expect(await listOf(tester), _fullList);
      });

      testWidgets('K123: no connection, I ate 80 g, then open the page again '
          'offline: 80, "Gramm", Gramm, Löffel 15 g, Zuletzt 80 g, Alles '
          '220 g, + Neue Portion ("Schüssel 250 g" is more than is left)', (
        tester,
      ) async {
        final phone = await _phoneWithMemory(tester);
        await _openPage(tester, phone);
        await _closeApp(tester);

        phone.mode = mode;
        final world = await _openPage(tester, phone);
        expect(numberText(tester), '50');
        await tapNumber(tester);
        await typeNumber(tester, '80');
        await tapMain(tester);
        expect(world.diary.entries, hasLength(1), reason: 'eaten offline');
        await _closeApp(tester);

        await _openPage(tester, phone, items: world.vorrat.items);

        expect(numberText(tester), '80');
        expect(portionFieldText(tester), 'Gramm');
        expect(await listOf(tester), [
          'Gramm',
          'Löffel (15 g)',
          'Zuletzt (80 g)',
          'Alles (220 g)',
          '+ Neue Portion',
        ]);
      });

      testWidgets('K123: no connection, this phone never loaded this food: '
          'the page starts as for a food never eaten, no waiting: 1, '
          '"Gramm", Gramm, Alles 300 g, + Neue Portion', (tester) async {
        final phone = await _phoneWithMemory(tester);
        phone.mode = mode;
        await _openPage(tester, phone);

        expect(numberText(tester), '1');
        expect(portionFieldText(tester), 'Gramm');
        expect(await listOf(tester), [
          'Gramm',
          'Alles (300 g)',
          '+ Neue Portion',
        ]);
      });

      testWidgets('K123: no connection, I save the portion "Becher" 150 g: '
          'at once the field reads "Becher (150 g)", the number "1" is '
          'selected, "Becher 150 g" is in the list, and still there when I '
          'open the page again', (tester) async {
        final phone = await _phoneWithMemory(tester);
        await _openPage(tester, phone);
        await _closeApp(tester);

        phone.mode = mode;
        await _openPage(tester, phone);
        await openPortionList(tester);
        await pickPortion(tester, '+ Neue Portion');
        await tester.enterText(find.byKey(eatDockNewPortionAmountKey), '150');
        await tester.enterText(find.byKey(eatDockNewPortionNameKey), 'Becher');
        await dockSettle(tester);
        await tester.tap(find.byKey(eatDockNewPortionSaveKey));
        await dockSettle(tester);

        expect(portionFieldText(tester), 'Becher (150 g)');
        expect(numberText(tester), '1');
        expect(numberSelected(tester), isTrue);
        expect(await listOf(tester), contains('Becher (150 g)'));
        await _closeApp(tester);

        await _openPage(tester, phone);
        expect(await listOf(tester), contains('Becher (150 g)'));
      });
    });
  }
}
