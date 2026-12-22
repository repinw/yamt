import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/eaten_entry_icons.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';

// EatenEntryIcons and its sweep (#967): an entry eaten right from the search
// gets the icon its Vorrat item got, once it is known. Nothing here asks the
// server for a name: the Vorrat item asks.

const _banane = ItemIcon(name: 'banane', generation: 1);

CalorieEntry _entry({String? imageUrl, ItemIcon? icon}) => CalorieEntry.create(
  id: 'e',
  userId: 'user-1',
  name: 'Banane',
  mealType: MealType.lunch,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 90,
  per100Protein: 1,
  per100Carbs: 20,
  per100Fat: 0,
  imageUrl: imageUrl,
  loggedAt: DateTime(2026, 11, 18, 12),
  createdAt: DateTime(2026, 11, 18, 12),
  updatedAt: DateTime(2026, 11, 18, 12),
).copyWith(icon: icon);

class _World {
  const new(this.container, this.diary, this.server);

  final ProviderContainer container;
  final FakeCalorieLogRepository diary;
  final FakeItemIconServer server;

  EatenEntryIcons get following =>
      container.read(eatenEntryIconsProvider.notifier);

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await pumpEventQueue(times: 30);
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  /// A Vorrat item called "Banane" reports its icon.
  void vorratKnows(ItemIcon icon) =>
      container.read(itemIconsProvider.notifier).report('inventory', [
        (itemId: 'vorrat-banane', name: 'Banane', icon: icon),
      ]);

  CalorieEntry stored() => diary.entries.firstWhere((entry) => entry.id == 'e');
}

Future<_World> _open(
  CalorieEntry entry, {
  AppUpdateStatus status = const AppUpToDate(),
}) async {
  final server = FakeItemIconServer();
  final diary = FakeCalorieLogRepository(initialEntries: [entry]);
  final container = ProviderContainer(
    overrides: [
      itemIconHttpClientProvider.overrideWithValue(server.client),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      appUpdateStatusProvider.overrideWith((ref) => Stream.value(status)),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(eatenEntryIconsProvider, (_, _) {})
    ..listen(eatenEntryIconSweepProvider, (_, _) {});
  return _World(container, diary, server);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'an entry eaten from the search gets the icon once it is known',
    () async {
      final world = await _open(_entry());
      world.following.follow(_entry());
      await world.settle();
      expect(world.stored().icon, isNull, reason: 'Nothing is known yet.');

      world.vorratKnows(_banane);
      await world.settle();

      expect(world.stored().icon, _banane);
      expect(world.container.read(eatenEntryIconsProvider), isEmpty);
      expect(world.server.askedNames, isEmpty, reason: 'It asks for no name.');
    },
  );

  test('"nothing fits" is stored as such', () async {
    final world = await _open(_entry());
    world.following.follow(_entry());
    // Another food is asked once, so that the state of the server's list is
    // known; "Banane" itself is never asked here.
    world.container.read(itemIconsProvider.notifier).resolve([
      (id: 'kohl', name: 'Kohl', icon: null, mayAsk: true),
    ]);
    await world.settle();
    const none = ItemIcon(name: null, generation: 1);

    world.vorratKnows(none);
    await world.settle();

    expect(world.stored().icon, none);
    expect(world.server.askedNames, ['Kohl']);
  });

  test('an entry with a picture is not followed', () async {
    final entry = _entry(imageUrl: 'https://example.test/banane.jpg');
    final world = await _open(entry);

    world.following.follow(entry);
    world.vorratKnows(_banane);
    await world.settle();

    expect(world.container.read(eatenEntryIconsProvider), isEmpty);
    expect(world.stored().icon, isNull);
  });

  test('an entry with a named icon is not followed', () async {
    final entry = _entry(icon: _banane);
    final world = await _open(entry);

    world.following.follow(entry);

    expect(world.container.read(eatenEntryIconsProvider), isEmpty);
  });

  test('below the minimum version nothing is written', () async {
    final world = await _open(_entry(), status: const AppUpdateRequired());
    world.following.follow(_entry());

    world.vorratKnows(_banane);
    await world.settle();

    expect(world.stored().icon, isNull);
    expect(world.server.askedNames, isEmpty);
  });
}
