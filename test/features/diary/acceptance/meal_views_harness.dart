// Shared setup of the acceptance tests for the views of "Essensliste" and the
// meal page (#1015 step 2, M1 ff. in lib/features/diary/CRITERIA.md). The
// expectations live in the test files. Everything here drives the app through
// its repositories, its saved layout and its screen; the seams the builder
// has to give are in acceptance_contract.dart (FoodListView, MealBarKeys,
// MealPageKeys).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_switch_list_tile.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_eat_flow.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_quick_entry_label.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show germanLinesIn;
import 'plan_accept_fake.dart';
import 'tile_edit_harness.dart';

/// Loads the app's real font (Geist) under its own name and under the one the
/// harness's default theme uses, so text measures with real glyph widths
/// instead of the wide test font. Call it in `setUpAll`.
Future<void> loadRealFonts() async {
  await loadAppFonts();
  final loader = FontLoader('Roboto');
  for (final file in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Geist-$file.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// The kcal target of "Mittagessen" in these tests: a day goal of 1.460 kcal
/// split 20 / 50 / 20 / 10 over the meal times gives 730 for lunch, as the
/// criteria's examples say.
const lunchTarget = 730;

/// The saved split of the day over the meal times (`DiaryMealShares`).
const _sharesKey = 'diary_meal_shares_v1';

/// The switch that turns the meal targets on (`DiaryPaceMarkerController`).
const _paceMarkerKey = 'diary_pace_marker_v2';
const _oldPaceMarkerKey = 'diary_pace_marker_v1';

/// A food entry of Thursday (the day of the test) with exactly these totals.
CalorieEntry food(
  String id,
  String name,
  MealType meal, {
  double kcal = 100,
  double protein = 0,
  double carbs = 0,
  double fat = 0,
  int hour = 12,
  int dayOffset = 3,
  String? imageUrl,
  String? imageAssetId,
}) {
  final day = runDay(dayOffset);
  final at = DateTime(day.year, day.month, day.day, hour);
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: name,
    mealType: meal,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: kcal,
    per100Protein: protein,
    per100Carbs: carbs,
    per100Fat: fat,
    imageUrl: imageUrl,
    imageAssetId: imageAssetId,
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
  );
}

/// A harness for Thursday 10:00 with the day goal that gives [lunchTarget],
/// the meal targets on, the given eaten entries and open plans of the day,
/// and, when [view] (or the raw [storedMode]) is given, a saved layout that
/// shows "Essensliste" in that view (a user who chose it, M3). Without both
/// no layout is saved: a new install.
///
/// "Soll-Strich" (the pace marker) is on unless stored otherwise: nothing
/// stored is a new install (M36). [markerOff] stores that the user turned it
/// off. [markerBeforeUpdate] stores the value the build before the update
/// kept for it (the old key; 1 was on, nothing was off, M37). [pauseToday]
/// makes
/// Thursday a pause day, [shares] are the shares of the meal times in percent.
Future<DiaryAcceptanceHarness> mealDay({
  List<CalorieEntry> eaten = const [],
  List<CalorieEntry> planned = const [],
  FoodListView? view,
  String? storedMode,
  bool markerOff = false,
  int? markerBeforeUpdate,
  bool pauseToday = false,
  String shares = '20,50,20,10',
}) async {
  final harness = DiaryAcceptanceHarness(
    now: morningOf(runDay(3)),
    goalKcal: 1460,
    eaten: {runDay(0): 1000, runDay(1): 1000, runDay(2): 1000},
    pauseDays: {if (pauseToday) runDay(3)},
  );
  await harness.preferences.setString(_sharesKey, shares);
  if (markerOff) {
    await harness.preferences.setInt(_paceMarkerKey, 0);
  }
  if (markerBeforeUpdate != null) {
    await harness.preferences.setInt(_oldPaceMarkerKey, markerBeforeUpdate);
  }
  for (final entry in eaten) {
    await harness.log.saveEntry(entry);
  }
  harness.plans.plans.addAll(planned);
  // A tap on the check button of a plan eats it (our flows tap it); master's
  // flows that need the real accept service do not use this day.
  harness.extraOverrides.addAll(planAcceptOverrides(harness.plans));
  final mode = storedMode ?? view?.id;
  if (mode != null) {
    await saveLayout(harness, tiles: [place(DiaryTileIds.entries, mode: mode)]);
  }
  return harness;
}

/// The rectangle of the widget with [key], or null when it is absent.
Rect? rectOf(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  return finder.evaluate().isEmpty ? null : tester.getRect(finder.first);
}

/// Whether the keyed arrow points down (not turned by half a turn), read from
/// the render transform.
bool keyedArrowPointsDown(WidgetTester tester, Key key) {
  final object = tester.renderObject(find.byKey(key).first);
  return object.getTransformTo(null).entry(1, 1) > 0;
}

/// The numbers of the macro line of [meal], in the order E, K, F, or an
/// empty list when the line is absent or does not read E, K, F.
List<int> macroNumbers(WidgetTester tester, String meal) {
  final line = find.byKey(MealBarKeys.macroLine(meal));
  if (line.evaluate().isEmpty) return const [];
  final lines = germanLinesIn(tester, line);
  return lines.isEmpty ? const [] : lines.first.values;
}

/// Taps the image row of [meal].
Future<void> tapImageRow(WidgetTester tester, String meal) async {
  await tester.ensureVisible(find.byKey(MealBarKeys.imageRow(meal)));
  await settle(tester);
  await tester.tap(find.byKey(MealBarKeys.imageRow(meal)));
  await settle(tester);
}

/// What a tap opens the meal page of [meal] with: the one line of an empty
/// meal time (M54), else the heading of the meal block (M14).
Finder mealPageTarget(String meal) {
  final line = find.byKey(MealBarKeys.emptyLine(meal));
  return line.evaluate().isNotEmpty
      ? line
      : find.byKey(MealBarKeys.heading(meal));
}

/// Closes the opened meal time [meal] with a tap on the left end of its
/// first line (the word "Gegessen", or "Geplant" when nothing was eaten), so
/// that no button on that line is hit (M56).
Future<void> closeOpened(WidgetTester tester, String meal) async {
  final eaten = find.byKey(MealBarKeys.openedEaten(meal));
  final line = eaten.evaluate().isNotEmpty
      ? eaten
      : find.byKey(MealBarKeys.openedPlanned(meal));
  expect(line, findsOneWidget, reason: 'the first line of the open $meal');
  final rect = tester.getRect(line);
  await tester.tapAt(Offset(rect.left + 16, rect.center.dy));
  await settle(tester);
}

/// The bottom of the opened meal time [meal]: the lower of its last entry
/// row and its last line "Mahlzeit kopieren" (M56, M49).
double openedBottom(WidgetTester tester, String meal, List<String> rowIds) {
  var bottom = tester.getRect(find.byKey(MealBarKeys.heading(meal))).bottom;
  for (final id in rowIds) {
    for (final key in [
      DiaryMealsSectionKeys.entryTile(id),
      DiaryMealsSectionKeys.plannedEntryTile(id),
    ]) {
      final row = find.byKey(key);
      if (row.evaluate().isNotEmpty) {
        bottom = bottom > tester.getRect(row.first).bottom
            ? bottom
            : tester.getRect(row.first).bottom;
      }
    }
  }
  final copy = find.byKey(
    DiaryMealsSectionKeys.mealCopyButton(MealType.values.byName(meal)),
  );
  if (copy.evaluate().isNotEmpty) {
    final copyBottom = tester.getRect(copy.first).bottom;
    bottom = bottom > copyBottom ? bottom : copyBottom;
  }
  return bottom;
}

/// Turns "Nach Plan" off through its button in the budget card.
Future<void> turnAfterPlanOff(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(DiaryBudgetCardKeys.afterPlanChip));
  await tester.tap(find.byKey(DiaryBudgetCardKeys.afterPlanChip));
  await settle(tester);
}

