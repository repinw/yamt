// Helpers of the tray tests (issue #1068, K114 to K132). Every key is a plain
// string of the contract `1068-schluessel.md`, so the tests compile before
// the page is built. This file adds to `home_shop_harness.dart`; it does not
// change it.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

/// [hours] before the fixed "now" of the tests.
DateTime hoursBefore(int hours) =>
    acceptanceNow.subtract(Duration(hours: hours));

/// Wednesday breakfast of the week of [acceptanceNow].
final ({DateTime day, MealType mealType}) wednesdayBreakfast = (
  day: DateTime(2026, 11, 18),
  mealType: MealType.breakfast,
);

/// Friday dinner of the week of [acceptanceNow].
final ({DateTime day, MealType mealType}) fridayDinner = (
  day: DateTime(2026, 11, 20),
  mealType: MealType.dinner,
);

/// A ticked entry as it is stored: done, with the time it was ticked.
Map<String, dynamic> storedTicked(
  String name, {
  required DateTime at,
  String? brand,
  String? note,
  int quantity = 1,
  bool isFavorite = false,
  List<String>? recipes,
  int repeatEveryDays = 0,
  int repeatQuantity = 1,
  DateTime? nextDueDate,
  String? stockItemId,
  String? imageUrl,
  ShoppingPlannedMeal? plannedFor,
}) => storedEntry(
  name,
  brand: brand,
  note: note,
  quantity: quantity,
  isDone: true,
  doneAt: at,
  addedAt: at.subtract(const Duration(hours: 1)),
  isFavorite: isFavorite,
  recipes: recipes,
  repeatEveryDays: repeatEveryDays,
  repeatQuantity: repeatQuantity,
  nextDueDate: nextDueDate,
  stockItemId: stockItemId,
  imageUrl: imageUrl,
  plannedFor: plannedFor,
);

/// A favorite that is not on the list, as it is stored.
Map<String, dynamic> storedFavoriteOff(
  String name, {
  int repeatEveryDays = 0,
  int repeatQuantity = 1,
  String? stockItemId,
  String? imageUrl,
}) => storedEntry(
  name,
  isFavorite: true,
  isArchived: true,
  repeatEveryDays: repeatEveryDays,
  repeatQuantity: repeatQuantity,
  stockItemId: stockItemId,
  imageUrl: imageUrl,
);

/// Opens the shopping list page with the stored entries [stored] (JSON maps)
/// and [privateStored] (entries of my private list), the [suggestions] the
/// page gets from the Vorrat and the plan, on a phone [width] by [height] dp.
Future<ShoppingAcceptance> pumpTrayPage(
  WidgetTester tester, {
  List<Map<String, dynamic>> stored = const [],
  List<Map<String, dynamic>> privateStored = const [],
  AsyncValue<List<ShoppingSuggestion>> suggestions = const AsyncData([]),
  double width = 390,
  double height = 844,
  double textScale = 1,
  DateTime? now,
  int members = 1,
}) => pumpShoppingPage(
  tester,
  items: [
    for (final json in stored) ShoppingListItem.fromJson(json),
    for (final json in privateStored)
      ShoppingListItem.fromJson(json, isPrivate: true),
  ],
  suggestions: suggestions,
  members: members,
  phone: Size(width, height),
  textScale: textScale,
  clock: AcceptanceClock(now ?? acceptanceNow),
  appTheme: true,
);

/// A Vorrat item that is used up, as the page gets it.
ShoppingSuggestion usedUp(String name, {String? brand}) =>
    ShoppingSuggestion(name: name, brand: brand, isOutOfStock: true);

/// A Vorrat item that is nearly empty, as the page gets it.
ShoppingSuggestion nearlyEmpty(String name, {String? brand}) =>
    ShoppingSuggestion(name: name, brand: brand, isLowStock: true);

/// What the plan needs, as the page gets it.
ShoppingSuggestion planNeed(String name, ShoppingPlannedMeal meal) =>
    ShoppingSuggestion(name: name, plannedFor: meal);

// ------------------------------------------------------------------- texts

