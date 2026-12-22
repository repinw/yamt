import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../inventory/acceptance/acceptance_harness.dart' as vorrat_app;
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

// Source: K89 in lib/features/shoppinglist/CRITERIA.md (issue #1029, variant
// A, user decision 2026-12-16): an entry put on the list from a Vorrat item
// keeps that item's image and shows it in place of the letter (K7 changed
// 2026-12-22, #967: no icon of the shelf any more). It follows
// the item's current image, also when the item is used up, and keeps the last
// image when the item is deleted. A typed entry gets no image and the tile
// does not look in the Vorrat by name.
//
// Every test drives the real pages: the Vorrat item page (its action and the
// question "Vorrat ist bald leer, auf Einkaufsliste setzen?", from the
// inventory acceptance harness) and InventoryShoppingListPage (Vorschläge,
// the add line). Only the repositories are faked, with real asynchronous
// streams. No test names a widget of the tile: "the image" is any image
// widget whose address is the Vorrat item's URL, and "the letter" is the
// placeholder with the initial (no server answers in these tests).
//
// Not testable here: "an image that fails to load". Network images never
// load in widget tests, so a failing load cannot be told from one that is
// still loading. That row goes to the phone / integration run.
//
// Left out: the line "Not decided" about several Vorrat items with the same
// name and brand (the user has not answered it).

const _url = 'https://images.example.test/vollmilch.jpg';
const _newUrl = 'https://images.example.test/vollmilch-new.jpg';

const _openItemKey = Key('inventory_acceptance_open_item');
const _shoppingActionKey = Key('eat_item_action_shopping_list');

/// The address an image widget loads, or null if [widget] is no image.
String? _addressOf(Widget widget) {
  if (widget is AppCachedNetworkImage) return widget.imageUrl;
  if (widget is CachedNetworkImage) return widget.imageUrl;
  if (widget is Image) {
    final provider = widget.image;
    if (provider is NetworkImage) return provider.url;
    if (provider is CachedNetworkImageProvider) return provider.url;
  }
  return null;
}

/// Any image widget with a network address inside [tile].
Finder _imageIn(Finder tile, {String? url}) => find.descendant(
  of: tile,
  matching: find.byWidgetPredicate((widget) {
    final address = _addressOf(widget);
    return address != null && (url == null || address == url);
  }, description: 'an image ${url ?? 'with an address'}'),
);

/// The letter placeholder of the picture inside [tile].
Finder _placeholderIn(Finder tile) =>
    find.descendant(of: tile, matching: find.byType(AppImagePlaceholder));

/// A pack of [name] of [brand] in the Vorrat, with [imageUrl] if given.
InventoryItem _vorratItem(
  String id,
  String name, {
  String? brand,
  String? imageUrl,
  int quantity = 1,
  int daysAgo = 3,
}) => InventoryItem.create(
  id: id,
  name: name,
  brand: brand,
  imageUrl: imageUrl,
  // The suggestions of the Vorrat count from the real now.
  entryDate: DateTime.now().subtract(Duration(days: daysAgo)),
  storeName: 'Aldi',
  quantity: quantity,
);

/// A pack the Vorrat item page can eat from.
InventoryItem _eatable({String? imageUrl, int grams = 500}) => vorrat_app
    .pack('milk', grams, name: _milk)
    .copyWith(brand: _brand, imageUrl: imageUrl);

const _milk = 'Vollmilch';
const _brand = 'Weihenstephan';

/// The repositories the list page reads, shared with the Vorrat item page.
typedef _Repos = ({
  FakeInventoryItemRepository stock,
  FakeShoppingListRepository list,
});

/// Opens the Vorrat item "milk" and taps its action to put it on the
/// shopping list.
Future<_Repos> _putOnListByAction(
  WidgetTester tester, {
  required InventoryItem item,
}) async {
  final app = await vorrat_app.pumpVorrat(
    tester,
    items: [item],
    openItemId: item.id,
  );
  await tester.tap(find.byKey(_openItemKey));
  await vorrat_app.settle(tester);
  final action = find.byKey(_shoppingActionKey);
  expect(action, findsOneWidget, reason: 'the item page offers the action');
  await tester.ensureVisible(action);
  await tester.tap(action);
  await vorrat_app.settle(tester);
  return (stock: app.vorrat, list: app.shopping);
}

/// Eats 200 g of the item and answers the question "Vorrat ist bald leer,
/// auf Einkaufsliste setzen?" with "Auf die Liste".
Future<_Repos> _putOnListByQuestion(
  WidgetTester tester, {
  required InventoryItem item,
  List<ShoppingListItem> onTheList = const [],
}) async {
  final app = await vorrat_app.pumpVorrat(
    tester,
    items: [item],
    openItemId: item.id,
    shoppingItems: onTheList,
  );
  await vorrat_app.eatGrams(tester, 200);
  expect(vorrat_app.lowStockQuestion, findsOneWidget);
  await tester.tap(vorrat_app.onTheListButton);
  await vorrat_app.settle(tester);
  return (stock: app.vorrat, list: app.shopping);
}

