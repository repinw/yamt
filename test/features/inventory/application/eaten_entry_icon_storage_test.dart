import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/eaten_entry_icons.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/hooked_fake_firestore.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';

// G16 in lib/core/widgets/CRITERIA.md (#967) for the diary: the icon of an
// entry eaten from the Vorrat is stored in the background; an entry that the
// user changed or deleted meanwhile is not undone. The real repository runs
// on a fake Firestore that can place another write before the icon is
// written.

final _loggedAt = DateTime(2026, 11, 18, 12);

CalorieEntry _entry({double amount = 100}) => CalorieEntry.create(
  id: 'e',
  userId: 'user-1',
  name: 'Banane',
  mealType: MealType.lunch,
  consumedAmount: amount,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 90,
  per100Protein: 1,
  per100Carbs: 20,
  per100Fat: 0,
  loggedAt: _loggedAt,
  createdAt: _loggedAt,
  updatedAt: _loggedAt,
);

class _Diary {
  const new(this.firestore, this.mine, this.other, this.container);

  final HookedFakeFirestore firestore;
  final FirestoreCalorieLogRepository mine;
  final FirestoreCalorieLogRepository other;
  final ProviderContainer container;

  /// Starts the follow of [entry] and tells that the Vorrat knows the icon.
  void follow(CalorieEntry entry) {
    container.listen(eatenEntryIconSweepProvider, (_, _) {});
    container.read(eatenEntryIconsProvider.notifier).follow(entry);
    container.read(itemIconsProvider.notifier).report('vorrat', [
      (
        itemId: 'v1',
        name: 'Banane',
        icon: const ItemIcon(name: 'banane', generation: 1),
      ),
    ]);
  }
}

Future<_Diary> _open() async {
  final firestore = HookedFakeFirestore();
  final cipher = (
    uid: 'user-1',
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
  final mine = FirestoreCalorieLogRepository(
    dataCipher: cipher,
    firestore: firestore,
  );
  final other = FirestoreCalorieLogRepository(
    dataCipher: cipher,
    firestore: firestore,
  );
  await other.saveEntry(_entry());
  await pumpEventQueue();
  final container = ProviderContainer(
    overrides: [
      iconServerOverride(FakeItemIconServer()),
      calorieLogRepositoryProvider.overrideWithValue(mine),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
    ],
  );
  addTearDown(container.dispose);
  return _Diary(firestore, mine, other, container);
}

Future<void> _settle() async {
  for (var i = 0; i < 8; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  test(
    'the icon of an eaten entry is stored, and only the icon changes',
    () async {
      final diary = await _open();
      final before = (await diary.other.getById('e'))!;

      diary.follow(_entry());
      await _settle();

      final stored = (await diary.other.getById('e'))!;
      expect(stored.icon?.name, 'banane');
      expect(stored.toJson()..remove('icon'), before.toJson()..remove('icon'));
    },
  );

  test('an entry changed meanwhile keeps the change', () async {
    final diary = await _open();
    diary.firestore.beforeNextWrite = () async {
      await diary.other.saveEntry(_entry(amount: 200));
      await pumpEventQueue();
    };

    diary.follow(_entry());
    await _settle();

    final stored = (await diary.other.getById('e'))!;
    expect(
      stored.consumedAmount,
      200,
      reason: 'the amount that someone changed stays',
    );
  });

  test('an entry deleted meanwhile does not come back', () async {
    final diary = await _open();
    diary.firestore.beforeNextWrite = () async {
      await diary.other.deleteEntry('e');
      await pumpEventQueue();
    };

    diary.follow(_entry());
    await _settle();

    expect(await diary.other.getById('e'), isNull);
  });

  const banane = ItemIcon(name: 'banane', generation: 1);
  const forBanane = (name: 'Banane', icon: banane);

  test('the cache keeps an amount changed while its write is pending, and '
      'gets the icon', () async {
    final diary = await _open();
    await diary.mine.getById('e');
    final hang = Completer<void>();
    addTearDown(() {
      if (!hang.isCompleted) hang.complete();
    });
    diary.firestore.hangNextWrite = hang;
    // The save of the new amount is pending: the server has the old one.
    await diary.mine.saveEntry(_entry(amount: 200));

    await diary.mine.updateEntryIcon('e', forBanane);

    final cached = diary.mine.cachedById('e')!;
    expect(cached.consumedAmount, 200, reason: 'my amount stays in the cache');
    expect(cached.icon, banane, reason: 'and the entry gets the icon');
  });

  test('a retried transaction that finds the entry deleted does not report '
      'the icon as stored and does not cache it', () async {
    final diary = await _open();
    await diary.mine.getById('e');
    diary.firestore.betweenTransactionAttempts = () async {
      await diary.other.deleteEntry('e');
      await pumpEventQueue();
    };

    final stored = await diary.mine.updateEntryIcon('e', forBanane);

    expect(stored, isFalse, reason: 'nothing was stored');
    expect(diary.mine.cachedById('e')?.icon, isNull);
    expect(await diary.other.getById('e'), isNull);
  });
}