/// The words of every paragraph of the tile [tile] except the name (broken,
/// cut, or its first letter as the stand-in): the lines under the name.
List<String> tileLinesOf(WidgetTester tester, Finder tile, String name) => [
  for (final text in paragraphTexts(tester, tile))
    if (!isNameText(text, name)) text,
];

/// The lines under the name of the tile [name] in the tray. When several
/// tiles carry the name (a favorite and a catalog hit), the lines of the one
/// with the most lines.
List<String> trayLines(WidgetTester tester, String name) {
  final lines = <List<String>>[
    for (var i = 0; i < trayTile(name).evaluate().length; i++)
      tileLinesOf(tester, trayTile(name).at(i), name),
  ];
  expect(lines, isNotEmpty, reason: 'a tile "$name" in the tray');
  return lines.reduce((a, b) => a.length >= b.length ? a : b);
}

/// The lines under the name of the tile [name] on "Zuhause".
List<String> homeLines(WidgetTester tester, String name) =>
    tileLinesOf(tester, homeTile(name), name);

/// The words of the hint line of the tray, or null when it is not there.
String? trayHintLine(WidgetTester tester) {
  final hint = keyed('shopping_list_tray_hint');
  if (hint.evaluate().isEmpty) return null;
  return paragraphTexts(tester, hint).join(' ');
}

/// The words of the control "Alle N" / "Weniger", or null when it is not
/// there.
String? trayMoreWord(WidgetTester tester) {
  final more = keyed('shopping_list_tray_more');
  if (more.evaluate().isEmpty) return null;
  return paragraphTexts(tester, more).join(' ');
}

/// Whether the tile [name] of the tray carries the frame that OK takes.
bool trayTileIsFramed(String name) => find
    .descendant(
      of: trayTile(name),
      matching: keyed('shopping_list_tray_marked'),
    )
    .evaluate()
    .isNotEmpty;

/// The check over the favorite [name].
Finder trayCheck(String name) => keyed('shopping_list_tray_check_$name');

/// The text in the input of the tray.
String trayInputText(WidgetTester tester) =>
    tester
        .widget<TextField>(keyed('shopping_list_tray_input'))
        .controller
        ?.text ??
    '';

/// Whether the input of the tray has the focus.
bool trayInputHasFocus(WidgetTester tester) {
  final editable = tester.widget<EditableText>(
    find.descendant(
      of: keyed('shopping_list_tray_input'),
      matching: find.byType(EditableText),
      matchRoot: true,
    ),
  );
  return editable.focusNode.hasFocus;
}

/// The top edge of the tray.
double trayTop(WidgetTester tester) {
  expect(keyed('shopping_list_tray'), findsOneWidget, reason: 'the tray');
  return tester.getTopLeft(keyed('shopping_list_tray')).dy;
}

/// The height of the tray.
double trayHeight(WidgetTester tester) {
  expect(keyed('shopping_list_tray'), findsOneWidget, reason: 'the tray');
  return tester.getSize(keyed('shopping_list_tray')).height;
}

// ----------------------------------------------------------- the tiles area

double _trayScrollOffset(WidgetTester tester) {
  final scrollable = find.descendant(
    of: keyed('shopping_list_tray_tiles'),
    matching: find.byType(Scrollable),
  );
  if (scrollable.evaluate().isEmpty) return 0;
  return tester.state<ScrollableState>(scrollable.first).position.pixels;
}