/// Opens the page of the shopping list on the given repositories.
Future<void> _openList(
  WidgetTester tester,
  _Repos repos, {
  List<CalorieEntry> plans = const [],
}) async {
  useTallScreen(tester);
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(shelves.dispose);
  final container = ProviderContainer(
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(repos.stock),
      shoppingListRepositoryProvider.overrideWithValue(repos.list),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(plans: plans),
      ),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...householdMembersOverrides(memberCount: 1),
    ],
  );
  addTearDown(container.dispose);
  // Leaves the pages of an earlier flow (a route on its navigator).
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: InventoryShoppingListPage(),
      ),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    // Lets the pending image loads of the cache finish.
    await tester.pump(const Duration(seconds: 11));
  });
}

/// A list page on a Vorrat with [items] and the list [onTheList].
Future<_Repos> _openListWith(
  WidgetTester tester, {
  List<InventoryItem> items = const [],
  List<ShoppingListItem> onTheList = const [],
  List<CalorieEntry> plans = const [],
}) async {
  final repos = (
    stock: FakeInventoryItemRepository(items),
    list: FakeShoppingListRepository(initialItems: onTheList),
  );
  addTearDown(repos.list.dispose);
  await _openList(tester, repos, plans: plans);
  return repos;
}

/// Opens the tab whose label starts with [prefix].
Future<void> _openTabStarting(WidgetTester tester, String prefix) async {
  final tab = find
      .byWidgetPredicate(
        (widget) => widget is Text && (widget.data ?? '').startsWith(prefix),
        description: 'a tab "$prefix …"',
      )
      .hitTestable();
  expect(tab, findsOneWidget, reason: 'the tab "$prefix" is there');
  await tapAndSettle(tester, tab);
}

/// What is stored once the save of an add has landed: pumps until the list
/// is not empty (at most 5 s), instead of trusting a fixed number of pumps.
Future<List<ShoppingListItem>> _storedOnceSaved(
  WidgetTester tester,
  _Repos repos,
) async {
  var stored = await repos.list.readAll();
  for (var i = 0; i < 50 && stored.isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    stored = await repos.list.readAll();
  }
  return stored;
}

/// The tile of the one open entry [name] that is stored.
Future<Finder> _tileOfStored(
  WidgetTester tester,
  _Repos repos,
  String name,
) async {
  final stored = [
    for (final item in await _storedOnceSaved(tester, repos))
      if (item.isOpen && item.name == name) item,
  ];
  expect(stored, hasLength(1), reason: 'one open entry "$name" is stored');
  // The tile is keyed by the name of the entry.
  return tileOf(stored.single.name);
}

void _expectImage(Finder tile, String url) {
  expect(tile, findsOneWidget, reason: 'the entry has its tile');
  // An app image wraps a cached network image, so one image can match twice.
  expect(_imageIn(tile, url: url), findsWidgets, reason: 'the image shows');
  expect(
    _placeholderIn(tile),
    findsNothing,
    reason: 'the letter shows only when there is no image',
  );
  expect(
    anyIconIn(tile),
    findsNothing,
    reason: 'no drawn icon in place of an image',
  );
}

/// The tile shows the letter of [name] (K7, changed 2026-12-22: no icon of
/// its shelf; no server answers here, so no drawn icon either).
void _expectLetter(Finder tile, String name) {
  expect(tile, findsOneWidget, reason: 'the entry has its tile');
  expect(
    letterIn(tile, name.substring(0, 1).toUpperCase()),
    findsOneWidget,
    reason: 'the first letter of "$name" shows',
  );
  expect(anyIconIn(tile), findsNothing, reason: 'no drawn icon');
  expect(
    find.descendant(of: tile, matching: find.byType(Icon)),
    findsNothing,
    reason: 'no sign of its shelf',
  );
  expect(_imageIn(tile), findsNothing, reason: 'no image on the tile');
}