/// The names of the meal times that have a block, top to bottom.
List<String> blockOrder(WidgetTester tester) {
  final found = <(String, double)>[
    for (final meal in MealType.sectionOrder)
      if (find.byKey(MealBarKeys.block(meal.name)).evaluate().isNotEmpty)
        (
          meal.name,
          tester.getTopLeft(find.byKey(MealBarKeys.block(meal.name))).dy,
        ),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (name, _) in found) name];
}

/// Holds "Essensliste", taps "Ansicht", and returns the view choice.
Future<Finder> openViewChoice(WidgetTester tester) async {
  await tester.ensureVisible(tileSlot(DiaryTileIds.entries).first);
  await settle(tester);
  await holdTile(tester, DiaryTileIds.entries);
  await tapMenuAction(tester, TileMenuAction.view);
  final sheet = find.byKey(TileEditKeys.viewSheet);
  expect(sheet, findsOneWidget, reason: 'the view choice is open');
  return sheet;
}

/// Taps the view named [label] in the view choice [sheet].
Future<void> tapView(WidgetTester tester, Finder sheet, String label) async {
  await tester.tap(find.descendant(of: sheet, matching: find.text(label)));
  await settle(tester);
}

/// Taps "Fertig" in the view choice [sheet].
Future<void> tapViewDone(WidgetTester tester, Finder sheet) async {
  await tester.tap(find.descendant(of: sheet, matching: find.text('Fertig')));
  await settle(tester);
}