/// Every tile of the tray, in reading order, also those below the fold: the
/// tray is scrolled to its end and back, and what it builds on the way is
/// collected. A name stands once.
Future<List<String>> collectTrayNames(WidgetTester tester) async {
  final firstSeen = <String, (int, double)>{};
  void collect() {
    final offset = _trayScrollOffset(tester);
    final found = find.descendant(
      of: keyed('shopping_list_tray_tiles'),
      matching: find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('shopping_list_tray_tile_');
      }),
    );
    for (final element in found.evaluate()) {
      final name = (element.widget.key! as ValueKey<String>).value.substring(
        'shopping_list_tray_tile_'.length,
      );
      final box = element.renderObject;
      if (box is! RenderBox || !box.attached) continue;
      final at = box.localToGlobal(Offset.zero);
      firstSeen.putIfAbsent(
        name,
        () => (((at.dy + offset) / 4).round(), at.dx),
      );
    }
  }

  if (keyed('shopping_list_tray_tiles').evaluate().isEmpty) return const [];
  collect();
  var quiet = 0;
  for (var step = 0; step < 60 && quiet < 2; step++) {
    final before = firstSeen.length;
    await tester.drag(keyed('shopping_list_tray_tiles'), const Offset(0, -240));
    await settle(tester);
    collect();
    quiet = firstSeen.length == before ? quiet + 1 : 0;
  }
  final names = firstSeen.keys.toList()
    ..sort((a, b) {
      final byRow = firstSeen[a]!.$1.compareTo(firstSeen[b]!.$1);
      return byRow != 0 ? byRow : firstSeen[a]!.$2.compareTo(firstSeen[b]!.$2);
    });
  return names;
}

// ------------------------------------------------------------------ images

/// The address of the network image that [widget] shows, or null.
String? imageAddressOf(Widget widget) {
  if (widget is AppCachedNetworkImage) return widget.imageUrl;
  if (widget is CachedNetworkImage) return widget.imageUrl;
  if (widget is Image && widget.image is NetworkImage) {
    return (widget.image as NetworkImage).url;
  }
  return null;
}

/// Every widget on the screen that shows the image [url].
Finder imageOnScreen(String url) => find.byWidgetPredicate(
  (widget) => imageAddressOf(widget) == url,
  description: 'the image $url',
);

/// Every widget inside [of] that shows the image [url].
Finder imageIn(Finder of, String url) =>
    find.descendant(of: of, matching: imageOnScreen(url));

/// The centers of every widget that shows the image [url] right now.
List<Offset> imageCenters(WidgetTester tester, String url) => [
  for (final element in imageOnScreen(url).evaluate())
    if (element.renderObject case final RenderBox box when box.attached)
      box.localToGlobal(box.size.center(Offset.zero)),
];

/// Runs [action], then records the centers of the image [url] on [frames]
/// frames of 40 ms. [action] must not settle.
Future<List<List<Offset>>> recordImage(
  WidgetTester tester,
  String url,
  Future<void> Function() action, {
  int frames = 30,
}) async {
  await action();
  final trace = <List<Offset>>[];
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 40));
    trace.add(imageCenters(tester, url));
  }
  return trace;
}

/// Whether [point] is within [slack] of one of [places].
bool isAtOneOf(Offset point, Iterable<Offset> places, {double slack = 3}) =>
    places.any((place) => (place - point).distance <= slack);

/// Whether the tile [name] of the tray shows its picture in full color: it
/// has one, and nothing in or around the tile draws it see-through or
/// recolored (K115, K118, K119).
bool trayPictureInFullColor(WidgetTester tester, String name) {
  final tile = trayTile(name);
  final picture = find.descendant(
    of: tile,
    matching: find.byType(AppItemPicture),
  );
  expect(picture, findsOneWidget, reason: 'the picture of "$name"');
  bool fades(Widget widget) =>
      widget is ColorFiltered ||
      widget is Opacity && widget.opacity < 1 ||
      widget is FadeTransition && widget.opacity.value < 1;
  final around = find.byWidgetPredicate(fades);
  return find.descendant(of: tile, matching: around).evaluate().isEmpty &&
      find.ancestor(of: picture, matching: around).evaluate().isEmpty;
}

// ------------------------------------------------------------- the keyboard

/// Taps the input of the tray and opens the keyboard of [height] dp, as the
/// phone does.
Future<void> openTrayKeyboard(
  WidgetTester tester, {
  double height = 300,
}) async {
  await tester.showKeyboard(keyed('shopping_list_tray_input'));
  await setKeyboardInset(tester, height);
}

/// Pumps [frames] frames of 16 ms and returns the top edge of the tray on
/// each of them.
Future<List<double>> trayTopsOver(
  WidgetTester tester, {
  int frames = 30,
}) async {
  final tops = <double>[];
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    tops.add(trayTop(tester));
  }
  return tops;
}

