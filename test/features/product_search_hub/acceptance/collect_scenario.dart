import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_collection_bar.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';

import '../../../helpers/fake_barcode_sources.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_rest_to_stock_question_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../scanner/fakes/fake_user_changes_auth.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import '../../inventory/acceptance/eat_dock_handles.dart' show eatDockNumberKey;
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

/// The diary of the app as a fake. While [failAtEntry] is set, the entry
/// with this number (counted over all saves) is not saved: it throws once.
class FlakyDiary extends FakeCalorieLogRepository {
  /// Creates the diary.
  new({this.failAtEntry});

  /// The number of the entry whose save fails once, from 1.
  int? failAtEntry;

  /// How many entries the app tried to save.
  int tried = 0;

  @override
  Future<void> saveEntryForCurrentUser(CalorieEntry entry) async {
    tried++;
    if (failAtEntry != null && tried == failAtEntry) {
      failAtEntry = null;
      throw StateError('diary save failed');
    }
    await super.saveEntryForCurrentUser(entry);
  }
}

/// The Vorrat of the app as a fake. While [failAtFood] is set, the write
/// that would bring the food with this number (counted over all new foods)
/// into the Vorrat fails once, and nothing of that write is stored.
class FlakyVorrat extends FakeSearchVorrat {
  /// Creates the Vorrat with [items].
  new(super.items, {this.failAtFood});

  /// The number of the new food whose write fails once, from 1.
  int? failAtFood;

  int _written = 0;

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    await Future<void>.delayed(Duration.zero);
    final known = {for (final item in this.items) item.id};
    final fresh = items.where((item) => !known.contains(item.id)).length;
    if (failAtFood != null && fresh > 0 && _written + fresh >= failAtFood!) {
      failAtFood = null;
      return false;
    }
    _written += fresh;
    return await super.replaceItems(items);
  }
}

/// The Vorrat commit store of the app as a fake: it saves the entry in the
/// fake diary and takes each pending amount out of the fake Vorrat.
class _CommitStore implements InventoryCalorieEntryCommitStore {
  new(this._vorrat, this._diary);

  final FakeSearchVorrat _vorrat;
  final FakeCalorieLogRepository _diary;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    final results = <InventoryCalorieEntryCommitResult>[];
    final items = List<InventoryItem>.of(_vorrat.items);
    for (final pending in pendingConsumptions) {
      final index = items.indexWhere((item) => item.id == pending.itemId);
      final reduced = items[index].reducedBy(
        pending.amount,
        consumedAt: entry.loggedAt,
      )!;
      items[index] = reduced;
      results.add(
        InventoryCalorieEntryCommitResult(
          itemId: reduced.id,
          quantity: reduced.quantity,
          currentAmount: reduced.currentAmount,
        ),
      );
    }
    await _diary.saveEntryForCurrentUser(entry);
    await _vorrat.replaceItems(items);
    return results;
  }

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> saveEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async => null;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> deleteEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async => null;
}

/// The search page with the data layer behind it, to look at what saving
/// leaves in the diary and in the Vorrat.
class CollectApp {
  const new _(this.diary, this.vorrat, this.planned);

  /// The fake diary.
  final FlakyDiary diary;

  /// The fake Vorrat.
  final FlakyVorrat vorrat;

  /// The plans of later days.
  final FakePlannedEntryRepository planned;
}

/// The way in Essen on the chosen day and meal of the K26 examples.
final essen = ProductSearchHubRouteArgs.diary(
  preselectedMealType: MealType.breakfast,
  preselectedLoggedAt: today,
);

/// The day the tests run on: the clock of the app stands here.
final today = DateTime(2026, 12, 22, 9);

/// Opens the search for [args] as a page that was pushed over a start page
/// (button "open"), over the fake data layer.
Future<CollectApp> openCollecting(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  List<InventoryItem> vorrat = const <InventoryItem>[],
  List<OffProductSearchResult> hits = const <OffProductSearchResult>[],
  ThemeData? theme,
  double width = 411,
  double textScale = 1,
  int? failDiaryAt,
  int? failVorratAt,
  PushedRoutes? routes,
  ProductSearchHubBarcodeScan? scanBarcode,
  FlakyDiary? diaryOverride,
  FlakyVorrat? vorratOverride,
  bool offline = false,
  FakeOffProductSearchRepository? off,
  List<Override> moreOverrides = const <Override>[],
  Locale locale = const Locale('de'),
}) async {
  final diary = diaryOverride ?? FlakyDiary(failAtEntry: failDiaryAt);
  final stock = vorratOverride ?? FlakyVorrat(vorrat, failAtFood: failVorratAt);
  final planned = FakePlannedEntryRepository();
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(diary.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  await openSearchHub(
    tester,
    args,
    catalog: FakeGlobalFoodItemRepository(),
    off: off ?? FakeOffProductSearchRepository(results: hits),
    theme: theme,
    width: width,
    textScale: textScale,
    vorratRepo: stock,
    offline: offline,
    router: true,
    signedOut: false,
    routes: routes,
    scanBarcode: scanBarcode,
    locale: locale,
    extraOverrides: <Override>[
      ...moreOverrides,
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth('user-1')),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
        _CommitStore(stock, diary),
      ),
      plannedEntryRepositoryProvider.overrideWithValue(planned),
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
        FakeGlobalBarcodeCandidateRepository(),
      ),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(() => today),
    ],
  );
  return CollectApp._(diary, stock, planned);
}