/// Whether the food list shows the view "Balken": a meal block stands on the
/// page (the view "Liste" has none).
bool showsBars() => find
    .byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith(
            'diary-meal-block-',
          ),
    )
    .evaluate()
    .isNotEmpty;

/// With the side menu for adding food open, logs "Skyr" (120 kcal) through
/// the quick entry and lets the flow end.
Future<void> addSkyrByQuickEntry(WidgetTester tester) async {
  final source = find.byKey(
    DiaryMealsSectionKeys.quickEatSource(DiaryQuickEatSource.quickEntry),
  );
  expect(source, findsOneWidget, reason: 'the side menu is open');
  await tester.tap(source);
  await settle(tester);
  await tester.enterText(find.byKey(DiaryQuickEntryPage.nameKey), 'Skyr');
  await tester.enterText(
    find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
    '120',
  );
  await tester.pump();
  await tester.tap(find.byKey(DiaryQuickEntryPage.confirmKey));
  await settle(tester);
}

/// Opens the menu "Tagesbudget" through the settings of the budget tile (D27)
/// and returns the switch "Soll-Strich" in it.
Future<Finder> openSollStrichMenu(WidgetTester tester) async {
  await holdTile(tester, DiaryTileIds.budget);
  await tapMenuAction(tester, TileMenuAction.settings);
  final toggle = find.byKey(DiaryBudgetCardKeys.paceSwitch);
  expect(toggle, findsOneWidget, reason: 'the menu has "Soll-Strich"');
  return toggle;
}

/// Whether the switch "Soll-Strich" is on.
bool sollStrichOn(WidgetTester tester) => tester
    .widget<AppSwitchListTile>(find.byKey(DiaryBudgetCardKeys.paceSwitch))
    .value;

/// Closes the menu "Tagesbudget" and leaves edit mode.
Future<void> closeSollStrichMenu(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
  await tapDone(tester);
}

/// Switches "Soll-Strich" to [on] in the menu "Tagesbudget" and leaves it.
Future<void> setSollStrich(WidgetTester tester, {required bool on}) async {
  final toggle = await openSollStrichMenu(tester);
  if (sollStrichOn(tester) != on) {
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await settle(tester);
  }
  expect(sollStrichOn(tester), on, reason: 'the switch took the choice');
  await closeSollStrichMenu(tester);
}

/// Reads the state of "Soll-Strich" from the menu and leaves it.
Future<bool> readSollStrich(WidgetTester tester) async {
  await openSollStrichMenu(tester);
  final on = sollStrichOn(tester);
  await closeSollStrichMenu(tester);
  return on;
}

/// The font weight of the text [finder] draws (the merged style that the
/// `Text` hands to its paragraph).
FontWeight? weightOf(WidgetTester tester, Finder finder) {
  final paragraph = find.descendant(
    of: finder,
    matching: find.byType(RichText),
  );
  final target = paragraph.evaluate().isNotEmpty
      ? paragraph.evaluate().first.widget as RichText
      : tester.widget<RichText>(finder);
  return target.text.style?.fontWeight;
}

/// Whether [weight] is bolder than the normal weight.
bool isBold(FontWeight? weight) =>
    weight != null && weight.value >= FontWeight.w600.value;

/// A local image store that holds the pictures of the given asset ids; every
/// other asset has no bytes on this phone.
class MemoryImageStore implements LocalImageStore {
  /// Creates a store that has a 1 x 1 picture for each of [assetIds].
  new(Iterable<String> assetIds)
    : _bytes = {
        for (final id in assetIds) localImageAssetRef(id): _onePixelPng,
      };

  final Map<LocalImageRef, Uint8List> _bytes;

  static final Uint8List _onePixelPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChw'
    'GA60e6kgAAAABJRU5ErkJggg==',
  );

  @override
  Future<Uint8List?> readBytes(LocalImageRef imageRef) async =>
      _bytes[imageRef];

  @override
  Future<void> saveBytes({
    required LocalImageRef imageRef,
    required Uint8List bytes,
  }) async => _bytes[imageRef] = bytes;

  @override
  Future<void> deleteImage(LocalImageRef imageRef) async =>
      _bytes.remove(imageRef);

  @override
  Future<void> copyImage({
    required LocalImageRef sourceRef,
    required LocalImageRef targetRef,
  }) async {
    final bytes = _bytes[sourceRef];
    if (bytes != null) _bytes[targetRef] = bytes;
  }
}

/// Gives the pictures of [assetIds] to [harness]'s phone.
void givePictures(DiaryAcceptanceHarness harness, Iterable<String> assetIds) {
  harness.extraOverrides.add(
    localImageStoreProvider.overrideWithValue(MemoryImageStore(assetIds)),
  );
}
