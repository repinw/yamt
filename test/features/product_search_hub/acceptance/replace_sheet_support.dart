// Support of the acceptance tests of "Produkt ersetzen" (#940, round 4,
// part B, K68 to K77): the Vorrat item "Apfel" is opened on its page, the
// button "Produkt ersetzen" is tapped, and the sheet of the search stands
// over the page. Only the data layer is faked.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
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
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_barcode_sources.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/fake_voice_search_service.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../scanner/fakes/fake_user_changes_auth.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart' show settle;
import 'generic_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

export 'collect_scenario.dart' show phoneBack, settle;
export 'search_hub_harness.dart' show PushedRoutes;

// Keys the builder must use (new widgets of round 4, part B).

/// The sheet "Produkt ersetzen" as a whole (its surface, below the dimmed
/// strip).
const replaceSheetKey = Key('replace_search_sheet');

/// The back arrow at the left of the field, which closes the sheet.
final Finder replaceSheetBackButton = find.descendant(
  of: find.byKey(replaceSheetKey),
  matching: find.widgetWithIcon(IconButton, Icons.arrow_back_rounded),
);

/// The drag handle at the top of the sheet.
const replaceSheetHandleKey = Key('replace_sheet_handle');

/// The page with the values of a generic food (K72).
const genericValuesPageKey = Key('generic_values_page');

/// The item's page (the Vorrat page the sheet stands over).
const _openKey = Key('replace_host_open_item');

/// The text under which the item's page names a failed action.
const actionFailedText = 'Aktion fehlgeschlagen. Bitte erneut versuchen.';

/// The text of the partly used up item (K75).
const partlyUsedText =
    'Du kannst den Kandidaten nur tauschen, solange der Artikel noch '
    'vollständig vorhanden ist.';

/// Milch, 3,5 % Fett: 62 kcal per 100 ml, a drink.
final Map<String, Object?> serverMilch35 = serverFood(
  id: 'milch_35',
  name: 'Milch, 3,5 % Fett',
  note: null,
  icon: 'milch',
  basis: 'ml',
  kcal: 62,
  fat: 3.5,
  carbs: 4.8,
  protein: 3.3,
);

/// The Vorrat item "Apfel" of the examples: 1 Stück left, untouched.
InventoryItem apfelItem({String id = 'apfel-1', int left = 1, int? initial}) =>
    vorratFood(
      'Apfel',
      id: id,
      left: left,
      initial: initial,
      unit: InventoryAmountUnit.piece,
      nutrition: label(kcal: 52, fat: 0, carbs: 13.8, protein: 0.3),
    );

/// The brand hit "Skyr", Milprima, of the examples.
OffProductSearchResult skyrMilprima() => hit(
  'Skyr',
  brand: 'Milprima',
  size: '500 g',
  code: '23922181',
  nutrition: label(kcal: 58, fat: 0.5, carbs: 4, protein: 10),
);

/// A Vorrat that can fail like Firestore: writes return false while
/// [failWrites] is set, reads throw while [unreadable] is set.
class ReplaceVorrat extends FakeSearchVorrat {
  /// Creates the Vorrat with [items].
  new(super.items);

  /// Whether every write fails.
  bool failWrites = false;

  /// Whether the search's reads of the Vorrat fail (the item's page does
  /// not read it).
  bool unreadable = false;

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    if (failWrites) {
      await Future<void>.delayed(Duration.zero);
      return false;
    }
    return await super.replaceItems(items);
  }

  @override
  Future<List<InventoryItem>> readAll() async {
    if (unreadable) {
      await Future<void>.delayed(Duration.zero);
      throw StateError('vorrat read failed');
    }
    return await super.readAll();
  }

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    if (unreadable) {
      await Future<void>.delayed(Duration.zero);
      throw StateError('vorrat watch failed');
    }
    yield* super.watchAll();
  }

  @override
  Future<List<InventoryItem>> readRecentManualItems({
    required int limit,
  }) async {
    if (unreadable) {
      await Future<void>.delayed(Duration.zero);
      throw StateError('vorrat read failed');
    }
    return await super.readRecentManualItems(limit: limit);
  }
}

/// The app of a test of "Produkt ersetzen".
class ReplaceApp {
  const new _(this.vorrat, this.off, this.routes);

  /// The fake Vorrat.
  final ReplaceVorrat vorrat;

  /// The fake search server and Open Food Facts.
  final FakeOffProductSearchRepository off;

  /// The routes pushed on the root navigator.
  final PushedRoutes routes;

  /// The item as the Vorrat holds it now.
  InventoryItem itemOf(String id) =>
      vorrat.items.firstWhere((item) => item.id == id);
}

