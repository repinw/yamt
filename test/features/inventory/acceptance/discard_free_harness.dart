import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_flow.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_detail_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';
import 'acceptance_harness.dart' show acceptanceNow, pack, settle;
import 'eat_dock_handles.dart';

export 'acceptance_harness.dart' show pack, settle;
export 'discard_free_steps.dart';

/// Key of the button that opens the page of the Vorrat item.
const openItemKey = Key('discard_free_open_item');

/// Key of the button that opens the page of the meal.
const openMealKey = Key('discard_free_open_meal');

/// Key of the trash button on the page of a Vorrat item with stock: the bin
/// of the dock.
const Key trashKey = eatDockBinKey;

/// Key of the trash button on the page of a used-up Vorrat item, which has no
/// dock.
const usedUpTrashKey = Key('eat_page_delete_button');

/// Key of the "Wegwerfen" action in the card "Mahlzeit".
const throwAwayKey = Key('eat_meal_action_throw_away');

/// The one waste record that was stored before this change.
const oldWasteRecord = <String, dynamic>{
  'id': 'old-waste-1',
  'source_type': 'inventoryItem',
  'source_id': 'old-item',
  'name': 'Altes Brot',
  'reason': 'expired',
  'discarded_amount': 1,
};

/// The collection of waste records of the household, watched in the fake
/// Firestore only, so that the test does not depend on how the app writes.
const _wasteCollection = 'households/household-1/inventory_discard_events';

/// A pack of "Skyr", 500 g, with [grams] left.
InventoryItem skyr(int grams) => pack('skyr', grams, name: 'Skyr');

/// A pack of "Milch", 1000 ml, with [ml] left.
InventoryItem milch(int ml) => pack('milch', ml, name: 'Milch').copyWith(
  amountUnit: InventoryAmountUnit.milliliter,
  initialAmount: 1000,
  weight: '1 l',
);

/// A pack of "Eier", 10 pieces, with [pieces] left.
InventoryItem eier(int pieces) => pack('eier', pieces, name: 'Eier').copyWith(
  amountUnit: InventoryAmountUnit.piece,
  amountScale: inventoryPieceAmountScale,
  initialAmount: 10 * inventoryPieceAmountScale,
  currentAmount: pieces * inventoryPieceAmountScale,
  weight: '10 Stk',
);

/// The meal "Linsensuppe" with [portions] of 4 portions left.
PreparedMeal linsensuppe({int portions = 4}) => PreparedMeal(
  id: 'suppe',
  name: 'Linsensuppe',
  totalPortions: 4,
  remainingPortions: portions,
  totalKcal: 800,
  totalProtein: 40,
  totalCarbs: 100,
  totalFat: 20,
  createdAt: acceptanceNow,
  updatedAt: acceptanceNow,
  components: const [],
);

/// The meal "Pizza" counted in pieces, with [pieces] of 8 left.
PreparedMeal pizza({int pieces = 8}) =>
    linsensuppe(portions: pieces)
        .copyWith(name: 'Pizza', totalPortions: 8, servedInPieces: true);

/// What a test looks at after the app ran.
class DiscardWorld {
  const new _({
    required this.container,
    required this.vorrat,
    required this.meals,
    required this.firestore,
  });

  /// The providers of the app.
  final ProviderContainer container;

  /// The fake Vorrat.
  final FakeInventoryItemRepository vorrat;

  /// The fake meals; each write is reported on their stream.
  final StreamingMeals meals;

  /// The fake Firestore of the household.
  final FakeFirebaseFirestore firestore;

  /// The items of the Vorrat with this [name].
  List<InventoryItem> itemsNamed(String name) => [
    for (final item in vorrat.items)
      if (item.name == name) item,
  ];

  /// The stored waste records by id: the raw documents of the collection.
  Future<Map<String, Map<String, dynamic>>> wasteRecords(
    WidgetTester tester,
  ) async {
    final snapshot = await tester.runAsync(
      () => firestore.collection(_wasteCollection).get(),
    );
    return {for (final doc in snapshot!.docs) doc.id: doc.data()};
  }

  /// Expects that the waste records are the one old record, as stored.
  Future<void> expectWasteUntouched(WidgetTester tester) async {
    expect(await wasteRecords(tester), {
      oldWasteRecord['id']! as String: oldWasteRecord,
    }, reason: 'no waste record is written, changed or deleted');
  }
}

