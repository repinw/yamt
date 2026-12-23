import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_import_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

export '../../../helpers/item_icon_finders.dart'
    show anyIconIn, iconIn, letterIn, withStoredIcon;

// The harness of the drawn icons (#967) on the shopping list page. It lives
// beside the older harness and leaves that one alone: only this file names
// the contract of #967 (`itemIconHttpClientProvider`, `ItemIcon`,
// `ShoppingListItem.icon`, `AppItemPicture.iconKey`).
//
// "The app starts again" is `restartShopping`: the container goes, a new one
// opens over the same fake repositories, the same preferences and the same
// fake server. What the app keeps on the device itself (the delivered
// drawings) is not part of the contract, so no test relies on it surviving
// a restart.

/// The icon [name] as stored at an item, asked in generation [generation].
/// A null [name] is "asked, nothing fits".
ItemIcon storedIcon(String? name, {int generation = 1}) =>
    ItemIcon(name: name, generation: generation);

/// An entry as it is stored, with [icon] if given.
ShoppingListItem iconEntry(
  String name, {
  String? id,
  String? brand,
  String? note,
  int quantity = 1,
  bool isDone = false,
  bool isFavorite = false,
  bool isArchived = false,
  ItemIcon? icon,
  ShoppingStockLink? stock,
}) => ShoppingListItem(
  id: id ?? name,
  name: name,
  brand: brand,
  note: note,
  normalizedName: name.toLowerCase(),
  normalizedBrand: (brand ?? '').toLowerCase(),
  quantity: quantity,
  estimatedUnitPrice: 0,
  isDone: isDone,
  isFavorite: isFavorite,
  isArchived: isArchived,
  icon: icon,
  stock: stock,
);

/// A Vorrat item without a picture that the household holds, with the
/// stored icon [icon] (its name; null for "nothing fits") if [stored].
InventoryItem vorratItem(
  String name, {
  String? icon,
  bool stored = false,
  String? imageUrl,
}) {
  final item = InventoryItem.create(
    id: 'vorrat-$name',
    name: name,
    entryDate: DateTime.utc(2026, 11),
    storeName: 'Aldi',
    quantity: 1,
    imageUrl: imageUrl,
  );
  return stored || icon != null ? withStoredIcon(item, icon) : item;
}

/// The things that outlive an app start.
class IconShopping {
  /// Holds the fakes of the household.
  new _({
    required this.repository,
    required this.vorrat,
    required this.preferences,
    required this.server,
    required this.aiAnswer,
    required this.members,
  });

  /// The fake shopping list.
  final FakeShoppingListRepository repository;

  /// The fake Vorrat of the household.
  final FakeInventoryItemRepository vorrat;

  /// The preferences of the phone.
  final MemoryAppPreferences preferences;

  /// The fake icon server.
  final FakeItemIconServer server;

  /// What the list import template answers, if a test imports.
  final String? aiAnswer;

  /// How many members the household has.
  final int members;

  /// The container of the app that runs now.
  late ProviderContainer container;

  /// What is stored on the list now.
  Future<List<ShoppingListItem>> stored() => repository.readAll();

  /// What is stored for the entry called [name], or null.
  Future<ShoppingListItem?> storedNamed(String name) async {
    final all = await stored();
    return all.where((item) => item.name == name).firstOrNull;
  }
}

/// Opens the shopping list page in German, with [items] on the list and
/// [vorratItems] in the Vorrat of the household, and the fake [server] as the
/// only icon server.
Future<IconShopping> pumpShoppingWithIcons(
  WidgetTester tester, {
  required FakeItemIconServer server,
  List<ShoppingListItem> items = const [],
  List<InventoryItem> vorratItems = const [],
  AsyncValue<List<ShoppingSuggestion>> suggestions = const AsyncData([]),
  String? aiAnswer,
  int members = 1,
}) async {
  // The page "Zuhause" / "Im Laden" with its tray, on a phone 390 dp wide.
  _usePhone(tester);
  final world = IconShopping._(
    repository: FakeShoppingListRepository(initialItems: items),
    vorrat: FakeInventoryItemRepository(vorratItems),
    preferences: MemoryAppPreferences(),
    server: server,
    aiAnswer: aiAnswer,
    members: members,
  );
  addTearDown(world.repository.dispose);
  await _open(tester, world, suggestions: suggestions);
  addTearDown(() => world.container.dispose());
  return world;
}

/// A phone 390 by 844 dp, as the tests of the new page use it (K103).
void _usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The app is started again: a new container over the same data.
Future<void> restartShopping(
  WidgetTester tester,
  IconShopping world, {
  AsyncValue<List<ShoppingSuggestion>> suggestions = const AsyncData([]),
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  world.container.dispose();
  await _open(tester, world, suggestions: suggestions);
}

Future<void> _open(
  WidgetTester tester,
  IconShopping world, {
  required AsyncValue<List<ShoppingSuggestion>> suggestions,
}) async {
  final container = ProviderContainer(
    overrides: [
      iconServerOverride(world.server),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      shoppingListRepositoryProvider.overrideWithValue(world.repository),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(
        ShoppingShelfChoiceRepository(firestore: null, householdCipher: null),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(world.vorrat),
      appPreferencesProvider.overrideWithValue(world.preferences),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...householdMembersOverrides(memberCount: world.members),
      if (world.aiAnswer case final answer?)
        shoppingListImportRepositoryProvider.overrideWithValue(
          ShoppingListImportRepository(templateClient: (_) async => answer),
        ),
    ],
    // The app keeps the Vorrat warm.
  )..listen(inventoryItemsControllerProvider, (_, _) {});
  world.container = container;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: ShoppingListPage(suggestions: suggestions),
      ),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    // Lets a pending "no answer in time" of the fake server end.
    await tester.pump(const Duration(minutes: 11));
  });
}

/// Expects [scope] to show the drawn icon [icon] and no letter.
void expectIcon(Finder scope, String icon, {String? reason}) {
  expect(
    iconIn(scope, icon),
    findsOneWidget,
    reason: reason ?? 'the drawn icon "$icon" shows',
  );
  expect(
    find.descendant(of: scope, matching: find.byType(AppImagePlaceholder)),
    findsNothing,
    reason: 'no letter next to the drawn icon "$icon"',
  );
}

/// Expects [scope] to show the letter [letter] and no drawn icon.
void expectLetter(Finder scope, String letter, {String? reason}) {
  expect(
    letterIn(scope, letter),
    findsOneWidget,
    reason: reason ?? 'the letter "$letter" shows',
  );
  expect(
    anyIconIn(scope),
    findsNothing,
    reason: 'no drawn icon next to the letter "$letter"',
  );
}

/// Expects that no message shows: no snack bar, no banner, no dialog, and no
/// spinner inside the tiles.
void expectNoMessage() {
  expect(find.byType(SnackBar), findsNothing);
  expect(find.byType(MaterialBanner), findsNothing);
  expect(find.byType(Dialog), findsNothing);
  expect(find.byType(CircularProgressIndicator), findsNothing);
}
