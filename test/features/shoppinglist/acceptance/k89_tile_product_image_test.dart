import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../inventory/acceptance/acceptance_harness.dart' as vorrat_app;
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

// Source: K89, K91, K92, K93 and K94 in lib/features/shoppinglist/CRITERIA.md
// (issue #1029, variant A, user decisions 2026-12-16; changed 2026-12-22
// (#1068): without an image the tile shows the stand-in, and the tray in
// place of "Vorschläge"). K90 is tested with the rows "Im Laden" (K107).
//
// Every test drives the real pages: the Vorrat item page (its action and the
// question "Vorrat ist bald leer, auf Einkaufsliste setzen?", from the
// inventory acceptance harness) and InventoryShoppingListPage (the list page
// with the tray, fed from the Vorrat and the plans). Only the repositories
// are faked, with real asynchronous streams. "The image" is any image widget
// whose address is the Vorrat item's URL. "The stand-in" is shown by the
// absence of any image with an address; the letter is asserted only for a
// name without an icon ("Zaubertrank", K94).
//
// Not testable here: "an image that fails to load" (network images never load
// in widget tests; phone / integration run). Left out: the lines "Not
// decided" of K89, and "an entry without an image takes the image when the
// same item is put on again" (unit level, coordinator 2026-12-16).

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

/// Any image widget with a network address inside [of].
Finder _imageIn(Finder of, {String? url}) => find.descendant(
  of: of,
  matching: find.byWidgetPredicate((widget) {
    final address = _addressOf(widget);
    return address != null && (url == null || address == url);
  }, description: 'an image ${url ?? 'with an address'}'),
);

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

const _milk = 'Vollmilch';
const _brand = 'Weihenstephan';

/// A pack the Vorrat item page can eat from.
InventoryItem _eatable({String? imageUrl, int grams = 500}) => vorrat_app
    .pack('milk', grams, name: _milk)
    .copyWith(brand: _brand, imageUrl: imageUrl);

typedef _Repos = ({
  FakeInventoryItemRepository stock,
  FakeShoppingListRepository list,
});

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