void main() {
  group('K89: how the entry came onto the list', () {
    testWidgets('K89: by the action of the Vorrat item: that image', (
      tester,
    ) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await _openList(tester, repos);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: by "Auf die Liste" in the question "Vorrat ist bald '
        'leer": that image', (tester) async {
      final repos = await _putOnListByQuestion(
        tester,
        item: _eatable(imageUrl: _url, grams: 325),
      );
      await _openList(tester, repos);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: from the tile in Vorschläge (tap): the image of the '
        'item the suggestion comes from', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [
          _vorratItem('v1', _milk, brand: _brand, imageUrl: _url, quantity: 0),
        ],
      );
      await _openTabStarting(tester, 'Vorschläge');

      await tapAndSettle(tester, find.text(_milk).hitTestable().first);
      await _openTabStarting(tester, 'Liste');

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: from the hit "Im Vorrat aufgebraucht" in the add line: '
        'the image of the item the hit comes from', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [
          _vorratItem('v1', _milk, brand: _brand, imageUrl: _url, quantity: 0),
        ],
      );
      await openAddLine(tester);
      await typeInAddField(tester, 'Vollm');
      expect(
        find.descendant(
          of: addLine,
          matching: find.textContaining('Im Vorrat aufgebraucht'),
        ),
        findsOneWidget,
      );

      await tapAndSettle(tester, addLineRow(_milk).first);
      await closeAddLine(tester);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: from "Für deinen Plan": the image of the item the plan '
        'uses', (tester) async {
      final plan = CalorieEntry.create(
        id: 'plan-1',
        userId: 'user-1',
        name: _milk,
        brand: _brand,
        mealType: MealType.dinner,
        consumedAmount: 300,
        consumedUnit: ConsumedUnit.grams,
        per100Kcal: 67,
        per100Protein: 12,
        per100Carbs: 4,
        per100Fat: 0.2,
        loggedAt: DateTime(2026, 11, 18, 18),
        sourceInventoryItemId: 'milk',
      );
      final repos = await _openListWith(
        tester,
        items: [_eatable(imageUrl: _url, grams: 100)],
        plans: [plan],
      );
      await _openTabStarting(tester, 'Vorschläge');
      expect(textWords('Für deinen Plan'), findsOneWidget);

      await tapAndSettle(tester, find.text(_milk).hitTestable().first);
      await _openTabStarting(tester, 'Liste');

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });
  });

  group('K89: the Vorrat item changes after the entry was put on the list', () {
    testWidgets('K89: the item is used up since: that image', (tester) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await repos.stock.replaceItems([
        for (final item in repos.stock.items) item.copyWith(quantity: 0),
      ]);
      await _openList(tester, repos);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: the item is deleted since: the last image stays', (
      tester,
    ) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await _openList(tester, repos);
      _expectImage(await _tileOfStored(tester, repos, _milk), _url);

      await repos.stock.replaceItems(const []);
      await settle(tester);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: the item is deleted before the list opens: the last '
        'image stays', (tester) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await repos.stock.replaceItems(const []);
      await _openList(tester, repos);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: the item got a new image since: the new image', (
      tester,
    ) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await _openList(tester, repos);
      _expectImage(await _tileOfStored(tester, repos, _milk), _url);

      await repos.stock.replaceItems([
        for (final item in repos.stock.items) item.copyWith(imageUrl: _newUrl),
      ]);
      await settle(tester);

      _expectImage(await _tileOfStored(tester, repos, _milk), _newUrl);
    });

    testWidgets('K89: the item had no image: the letter, then the '
        'image once the item got one', (tester) async {
      final repos = await _putOnListByAction(tester, item: _eatable());
      await _openList(tester, repos);
      _expectLetter(await _tileOfStored(tester, repos, _milk), _milk);

      await repos.stock.replaceItems([
        for (final item in repos.stock.items) item.copyWith(imageUrl: _url),
      ]);
      await settle(tester);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });
  });

  group('K89: an entry that never came from a Vorrat item', () {
    testWidgets('K89: typed by hand "Vollmilch" by Weihenstephan, the Vorrat '
        'holds that item with an image: the letter', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, brand: _brand, imageUrl: _url)],
        onTheList: [entry(_milk, brand: _brand)],
      );

      _expectLetter(await _tileOfStored(tester, repos, _milk), _milk);
    });

    testWidgets('K89: typed in the add line "Bananen", the Vorrat holds a '
        'Vollmilch with an image: the letter', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, imageUrl: _url)],
      );
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Bananen');
      await closeAddLine(tester);

      _expectLetter(await _tileOfStored(tester, repos, 'Bananen'), 'Bananen');
    });

    testWidgets('K89: typed "Bananen", nothing named Bananen in the Vorrat: '
        'the letter', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, brand: _brand, imageUrl: _url)],
        onTheList: [entry('Bananen')],
      );

      _expectLetter(await _tileOfStored(tester, repos, 'Bananen'), 'Bananen');
    });
  });

  group('K89: two Vorrat items of one food, stocked on different days', () {
    testWidgets('K89: the entry from Vorschläge is tied to the item stocked '
        'last and shows its photo', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [
          _vorratItem(
            'old',
            _milk,
            brand: _brand,
            imageUrl: _url,
            quantity: 0,
            daysAgo: 15,
          ),
          _vorratItem(
            'new',
            _milk,
            brand: _brand,
            imageUrl: _newUrl,
            quantity: 0,
            daysAgo: 6,
          ),
        ],
      );
      await _openTabStarting(tester, 'Vorschläge');

      await tapAndSettle(tester, find.text(_milk).hitTestable().first);
      await _openTabStarting(tester, 'Liste');

      final tile = await _tileOfStored(tester, repos, _milk);
      _expectImage(tile, _newUrl);
      expect(
        _imageIn(tile, url: _url),
        findsNothing,
        reason: 'the photo of the older item does not show',
      );
    });
  });

  group('K90: the check mark replaces the image', () {
    testWidgets('K90: ticking an entry with an image shows the check mark '
        'where the image was, and the image is gone', (tester) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await _openList(tester, repos);
      final tile = await _tileOfStored(tester, repos, _milk);
      _expectImage(tile, _url);

      await tester.tap(tile);
      await tester.pump(const Duration(milliseconds: 100));

      final icons = find.descendant(of: tile, matching: find.byType(Icon));
      expect(icons, findsOneWidget, reason: 'the check mark shows');
      expect(tester.widget<Icon>(icons).icon, Icons.check_rounded);
      expect(
        _imageIn(tile),
        findsNothing,
        reason: 'the image is not shown under or around the check mark',
      );
      await settle(tester);
    });
  });

  group('K91: an own photo counts like an image from the database', () {
    // The own photo of an item is a Firebase Storage address.
    const photo = 'gs://yamt-test.appspot.com/food_photos/u1/vollmilch.jpg';

    testWidgets('K91: a photo I took myself: that photo', (tester) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: photo),
      );
      await _openList(tester, repos);

      _expectImage(await _tileOfStored(tester, repos, _milk), photo);
    });

    testWidgets('K91: an image from the database: that image', (tester) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await _openList(tester, repos);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K91: no image: the letter', (tester) async {
      final repos = await _putOnListByAction(tester, item: _eatable());
      await _openList(tester, repos);

      _expectLetter(await _tileOfStored(tester, repos, _milk), _milk);
    });
  });

  group('K92: typed text that the add line turns into a Vorrat hit', () {
    testWidgets('K92: "Zwiebel" typed, hit "Zwiebeln" with an image: the '
        'entry shows that image', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', 'Zwiebeln', imageUrl: _url, quantity: 0)],
      );
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Zwiebel');
      await closeAddLine(tester);

      _expectImage(await _tileOfStored(tester, repos, 'Zwiebeln'), _url);
    });

    testWidgets('K92: "Zwiebel" typed, the Vorrat holds no Zwiebeln: the '
        'letter', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, imageUrl: _url, quantity: 0)],
      );
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Zwiebel');
      await closeAddLine(tester);

      // The add line may turn the text into its own name ("Zwiebeln"), so
      // the one stored entry is looked at, whatever its name.
      final stored = await _storedOnceSaved(tester, repos);
      expect(stored, hasLength(1), reason: 'the typed text is on the list');
      _expectLetter(tileOf(stored.single.name), stored.single.name);
    });
  });

  group('K94: the details sheet shows the image of the tile', () {
    testWidgets('K94: the tile shows an image: the sheet shows the same '
        'image and no letter', (tester) async {
      final repos = await _putOnListByAction(
        tester,
        item: _eatable(imageUrl: _url),
      );
      await _openList(tester, repos);
      final tile = await _tileOfStored(tester, repos, _milk);
      _expectImage(tile, _url);

      await longPressAndSettle(tester, tile);

      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget, reason: 'the details sheet is open');
      expect(
        _imageIn(sheet, url: _url),
        findsWidgets,
        reason: 'the sheet shows the image of the tile',
      );
      expect(
        _placeholderIn(sheet),
        findsNothing,
        reason: 'no letter next to the image',
      );
      expect(
        anyIconIn(sheet),
        findsNothing,
        reason: 'no drawn icon next to the image',
      );
    });

    testWidgets('K94: the tile shows the letter: the sheet shows the same '
        'letter', (tester) async {
      final repos = await _putOnListByAction(tester, item: _eatable());
      await _openList(tester, repos);
      final tile = await _tileOfStored(tester, repos, _milk);
      _expectLetter(tile, _milk);

      await longPressAndSettle(tester, tile);

      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget, reason: 'the details sheet is open');
      expect(letterIn(sheet, 'V'), findsOneWidget);
      expect(anyIconIn(sheet), findsNothing);
      expect(_imageIn(sheet), findsNothing);
    });
  });
}
