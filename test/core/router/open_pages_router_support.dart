// Support of the tests of K84 (#940): the REAL app router (appRouterProvider,
// with its redirects and its refresh listenable) over a faked data layer, in
// German, with a signed-in user whose onboarding is done.
import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/app_version.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/keyboard_back_scope.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/auth/domain/user_data_key_state.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_flow.dart';
import 'package:yamt/features/onboarding/provider/'
    'calorie_goal_onboarding_completed_provider.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../features/calories/support/fake_calories_repositories.dart';
import '../../features/calories/support/fake_planned_entry_repository.dart';
import '../../features/product_search_hub/acceptance/collect_scenario.dart'
    show settle;
import '../../features/product_search_hub/acceptance/replace_sheet_support.dart'
    show ReplaceVorrat;
import '../../features/product_search_hub/support/fake_product_search_sources.dart';
import '../../features/scanner/fakes/fake_user_changes_auth.dart';
import '../../features/scanner/fakes/in_memory_draft_repository.dart';
import '../../features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../helpers/auth_user_data_key_session.dart';
import '../../helpers/fake_barcode_sources.dart';
import '../../helpers/fake_prepared_meal_repository.dart';
import '../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../helpers/fake_voice_search_service.dart';
import '../../helpers/memory_app_preferences.dart';

/// Whether the data key of the fake session fails at its next read.
class DataKeyMode {
  /// Whether the next read of the key throws.
  bool fails = false;
}

class _SwitchableSession extends AuthUserDataKeySession {
  new(this._mode);

  final DataKeyMode _mode;

  @override
  Future<UserDataKeyState> build() async {
    if (_mode.fails) {
      throw StateError('no data key');
    }
    return await super.build();
  }
}

/// The user of the app: signed in, onboarding done.
const routerUserId = 'user-1';

/// The real router and what a test can do to it.
class RouterApp {
  const new _(
    this.container,
    this.auth,
    this.update,
    this.vorrat,
    this.dataKey,
    this._ref,
  );

  /// The container of the app.
  final ProviderContainer container;

  /// The sign-in; `signIn` reports the same user as a new object.
  final FakeUserChangesAuth auth;

  /// The version check; a new status is a report.
  final StreamController<AppUpdateStatus> update;

  /// The fake Vorrat.
  final ReplaceVorrat vorrat;

  /// Switch for a missing data key.
  final DataKeyMode dataKey;

  final WidgetRef Function() _ref;

  /// The real router.
  GoRouter get router => container.read(appRouterProvider);

  /// Opens the page of [item] like a tap on it in the Vorrat does.
  void openItemPage(InventoryItem item) {
    unawaited(
      InventoryItemHubFlow.open(
        context: container.read(navigatorKeyProvider).currentContext!,
        ref: _ref(),
        item: item,
      ),
    );
  }
}

/// A background report: what the app gets while nothing has to move.
enum BackgroundReport {
  /// The sign-in renews its key: the same user, a new object.
  signInRenewed,

  /// The data key becomes ready again (same key).
  dataKeyReadyAgain,

  /// The calorie goal check runs again (loading, then true).
  calorieGoalChecked,

  /// The version check reports a newer, not required, version.
  updateAvailable,
}

/// Triggers [kind] on [app] and lets the app react.
Future<void> sendReport(
  WidgetTester tester,
  RouterApp app,
  BackgroundReport kind,
) async {
  switch (kind) {
    case BackgroundReport.signInRenewed:
      app.auth.signIn(routerUserId);
    case BackgroundReport.dataKeyReadyAgain:
      app.container.invalidate(userDataKeySessionProvider);
    case BackgroundReport.calorieGoalChecked:
      app.container.invalidate(calorieGoalOnboardingCompletedProvider);
    case BackgroundReport.updateAvailable:
      app.update.add(const AppUpdateAvailable(AppVersion(99, 0, 0)));
  }
  await settle(tester);
  await settle(tester);
}

/// Opens the real app router at the diary, in German on a 411 dp phone.
Future<RouterApp> pumpRealRouter(
  WidgetTester tester, {
  List<OffProductSearchResult> hits = const <OffProductSearchResult>[],
  FakeOffProductSearchRepository? off,
  List<InventoryItem> vorrat = const <InventoryItem>[],
}) async {
  final stock = ReplaceVorrat(vorrat);
  final dataKey = DataKeyMode();
  final auth = FakeUserChangesAuth(routerUserId);
  final update = StreamController<AppUpdateStatus>.broadcast();
  final diary = FakeCalorieLogRepository();
  final settings = FakeCalorieSettingsRepository();
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(update.close);
  addTearDown(diary.dispose);
  addTearDown(settings.dispose);
  addTearDown(shopping.dispose);
  addTearDown(shelves.dispose);
  tester.view.physicalSize = const Size(411 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  WidgetRef? captured;
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 22, 9)),
      appPreferencesProvider.overrideWithValue(
        MemoryAppPreferences(
          completedCalorieGoalOnboardingUserIds: {routerUserId},
        ),
      ),
      firebaseAuthProvider.overrideWithValue(auth),
      userDataKeySessionProvider.overrideWith(
        () => _SwitchableSession(dataKey),
      ),
      appUpdateStatusProvider.overrideWith((ref) async* {
        yield const AppUpToDate();
        yield* update.stream;
      }),
      receiptDraftRepositoryProvider.overrideWithValue(InMemoryDraftStore()),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      calorieSettingsRepositoryProvider.overrideWithValue(settings),
      burnWeekLiveSyncProvider.overrideWith((ref) => null),
      voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
      deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
      globalFoodItemRepositoryProvider.overrideWithValue(
        FakeGlobalFoodItemRepository(),
      ),
      offProductSearchRepositoryProvider.overrideWithValue(
        off ?? FakeOffProductSearchRepository(results: hits),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(stock),
      firebaseFirestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      globalBarcodeCandidateRepositoryProvider.overrideWithValue(
        FakeGlobalBarcodeCandidateRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  // Like lib/app.dart: the Vorrat controller stays alive, or "Ersetzen"
  // writes nothing ("Aktion fehlgeschlagen").
  container.listen(
    inventoryItemsControllerProvider,
    (_, _) {},
    onError: (_, _) {},
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      // Like the app: it watches the router, which keeps the listeners of
      // the refresh alive.
      child: Consumer(
        builder: (context, ref, _) {
          captured = ref;
          return MaterialApp.router(
            theme: AppTheme.light(),
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: ref.watch(appRouterProvider),
            // As in the app: the first back closes an open keyboard.
            builder: (_, child) => KeyboardBackScope(child: child!),
          );
        },
      ),
    ),
  );
  await settle(tester);
  await settle(tester);
  return RouterApp._(container, auth, update, stock, dataKey, () => captured!);
}