/// The fake meals, with a stream that reports every write like Firestore.
class StreamingMeals extends FakePreparedMealRepository {
  new(List<PreparedMeal> meals) : super(meals: meals);

  /// Whether the writes are refused.
  bool refuses = false;

  /// Whether the writes throw.
  bool throwsOnWrite = false;

  /// While set, a write waits for it before it is stored.
  Completer<void>? holdBeforeWrite;

  /// While set, a write waits for it after it is stored and reported, so the
  /// app hears the change before the write returns.
  Completer<void>? holdAfterWrite;

  /// Someone else deletes [mealId]: stored and reported at once, not held.
  Future<void> deleteOutside(String mealId) async {
    await super.delete(mealId);
    _changes.add(List.of(meals));
  }

  Future<bool> _beforeWrite() async {
    await holdBeforeWrite?.future;
    if (throwsOnWrite) throw StateError('the write failed');
    return !refuses;
  }

  final _changes = StreamController<List<PreparedMeal>>.broadcast();

  @override
  Stream<List<PreparedMeal>> watchAll() async* {
    yield List.of(meals);
    yield* _changes.stream;
  }

  @override
  Future<bool> save(PreparedMeal meal) async {
    if (!await _beforeWrite()) return false;
    final saved = await super.save(meal);
    _changes.add(List.of(meals));
    await holdAfterWrite?.future;
    return saved;
  }

  @override
  Future<bool> delete(String mealId) async {
    if (!await _beforeWrite()) return false;
    final deleted = await super.delete(mealId);
    _changes.add(List.of(meals));
    await holdAfterWrite?.future;
    return deleted;
  }
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// Opens a page with two buttons, one for the page of the Vorrat item
/// [openItemId] and one for the page of the meal "Linsensuppe", in German,
/// with only the data layer faked. The household has one old waste record.
Future<DiscardWorld> pumpDiscardFree(
  WidgetTester tester, {
  List<InventoryItem> items = const [],
  List<PreparedMeal> meals = const [],
  String openItemId = 'skyr',
  InventoryActivityEventRepository? activity,
  InventoryActivityActor? actor,
}) async {
  final firestore = FakeFirebaseFirestore();
  final key = await tester.runAsync(PayloadCipher.newDataKey);
  final cipher = PayloadCipher(key!);
  await tester.runAsync(
    () => firestore
        .collection(_wasteCollection)
        .doc(oldWasteRecord['id']! as String)
        .set(oldWasteRecord),
  );
  final vorrat = FakeInventoryItemRepository(items);
  final storedMeals = StreamingMeals(meals);
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      ...householdMembersOverrides(memberCount: 1),
      householdDataScopeProvider.overrideWithValue((
        householdId: 'household-1',
        firestore: firestore,
        cipher: cipher,
      )),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      preparedMealRepositoryProvider.overrideWithValue(storedMeals),
      mealStockRepositoryProvider.overrideWithValue(
        FakeMealStockRepository(
          items: vorrat,
          meals: storedMeals,
          activity: activity,
        ),
      ),
      inventoryActivityEventRepositoryProvider.overrideWithValue(
        activity ?? NoActivityEvents(),
      ),
      if (actor != null)
        inventoryActivityActorProvider.overrideWithValue(actor),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(() => acceptanceNow),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(inventoryItemsProvider, (_, _) {})
    ..listen(preparedMealsProvider, (_, _) {})
    // The writers keep their undo state, as the app keeps them warm.
    ..listen(inventoryItemsControllerProvider, (_, _) {})
    ..listen(preparedMealsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    key: openItemKey,
                    onPressed: () => InventoryItemHubFlow.open(
                      context: context,
                      ref: ref,
                      item: ref
                          .read(inventoryItemsProvider)
                          .requireValue
                          .firstWhere((item) => item.id == openItemId),
                    ),
                    child: const Text('open item'),
                  ),
                  FilledButton(
                    key: openMealKey,
                    onPressed: () => PreparedMealDetailFlow.open(
                      context: context,
                      ref: ref,
                      meal: ref.read(preparedMealsProvider).requireValue.single,
                    ),
                    child: const Text('open meal'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await settle(tester);
  // The fake Firestore of the household answers in real time.
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settle(tester);
  addTearDown(() async {
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  return DiscardWorld._(
    container: container,
    vorrat: vorrat,
    meals: storedMeals,
    firestore: firestore,
  );
}