Future<_Repos> _putOnListByQuestion(
  WidgetTester tester, {
  required InventoryItem item,
}) async {
  final app = await vorrat_app.pumpVorrat(
    tester,
    items: [item],
    openItemId: item.id,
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
  final container = ProviderContainer(
    overrides: [
      // The fake server is the only server; it answers "nothing fits".
      iconServerOverride(FakeItemIconServer()),
      inventoryItemRepositoryProvider.overrideWithValue(repos.stock),
      shoppingListRepositoryProvider.overrideWithValue(repos.list),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(plans: plans),
      ),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...householdMembersOverrides(memberCount: 1),
    ],
  );
  addTearDown(container.dispose);
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Leaves the pages of an earlier flow (a route on its navigator).
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: const InventoryShoppingListPage(),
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

/// The tile of the open entry [name], which must be stored once.
Future<Finder> _tileOfStored(
  WidgetTester tester,
  _Repos repos,
  String name,
) async {
  final stored = [
    for (final item in await repos.list.readAll())
      if (item.isOpen && item.name == name) item,
  ];
  expect(stored, hasLength(1), reason: 'one open entry "$name" is stored');
  expect(homeTile(name), findsOneWidget, reason: 'the entry has its tile');
  return homeTile(name);
}

/// The fake icon server, which answers "nothing fits", as the only server.
List<Override> _noIcons() => [iconServerOverride(FakeItemIconServer())];

Finder _placeholderIn(Finder tile) =>
    find.descendant(of: tile, matching: find.byType(AppImagePlaceholder));

void _expectImage(Finder tile, String url) {
  expect(tile, findsOneWidget, reason: 'the entry has its tile');
  // An app image wraps a cached network image, so one image can match twice.
  expect(_imageIn(tile, url: url), findsWidgets, reason: 'the image shows');
  expect(
    _placeholderIn(tile),
    findsNothing,
    reason: 'the stand-in shows only when there is no image',
  );
  expect(
    anyIconIn(tile),
    findsNothing,
    reason: 'no drawn icon in place of an image (G1)',
  );
}

/// The tile shows no image and the stand-in of G1: a drawn icon, else the
/// letter. Which of the two depends on what the household knows, so a test
/// of the letter names a food without an icon (K94, "Zaubertrank").
void _expectStandIn(Finder tile) {
  expect(tile, findsOneWidget, reason: 'the entry has its tile');
  expect(_imageIn(tile), findsNothing, reason: 'no image on the tile');
  expect(
    anyIconIn(tile).evaluate().isNotEmpty ||
        _placeholderIn(tile).evaluate().isNotEmpty,
    isTrue,
    reason: 'the stand-in (a drawn icon or the letter) shows',
  );
}

/// Taps the tile [name] of the tray under the word [word].
Future<void> _putOnFromTray(
  WidgetTester tester,
  TrayWord word,
  String name,
) async {
  await pickTrayWord(tester, word);
  expect(trayTile(name), findsWidgets, reason: 'a tile "$name" in the tray');
  await tapAndSettle(tester, trayTile(name).first);
}

CalorieEntry _milkPlan() => CalorieEntry.create(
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

void main() {
  setUpAll(loadAppFonts);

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

    testWidgets('K89: from the tile under "Geht aus": the image of the item '
        'the tile comes from', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [
          _vorratItem('v1', _milk, brand: _brand, imageUrl: _url, quantity: 0),
        ],
      );

      await _putOnFromTray(tester, TrayWord.stock, _milk);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: from the typed hit "Vollmilch" that comes from the '
        'item: that image', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [
          _vorratItem('v1', _milk, brand: _brand, imageUrl: _url, quantity: 0),
        ],
      );
      await typeInTray(tester, 'Vollm');
      expect(trayTile(_milk), findsWidgets, reason: 'the hit "Vollmilch"');

      await tapAndSettle(tester, trayTile(_milk).first);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });

    testWidgets('K89: the plan need "Vollmilch" under "Geht aus": the image '
        'of the item the plan uses', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_eatable(imageUrl: _url, grams: 100)],
        plans: [_milkPlan()],
      );

      await _putOnFromTray(tester, TrayWord.stock, _milk);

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

    testWidgets('K89: the item had no image: the stand-in, then the image '
        'once the item got one', (tester) async {
      final repos = await _putOnListByAction(tester, item: _eatable());
      await _openList(tester, repos);
      _expectStandIn(await _tileOfStored(tester, repos, _milk));

      await repos.stock.replaceItems([
        for (final item in repos.stock.items) item.copyWith(imageUrl: _url),
      ]);
      await settle(tester);

      _expectImage(await _tileOfStored(tester, repos, _milk), _url);
    });
  });

  group('K89: an entry that never came from a Vorrat item', () {
    testWidgets('K89: typed by hand "Vollmilch" by Weihenstephan, the Vorrat '
        'holds that item with an image: the stand-in', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, brand: _brand, imageUrl: _url)],
        onTheList: [entry(_milk, brand: _brand)],
      );

      _expectStandIn(await _tileOfStored(tester, repos, _milk));
    });

    testWidgets('K89: typed by hand "Vollmilch", the Vorrat holds a '
        'same-named item with an image and the icon `milch`: the icon, never '
        'the image', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [
          withStoredIcon(
            _vorratItem('v1', _milk, brand: _brand, imageUrl: _url),
            'milch',
          ),
        ],
        onTheList: [entry(_milk, brand: _brand)],
      );

      final tile = await _tileOfStored(tester, repos, _milk);
      expect(_imageIn(tile), findsNothing, reason: 'never that image (K89)');
      expect(
        iconIn(tile, 'milch'),
        findsOneWidget,
        reason: 'the icon of the same-named item (G1, step 3)',
      );
    });

    testWidgets('K89: typed in the tray "Bananen", the Vorrat holds a '
        'Vollmilch with an image: the stand-in', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, imageUrl: _url)],
      );

      await addInTray(tester, 'Bananen');

      _expectStandIn(await _tileOfStored(tester, repos, 'Bananen'));
    });

    testWidgets('K89: typed "Bananen", nothing named Bananen in the Vorrat: '
        'the stand-in', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, brand: _brand, imageUrl: _url)],
        onTheList: [entry('Bananen')],
      );

      _expectStandIn(await _tileOfStored(tester, repos, 'Bananen'));
    });
  });

  group('K89: two Vorrat items of one food, stocked on different days', () {
    testWidgets('K89: the entry from "Geht aus" is tied to the item stocked '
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

      await _putOnFromTray(tester, TrayWord.stock, _milk);

      final tile = await _tileOfStored(tester, repos, _milk);
      _expectImage(tile, _newUrl);
      expect(
        _imageIn(tile, url: _url),
        findsNothing,
        reason: 'the photo of the older item does not show',
      );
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

    testWidgets('K91: no image: the stand-in', (tester) async {
      final repos = await _putOnListByAction(tester, item: _eatable());
      await _openList(tester, repos);

      _expectStandIn(await _tileOfStored(tester, repos, _milk));
    });
  });

  group('K92: typed text that the tray turns into a Vorrat hit', () {
    testWidgets('K92: "Zwiebel" typed, hit "Zwiebeln" with an image: the '
        'entry shows that image', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', 'Zwiebeln', imageUrl: _url, quantity: 0)],
      );

      await addInTray(tester, 'Zwiebel');

      _expectImage(await _tileOfStored(tester, repos, 'Zwiebeln'), _url);
    });

    testWidgets('K92: "Zwiebel" typed, the Vorrat holds no Zwiebeln: the '
        'stand-in', (tester) async {
      final repos = await _openListWith(
        tester,
        items: [_vorratItem('v1', _milk, imageUrl: _url, quantity: 0)],
      );

      await addInTray(tester, 'Zwiebel');

      // The tray may turn the text into its own name ("Zwiebeln"), so the
      // one stored entry is looked at, whatever its name.
      final stored = await repos.list.readAll();
      expect(stored, hasLength(1), reason: 'the typed text is on the list');
      _expectStandIn(homeTile(stored.single.name));
    });
  });

  group('K93: an entry with an image keeps its link', () {
    testWidgets('K93: item B is put on again and the count rises: the entry '
        'stays tied to item A and shows photo A', (tester) async {
      final app = await pumpListPage(
        tester,
        overrides: _noIcons(),
        stored: [
          storedEntry(
            _milk,
            brand: _brand,
            stockItemId: 'a',
            imageUrl: _url,
            addedAt: past(1),
          ),
        ],
      );
      _expectImage(homeTile(_milk), _url);

      await app.container
          .read(shoppingListNamesServiceProvider)
          .add(_milk, brand: _brand, stock: (itemId: 'b', imageUrl: _newUrl));
      await settle(tester);

      final stored = await app.storedNamed(_milk);
      expect(stored!.quantity, 2, reason: 'the count rises');
      expect(stored.stock?.itemId, 'a', reason: 'still tied to item A');
      _expectImage(homeTile(_milk), _url);
      expect(_imageIn(homeTile(_milk), url: _newUrl), findsNothing);
    });
  });

  group('K94: the details sheet shows the image of the tile', () {
    testWidgets('K94: the tile shows an image: the sheet shows the same '
        'image', (tester) async {
      await pumpListPage(
        tester,
        overrides: _noIcons(),
        stored: [storedEntry(_milk, stockItemId: 'a', imageUrl: _url)],
      );
      _expectImage(homeTile(_milk), _url);

      await openEntrySheet(tester, _milk);

      expect(
        _imageIn(openSheet, url: _url),
        findsWidgets,
        reason: 'the sheet shows the image of the tile',
      );
      expect(
        _placeholderIn(openSheet),
        findsNothing,
        reason: 'no letter next to the image',
      );
      expect(
        anyIconIn(openSheet),
        findsNothing,
        reason: 'no drawn icon next to the image',
      );
    });

    testWidgets('K94: the tile shows its stand-in: the sheet shows the '
        'stand-in', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry(_milk)],
        overrides: _noIcons(),
      );
      _expectStandIn(homeTile(_milk));

      await openEntrySheet(tester, _milk);

      expect(_imageIn(openSheet), findsNothing);
      expect(
        anyIconIn(openSheet).evaluate().isNotEmpty ||
            _placeholderIn(openSheet).evaluate().isNotEmpty,
        isTrue,
        reason: 'the sheet shows the same stand-in as the tile',
      );
    });

    testWidgets('K94: "Zaubertrank", no icon: the letter "Z" on the tile and '
        'in the sheet', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Zaubertrank')],
        overrides: _noIcons(),
      );
      expect(paragraphTexts(tester, homeTile('Zaubertrank')), contains('Z'));

      await openEntrySheet(tester, 'Zaubertrank');

      expect(paragraphTexts(tester, openSheet), contains('Z'));
      expect(anyIconIn(openSheet), findsNothing);
      expect(_imageIn(openSheet), findsNothing);
    });
  });
}