/// Lets the page and the fake data layer run.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Taps the plus of [name] and lets the page react.
Future<void> collect(WidgetTester tester, String name) async {
  expect(plusOf(name), findsOneWidget, reason: 'the plus of $name');
  await tester.tap(plusOf(name));
  await settle(tester);
}

/// The left part of the bar, found by its screen reader label.
Finder barOf(int count) =>
    find.bySemanticsLabel('Liste öffnen, $count gesammelt');

/// Opens the list with a tap on the bar.
Future<void> openList(WidgetTester tester, int count) async {
  expect(barOf(count), findsWidgets, reason: 'the bar holds $count foods');
  await tester.tap(barOf(count).first);
  await settle(tester);
}

/// Whether the button that holds [text] can be tapped.
bool buttonEnabled(WidgetTester tester, Finder text) {
  final button = find.ancestor(
    of: text.first,
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
  expect(button, findsOneWidget, reason: 'the button around the text');
  return tester.widget<ButtonStyleButton>(button).onPressed != null;
}

/// Types [text] into the field of the sheet that is open (the last field).
Future<void> typeInSheet(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).last, text);
  await tester.pump(const Duration(milliseconds: 200));
}

/// Presses the soft keyboard's back, like the phone does.
Future<void> phoneBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}

/// Closes the page of a food with the system back, as the phone does: the
/// number has the focus at once, so the first back closes only the keyboard
/// and a second one leaves the page (K104, K138).
Future<void> backOutOfFoodPage(WidgetTester tester) async {
  await phoneBack(tester);
  if (find.byKey(eatDockNumberKey).evaluate().isNotEmpty) {
    await phoneBack(tester);
  }
}

/// The two foods of the examples in K24: "Apfel" 58 kcal with a serving of
/// 90 g, and "Reis" 117 kcal with a serving of 160 g.
List<OffProductSearchResult> appleAndRice() => [
  hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
  hit('Reis', brand: 'Uncle', serving: 160, nutrition: fullLabel(117)),
];

/// The first line of the bar as it reads: "name, amount". The number and
/// the unit of the amount hold a no-break space ("90\u00A0g"), the space after
/// the comma is a normal one (K24, review 2026-12-25). The list, the rows and
/// the screen reader keep normal spaces, so they are not written with this.
String barText(String name, String amount) => '$name, ${keepTogether(amount)}';

/// A whole bar line [line] ("Apfel, 90 g", plain spaces) as the bar shows it:
/// the amount after the last comma is kept together.
String barTextOf(String line) {
  final cut = line.lastIndexOf(', ');
  return barText(line.substring(0, cut), line.substring(cut + 2));
}

/// The text of the bar's second line (the Vorrat's "1 Packung, 500 g") or of
/// any other text where the criteria do not say whether a number and its unit
/// hold a no-break space: found with normal or no-break spaces alike.
Finder textWithAnySpace(String text) => find.byWidgetPredicate(
  (widget) => plainTextOf(widget) == text,
  description: 'a text that reads "$text" (any kind of space)',
);

/// The text of a [Text] (also `Text.rich`) with no-break spaces made normal;
/// '' for any other widget.
String plainTextOf(Widget widget) => widget is Text
    ? (widget.data ?? widget.textSpan?.toPlainText() ?? '').replaceAll(
        noBreakSpace,
        ' ',
      )
    : '';

/// A text that holds [text], found with normal or no-break spaces alike.
Finder textContainingAnySpace(String text) => find.byWidgetPredicate(
  (widget) => plainTextOf(widget).contains(text),
  description: 'a text that holds "$text" (any kind of space)',
);

/// The text of the collection bar that names exactly [amount] ("200 g" or
/// "Skyr, 200 g"), with normal or no-break spaces (Essen holds the no-break
/// space on the first line, the Vorrat keeps normal ones, K24).
Finder inBarExactly(String amount) => find.descendant(
  of: find.byType(ProductSearchCollectionBar),
  matching: find.byWidgetPredicate((widget) {
    final text = plainTextOf(widget);
    return text == amount || text.endsWith(', $amount');
  }, description: 'a bar text that names exactly $amount'),
);
