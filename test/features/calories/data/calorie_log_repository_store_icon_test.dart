import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

// CalorieLogRepository.updateEntryIcon (#967): only the icon changes.

const _banane = ItemIcon(name: 'banane', generation: 1);
const ItemIconToStore _forBanane = (name: 'Banane', icon: _banane);

final _loggedAt = DateTime(2026, 11, 18, 12);
final _updatedAt = DateTime(2026, 11, 18, 12, 5);

CalorieEntry _entry({String name = 'Banane', ItemIcon? icon}) =>
    CalorieEntry.create(
      id: 'e',
      userId: 'user-1',
      name: name,
      mealType: MealType.lunch,
      consumedAmount: 100,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 90,
      per100Protein: 1,
      per100Carbs: 20,
      per100Fat: 0,
      loggedAt: _loggedAt,
      createdAt: _loggedAt,
      updatedAt: _updatedAt,
    ).copyWith(icon: icon);

Future<FirestoreCalorieLogRepository> _open(CalorieEntry? entry) async {
  final signedIn = (
    uid: 'user-1',
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
  final repository = FirestoreCalorieLogRepository(
    dataCipher: signedIn,
    firestore: FakeFirebaseFirestore(),
  );
  if (entry != null) {
    await repository.saveEntry(entry);
    await pumpEventQueue();
  }
  return repository;
}

void main() {
  test('only the icon changes and updatedAt stays', () async {
    final repository = await _open(_entry());
    // Saving stamps the time of the save, so the test compares with it.
    final before = (await repository.getById('e'))!;

    await repository.updateEntryIcon('e', _forBanane);
    await pumpEventQueue();

    final stored = (await repository.getById('e'))!;
    expect(stored.icon, _banane);
    expect(stored.updatedAt, before.updatedAt);
    expect(stored.name, 'Banane');
    expect(stored.totalKcal, _entry().totalKcal);
    expect(stored.loggedAt, _loggedAt);
  });

  test('"nothing fits" is stored as such', () async {
    final repository = await _open(_entry());
    const none = ItemIcon(name: null, generation: 2);

    await repository.updateEntryIcon('e', (name: 'Banane', icon: none));
    await pumpEventQueue();

    expect((await repository.getById('e'))!.icon, none);
  });

  test('an entry renamed meanwhile is not written', () async {
    final repository = await _open(_entry(name: 'Bananen'));

    await repository.updateEntryIcon('e', _forBanane);
    await pumpEventQueue();

    expect((await repository.getById('e'))!.icon, isNull);
  });

  test('an entry that is gone is not written and not created', () async {
    final repository = await _open(null);

    await repository.updateEntryIcon('e', _forBanane);
    await pumpEventQueue();

    expect(await repository.getById('e'), isNull);
  });

  test('an entry with a named icon keeps it', () async {
    const own = ItemIcon(name: 'butter', generation: 1);
    final repository = await _open(_entry(icon: own));

    await repository.updateEntryIcon('e', _forBanane);
    await pumpEventQueue();

    expect((await repository.getById('e'))!.icon, own);
  });

  test('updateEntryIcon throws a StateError while signed out', () async {
    final repository = FirestoreCalorieLogRepository(
      dataCipher: null,
      firestore: FakeFirebaseFirestore(),
    );

    await expectLater(
      repository.updateEntryIcon('e', _forBanane),
      throwsStateError,
    );
  });
}