/// Sets the keyboard to each of [heights] in turn and pumps 6 frames of 16 ms
/// after each; returns the top edge of the tray on every frame, with the
/// first value being the one before the first step.
Future<List<double>> trayTopsWhileKeyboard(
  WidgetTester tester,
  List<double> heights,
) async {
  final tops = <double>[trayTop(tester)];
  for (final height in heights) {
    tester.view.viewInsets = FakeViewPadding(bottom: height);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      tops.add(trayTop(tester));
    }
  }
  addTearDown(tester.view.resetViewInsets);
  return tops;
}

/// Makes the phone report that animations are off (reduced motion).
void turnOffAnimations(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

// ------------------------------------------------------- the app's own wiring

/// A used up pack of [name] of [brand] in the Vorrat, bought a few days ago.
InventoryItem usedUpPack(String id, String name, {String? brand}) =>
    InventoryItem.create(
      id: id,
      name: name,
      brand: brand,
      entryDate: acceptanceNow.subtract(const Duration(days: 3)),
      storeName: 'Aldi',
      quantity: 0,
    );

/// A pack of [name] that is nearly used up.
InventoryItem nearlyEmptyPack(String id, String name, {String? brand}) =>
    InventoryItem.create(
      id: id,
      name: name,
      brand: brand,
      entryDate: acceptanceNow.subtract(const Duration(days: 3)),
      storeName: 'Aldi',
      quantity: 1,
      initialAmount: 500,
      currentAmount: 50,
      amountUnit: InventoryAmountUnit.gram,
    );

/// A Vorrat that fails to load while [failing] is true.
class FlakyVorrat extends FakeInventoryItemRepository {
  new(super.items, {this.failing = false});

  bool failing;

  @override
  Future<List<InventoryItem>> readAll() async {
    if (failing) throw StateError('offline');
    return await super.readAll();
  }

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    if (failing) throw StateError('offline');
    yield* super.watchAll();
  }
}

/// Opens the shopping list the way the app shows it, with the suggestions
/// from the Vorrat [vorrat] and the entries [stored] of the list.
Future<({FakeShoppingListRepository list, AcceptanceClock clock})>
pumpAppShoppingPage(
  WidgetTester tester, {
  required FakeInventoryItemRepository vorrat,
  List<Map<String, dynamic>> stored = const [],
  double height = 844,
}) async {
  tester.view
    ..physicalSize = Size(390, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final appClock = AcceptanceClock(acceptanceNow);
  final list = FakeShoppingListRepository(
    initialItems: [for (final json in stored) ShoppingListItem.fromJson(json)],
  );
  addTearDown(list.dispose);
  final preferences = MemoryAppPreferences();
  final container = ProviderContainer(
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      shoppingListRepositoryProvider.overrideWithValue(list),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      appPreferencesProvider.overrideWithValue(preferences),
      clockProvider.overrideWithValue(appClock.call),
      ...householdMembersOverrides(memberCount: 1),
    ],
  );
  addTearDown(container.dispose);
  final app = UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const InventoryShoppingListPage(),
    ),
  );
  await tester.pumpWidget(app);
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
  return (list: list, clock: appClock);
}

/// [name] is under neither "Geht aus" nor "Zuletzt verwendet".
Future<void> expectNoTrayTile(WidgetTester tester, String name) async {
  for (final word in [TrayWord.stock, TrayWord.recent]) {
    await pickTrayWord(tester, word);
    expect(trayTile(name), findsNothing, reason: '$name under ${word.name}');
  }
}

/// [name] stands under "Geht aus" as "Leer" (K118) and under "Zuletzt
/// verwendet" (K115).
Future<void> expectUsedUpInTray(WidgetTester tester, String name) async {
  await pickTrayWord(tester, TrayWord.stock);
  expect(trayTile(name), findsOneWidget, reason: '$name under "Geht aus"');
  expect(trayLines(tester, name), contains('Leer'));
  await pickTrayWord(tester, TrayWord.recent);
  expect(trayTile(name), findsOneWidget, reason: '$name under "Zuletzt"');
}
