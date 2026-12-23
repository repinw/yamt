// Support of the scan tests of K51 that need to choose the sources behind the
// search: the shared catalog and the barcode candidates that others learned.
// `openCollecting` fixes both to empty fakes, and a provider cannot be
// overridden twice, so this file builds the page with its own overrides. It
// has no commit store: these tests only look at rows.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';

import '../../../helpers/fake_barcode_sources.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_rest_to_stock_question_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../scanner/fakes/fake_user_changes_auth.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'search_hub_harness.dart';

/// Opens the search for [args] with the given sources behind it and a camera
/// that reads [code].
Future<void> openScanning(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  required String code,
  FakeOffProductSearchRepository? off,
  FakeGlobalFoodItemRepository? catalog,
  FakeGlobalBarcodeCandidateRepository? learned,
}) async {
  final diary = FlakyDiary();
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(diary.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  await openSearchHub(
    tester,
    args,
    catalog: catalog ?? FakeGlobalFoodItemRepository(),
    off: off ?? FakeOffProductSearchRepository(),
    vorratRepo: FakeSearchVorrat(const []),
    router: true,
    signedOut: false,
    scanBarcode: ({required context}) async => code,
    extraOverrides: <Override>[
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth('user-1')),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      restToStockQuestionRepositoryProvider.overrideWithValue(
        FakeRestToStockQuestionRepository(),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      globalBarcodeCandidateRepositoryProvider.overrideWithValue(
        learned ?? FakeGlobalBarcodeCandidateRepository(),
      ),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(() => today),
    ],
  );
}
