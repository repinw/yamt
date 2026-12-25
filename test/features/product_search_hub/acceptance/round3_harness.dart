// Shared by the acceptance tests of round 3 of #940 (K24, K26, K30 to K36,
// K53, K56, K58 to K61, K61): the search page over the fake data layer on a
// 384 dp phone, with the plans, the catalog and the barcodes as fakes the test
// can read, and the day of the criteria for planning (Wed. 2026-12-23).
import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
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
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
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
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../inventory/acceptance/eat_dock_handles.dart';
import '../../scanner/fakes/fake_user_changes_auth.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

/// Wednesday 2026-12-23, the "today" of K53.
final round3Today = DateTime(2026, 12, 23, 9);

/// The way in Essen on today and "Snack" (the list says "Heute · Snack").
final essenSnack = ProductSearchHubRouteArgs.diary(
  preselectedMealType: MealType.snack,
  preselectedLoggedAt: round3Today,
);

/// The plans of the app. [failAt] is the number (counted over all saves, from
/// 1) of the plan whose save fails once; nothing of that save is stored.
class FlakyPlans extends FakePlannedEntryRepository {
  /// Creates the plans.
  new({this.failAt});

  /// The number of the save that fails once.
  int? failAt;

  /// How many saves the app tried.
  int tried = 0;

  @override
  Future<void> savePlannedEntry(CalorieEntry entry) async {
    tried++;
    if (failAt != null && tried == failAt) {
      failAt = null;
      throw StateError('plan save failed');
    }
    await super.savePlannedEntry(entry);
  }
}

/// A plan store whose saves wait until [release] is completed.
class SlowPlans extends FlakyPlans {
  /// Creates the plans.
  new();

  /// Lets the saves finish.
  final release = Completer<void>();

  @override
  Future<void> savePlannedEntry(CalorieEntry entry) async {
    await release.future;
    await super.savePlannedEntry(entry);
  }
}

/// A diary whose saves wait for a gate each, in the order of the saves; a
/// save without a gate waits for nothing.
class GatedDiary extends FlakyDiary {
  /// Creates the diary with [gates].
  new(this.gates);

  /// One gate per save, in order.
  final List<Completer<void>> gates;

  int _saves = 0;

  @override
  Future<void> saveEntryForCurrentUser(CalorieEntry entry) async {
    final index = _saves++;
    if (index < gates.length) await gates[index].future;
    await super.saveEntryForCurrentUser(entry);
  }
}

/// A Vorrat whose writes wait for a gate each, in the order of the writes.
class GatedVorrat extends FlakyVorrat {
  /// Creates the Vorrat with [items] and [gates].
  new(super.items, this.gates);

  /// One gate per write, in order.
  final List<Completer<void>> gates;

  int _writes = 0;

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    final index = _writes++;
    if (index < gates.length) await gates[index].future;
    return await super.replaceItems(items);
  }
}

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

/// The search page with the data layer behind it, to read what a test needs.
class Round3App {
  const new _({
    required this.diary,
    required this.vorrat,
    required this.planned,
    required this.catalog,
    required this.barcodes,
  });

  /// The fake diary.
  final FlakyDiary diary;

  /// The fake Vorrat.
  final FlakyVorrat vorrat;

  /// The fake plans.
  final FlakyPlans planned;

  /// The shared catalog; it records what is written to it.
  final FakeGlobalFoodItemRepository catalog;

  /// The barcodes assigned to products; it records every assignment.
  final FakeGlobalBarcodeCandidateRepository barcodes;
}

/// Opens the search for [args] as a page that was pushed over a start page,
/// on a 384 dp phone (the user's) at text size 1.0, over the fake data layer.
/// The clock stands on [round3Today].
Future<Round3App> openRound3(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  List<InventoryItem> vorrat = const <InventoryItem>[],
  List<OffProductSearchResult> hits = const <OffProductSearchResult>[],
  FakeOffProductSearchRepository? off,
  ThemeData? theme,
  double width = 384,
  double textScale = 1,
  FlakyDiary? diary,
  FlakyVorrat? vorratRepo,
  FlakyPlans? planned,
  FakeGlobalFoodItemRepository? catalog,
  bool offline = false,
  List<Override> moreOverrides = const <Override>[],
  Locale locale = const Locale('de'),
}) async {
  final diaryRepo = diary ?? FlakyDiary();
  final stock = vorratRepo ?? FlakyVorrat(vorrat);
  final plans = planned ?? FlakyPlans();
  final shared = catalog ?? RememberingCatalog();
  final barcodes = FakeGlobalBarcodeCandidateRepository();
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(diaryRepo.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  await openSearchHub(
    tester,
    args,
    catalog: shared,
    off: off ?? FakeOffProductSearchRepository(results: hits),
    theme: theme,
    width: width,
    textScale: textScale,
    vorratRepo: stock,
    offline: offline,
    router: true,
    signedOut: false,
    locale: locale,
    extraOverrides: <Override>[
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth('user-1')),
      calorieLogRepositoryProvider.overrideWithValue(diaryRepo),
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
        _CommitStore(stock, diaryRepo),
      ),
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      restToStockQuestionRepositoryProvider.overrideWithValue(
        FakeRestToStockQuestionRepository(),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      globalBarcodeCandidateRepositoryProvider.overrideWithValue(barcodes),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(() => round3Today),
      ...moreOverrides,
    ],
  );
  return Round3App._(
    diary: diaryRepo,
    vorrat: stock,
    planned: plans,
    catalog: shared,
    barcodes: barcodes,
  );
}

