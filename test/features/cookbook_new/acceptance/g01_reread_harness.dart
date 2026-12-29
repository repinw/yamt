// Shared setup of the G1 acceptance tests: the Gekocht page over a meals
// stream that re-reads like Firestore.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/screen_wake_lock.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';

/// An activity log that records nothing.
class FakeActivityRepository implements InventoryActivityEventRepository {
  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 100}) =>
      const Stream.empty();

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async => true;
}

final _now = DateTime.utc(2026, 12, 22, 8);

PreparedMeal g1Pot() => PreparedMeal(
  id: 'pot-1',
  name: 'Eintopf',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 800,
  totalProtein: 40,
  totalCarbs: 100,
  totalFat: 20,
  createdAt: _now,
  updatedAt: _now,
  components: const [],
  inPot: true,
);

/// Streams the meals like Firestore: a read delivers at once, after [delay]
/// once [slow] is set, or only when [gate] completes.
class G1Meals extends FakePreparedMealRepository {
  new({super.meals});

  static const delay = Duration(milliseconds: 60);

  /// Whether a read takes [delay] to deliver.
  bool slow = false;

  /// While set and not completed, a read waits for it.
  Completer<List<PreparedMeal>>? gate;

  int watches = 0;

  final _changes = StreamController<List<PreparedMeal>>.broadcast();

  /// Stores [next] as the Vorrat and tells every open live list at once, like
  /// Firestore does for a change made elsewhere.
  void push(List<PreparedMeal> next) {
    meals = List.of(next);
    _changes.add(List.of(next));
  }

  @override
  Stream<List<PreparedMeal>> watchAll() {
    watches++;
    final open = gate;
    if (open != null && !open.isCompleted) {
      return Stream.fromFuture(open.future);
    }
    final first = slow
        ? Stream.fromFuture(Future.delayed(delay, () => meals))
        : Stream.value(meals);
    return _then(first);
  }

  Stream<List<PreparedMeal>> _then(Stream<List<PreparedMeal>> first) async* {
    yield* first;
    yield* _changes.stream;
  }
}

final g1Utensil = KitchenUtensil(
  id: 'u-1',
  name: 'Topf',
  weightGrams: 500,
  createdAt: _now,
  updatedAt: _now,
);

class G1Rig {
  new() {
    auth.add(FakeSignedInUser('u1'));
    profile.add(profileWith());
  }

  final meals = G1Meals(meals: [g1Pot()]);
  final auth = StreamController<FakeSignedInUser?>();
  final profile = StreamController<UserProfile?>();

  UserProfile profileWith({String household = 'h1', String? displayName}) =>
      UserProfile(
        uid: 'u1',
        householdId: household,
        ownHouseholdId: 'h1',
        displayName: displayName,
      );

  /// Changes my display name, so that the Vorrat meals are read again.
  void rename(String name) =>
      auth.add(FakeSignedInUser('u1', displayName: name));

  late final container = ProviderContainer(
    overrides: [
      preparedMealRepositoryProvider.overrideWithValue(meals),
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        FakePreparedMealTemplateRepository(),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(
        FakeInventoryItemRepository(const []),
      ),
      inventoryActivityEventRepositoryProvider.overrideWithValue(
        FakeActivityRepository(),
      ),
      inventoryActivityActorProvider.overrideWithValue(null),
      screenWakeLockProvider.overrideWithValue(
        ScreenWakeLock(toggle: ({required on}) async {}),
      ),
      kitchenUtensilRepositoryProvider.overrideWithValue(
        FakeKitchenUtensilRepository([g1Utensil]),
      ),
      authStateChangesProvider.overrideWith((ref) => auth.stream),
      // A new name in the account loads the profile again, like the app does.
      userProfileProvider.overrideWith((ref) {
        final name = ref.watch(
          authStateChangesProvider.select(
            (user) => user.asData?.value?.displayName,
          ),
        );
        return name == null
            ? profile.stream
            : Stream.value(profileWith(displayName: name));
      }),
    ],
  );

  late final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('start-page')),
      ),
      GoRoute(
        path: '/cooked',
        builder: (_, _) => const CookedMealPage(mealId: 'pot-1'),
      ),
    ],
  );

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    unawaited(router.push<void>('/cooked'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    unawaited(auth.close());
    unawaited(profile.close());
  }
}