/// Opens [item] (in the Vorrat with [others]) on its page in German over the
/// fake data layer; with [tapReplace] it taps "Produkt ersetzen" and lets
/// the sheet open.
Future<ReplaceApp> openReplace(
  WidgetTester tester, {
  InventoryItem? item,
  List<InventoryItem> others = const [],
  List<OffProductSearchResult> hits = const [],
  List<Map<String, Object?>> foods = const [],
  FakeOffProductSearchRepository? off,
  FakeGlobalFoodItemRepository? catalog,
  double width = 411,
  double textScale = 1,
  bool dark = false,
  bool offline = false,
  bool unreadable = false,
  bool tapReplace = true,
  bool expectSheet = true,
  Locale locale = const Locale('de'),
  List<Override> moreOverrides = const [],
}) async {
  final opened = item ?? apfelItem();
  final vorrat = ReplaceVorrat([opened, ...others]);
  final server =
      off ??
      await serverWith(eaten: foods, raw: foods, hits: hits, perWord: true);
  final routes = PushedRoutes();
  final diary = FakeCalorieLogRepository();
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(diary.dispose);
  addTearDown(shopping.dispose);
  addTearDown(shelves.dispose);
  tester.view.physicalSize = Size(width * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final container = ProviderContainer(
    overrides: [
      voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
      deviceOfflineProvider.overrideWith((ref) => Stream.value(offline)),
      globalFoodItemRepositoryProvider.overrideWithValue(
        catalog ?? FakeGlobalFoodItemRepository(),
      ),
      offProductSearchRepositoryProvider.overrideWithValue(server),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth('user-1')),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      globalBarcodeCandidateRepositoryProvider.overrideWithValue(
        FakeGlobalBarcodeCandidateRepository(),
      ),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 22, 9)),
      ...moreOverrides,
    ],
  );
  addTearDown(container.dispose);
  container.listen(
    inventoryItemsControllerProvider,
    (_, _) {},
    onError: (_, _) {},
  );
  final router = container.read(
    Provider<GoRouter>(
      (ref) => GoRouter(
        observers: [routes],
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Consumer(
              builder: (context, ref, _) => Scaffold(
                body: FilledButton(
                  key: _openKey,
                  onPressed: () => InventoryItemHubFlow.open(
                    context: context,
                    ref: ref,
                    item: opened,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          // The real routes of the app, without its start route.
          ...buildAppRoutes(ref).skip(1),
        ],
      ),
    ),
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.textInput, (_) async => null);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await settle(tester);
  await tester.tap(find.byKey(_openKey));
  await settle(tester);
  // The Vorrat breaks only for the search: the item's page already holds it.
  vorrat.unreadable = unreadable;
  if (tapReplace) {
    final replace = find.byKey(const Key('eat_item_action_replace'));
    expect(replace, findsOneWidget, reason: 'the item page offers the swap');
    await tester.ensureVisible(replace);
    await tester.tap(replace);
    await settle(tester);
    if (expectSheet) {
      expect(
        find.byKey(replaceSheetKey),
        findsOneWidget,
        reason: '"Produkt ersetzen" opens the sheet of the search (K68)',
      );
    }
  }
  return ReplaceApp._(vorrat, server, routes);
}

/// The text the field of the search holds now.
String fieldText(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(searchFieldKey),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// Whether the sheet stands there.
Finder get sheet => find.byKey(replaceSheetKey);

/// The top edge and the height of the sheet.
({double top, double height}) sheetBox(WidgetTester tester) {
  expect(sheet, findsOneWidget, reason: 'the sheet stands there');
  final rect = tester.getRect(sheet);
  return (top: rect.top, height: rect.height);
}

/// Taps the button "Ersetzen" (the values page, the form, the AI page).
Future<void> tapErsetzen(WidgetTester tester) async {
  final button = find.text('Ersetzen');
  expect(button, findsOneWidget, reason: 'one button "Ersetzen" stands there');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await settle(tester);
}

/// The row of [name] in the sheet, tapped outside its plus.
Future<void> tapRowName(WidgetTester tester, String name) async {
  final row = rowHas(name);
  expect(row, findsOneWidget, reason: 'the row $name stands there');
  await tester.tap(
    find.descendant(of: row, matching: find.textContaining(name)).first,
  );
  await settle(tester);
}

/// The row whose title holds [part]: rows read "Skyr Milprima" (K15, K17)
/// and "Name · 500 g" (K50), so a name is found as a part of the title.
Finder rowHas(String part) => find.ancestor(
  of: find.descendant(of: searchRows, matching: find.textContaining(part)),
  matching: searchRows,
);

/// The sheet, also while a page above it hides it.
Finder get sheetBelow => find.byKey(replaceSheetKey, skipOffstage: false);

/// The Vorrat as the test sees it: names of all items.
List<String> vorratNames(ReplaceApp app) => [
  for (final item in app.vorrat.items) item.name,
];