/// The plus of the row that [name] names, however the row writes its brand:
/// "Babylove dazunehmen" and "Birne Babylove dazunehmen" both match.
Finder plusLike(String name) =>
    find.bySemanticsLabel(RegExp('${RegExp.escape(name)}.* dazunehmen'));

/// Types [word] and taps the plus of the row that [row] names.
Future<void> typeAndCollect(
  WidgetTester tester,
  String word,
  String row,
) async {
  await typeSearch(tester, word);
  await collect(tester, row);
}

/// Taps the text [label] and lets the page react.
Future<void> tapText(WidgetTester tester, String label) async {
  expect(find.text(label), findsWidgets, reason: 'the text "$label"');
  await tester.tap(find.text(label).last);
  await settle(tester);
}

/// Expects that the paragraph of [finder] has one line, drawn whole.
void expectOneWholeLine(WidgetTester tester, Finder finder, String reason) {
  expect(finder, findsWidgets, reason: '$reason: it shows');
  final paragraph = tester.renderObject<RenderParagraph>(finder.first);
  final lines = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  final tops = {for (final box in lines) box.top.round()};
  expect(tops, hasLength(1), reason: '$reason: on one line');
  expect(paragraph.didExceedMaxLines, isFalse, reason: '$reason: not cut');
}

/// The amounts of the plans and entries, as `(name, grams)`, sorted.
List<(String, double)> named(Iterable<CalorieEntry> entries) => [
  for (final e in entries) (e.name, e.consumedAmount),
]..sort((a, b) => a.$1 == b.$1 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1));

/// The day (without time) of [entry].
DateTime dayOf(CalorieEntry entry) => DateUtils.dateOnly(entry.loggedAt);

/// What the Vorrat holds of [name], all packs together.
int stockOf(Round3App app, String name) => [
  for (final item in app.vorrat.items)
    if (item.name == name) item.currentAmount,
].fold(0, (sum, amount) => sum + amount);

/// Taps "Zurück zur Suche" on the list.
Future<void> backToSearchFromList(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
  await settle(tester);
}

/// The main button of the page of a single food (the eat page, the page of an
/// estimate or of a new product), found by its key because its text is "Ins
/// Tagebuch" or, while something is collected, "Hinzufügen" (K52).
const Key mainButtonKey = eatDockMainButtonKey;

/// Taps the main button of the page in front and lets the page react.
Future<void> confirmMainButton(WidgetTester tester) async {
  expect(find.byKey(mainButtonKey), findsWidgets, reason: 'the main button');
  await tester.tap(find.byKey(mainButtonKey).last);
  await settle(tester);
}

/// The shared catalog, which also answers with what was written to it, as
/// the real one does.
class RememberingCatalog extends FakeGlobalFoodItemRepository {
  /// Creates the catalog.
  new();

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    final found = await super.searchCandidates(
      normalizedName: normalizedName,
      normalizedStoreName: normalizedStoreName,
      barcode: barcode,
      foodFingerprint: foodFingerprint,
      searchTokens: searchTokens,
      limit: limit,
    );
    return [...appendedItems, ...found];
  }
}

/// What the amount field of the sheet that is open holds, and what of it is
/// selected.
({String text, TextSelection selection}) sheetField(WidgetTester tester) {
  final controller = tester
      .widget<EditableText>(find.byType(EditableText).last)
      .controller;
  return (text: controller.text, selection: controller.selection);
}

/// Types [digits] into the field of the sheet that is open the way a keyboard
/// does: each digit replaces what is selected, or goes in at the cursor.
Future<void> typeLikeAKeyboard(WidgetTester tester, String digits) async {
  final controller = tester
      .widget<EditableText>(find.byType(EditableText).last)
      .controller;
  for (final digit in digits.split('')) {
    controller.value = controller.value.replaced(
      TextRange(
        start: controller.selection.start,
        end: controller.selection.end,
      ),
      digit,
    );
    final end = controller.selection.end < 0
        ? controller.text.length
        : controller.selection.end;
    controller.selection = TextSelection.collapsed(offset: end);
    await tester.pump();
  }
}
