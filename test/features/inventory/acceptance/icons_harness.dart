import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart' show acceptanceNow;
import 'unified_look_harness.dart' as look;

export '../../../helpers/item_icon_finders.dart'
    show
        anyIconIn,
        iconIn,
        iconOnScreen,
        iconServerOverride,
        letterIn,
        withStoredIcon;
export 'unified_look_harness.dart' show food, rowOf, settle;

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// What a test looks at after the Vorrat page opened with the fake icon
/// server.
class IconVorrat {
  /// Holds the fakes.
  const new _({
    required this.vorrat,
    required this.server,
    required this.container,
  });

  /// The fake Vorrat.
  final FakeInventoryItemRepository vorrat;

  /// The fake icon server, the only server of the app.
  final FakeItemIconServer server;

  /// The providers of the app.
  final ProviderContainer container;
}

/// Opens the Vorrat page with [items] in German on a phone, with only the data
/// layer and the icon [server] faked. It is the page of `pumpVorratPage`
/// (unified look harness) with the one extra override of #967.
Future<IconVorrat> pumpVorratWithIcons(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required FakeItemIconServer server,
  List<Override> extraOverrides = const [],
}) async {
  // The picture of a food is cached on disk; the cache wants a folder.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        ),
  );
  const ratio = 3.0;
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = const Size(look.phoneWidth * ratio, 900 * ratio)
    ..padding = const FakeViewPadding(top: look.statusBarHeight * ratio)
    ..viewPadding = const FakeViewPadding(top: look.statusBarHeight * ratio);
  addTearDown(tester.view.reset);
  final vorrat = FakeInventoryItemRepository(items);
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      iconServerOverride(server),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...extraOverrides,
    ],
  )..listen(inventoryItemsControllerProvider, (_, _) {});
  addTearDown(container.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: const Scaffold(body: InventoryPage(includeHomeShellChrome: true)),
      ),
    ),
  );
  await look.settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    // The image cache schedules a 10 s clean-up when a picture loads, and a
    // fake "no answer in time" ends.
    await tester.pump(const Duration(minutes: 11));
  });
  return IconVorrat._(vorrat: vorrat, server: server, container: container);
}

/// The tile of the food [id] in the Kacheln view.
Finder tileOf(String id) => find.byKey(ValueKey('inventory_entry_tile_$id'));

/// Switches the Vorrat between rows and tiles.
Future<void> switchViewMode(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('inventory_list_view_mode_button')));
  await look.settle(tester);
}

/// Waits until [finder] finds something, at most the bound of `pumpUntil`.
Future<void> untilShown(WidgetTester tester, Finder finder) async {
  final seen = await pumpUntil(tester, () => finder.evaluate().isNotEmpty);
  expect(seen, isTrue, reason: 'the answer of the server brings the icon');
}

/// Expects [scope] to show the letter [letter] and no drawn icon.
void expectLetterOnly(Finder scope, String letter) {
  expect(letterIn(scope, letter), findsOneWidget, reason: 'the letter');
  expect(anyIconIn(scope), findsNothing, reason: 'no drawn icon');
}

/// Expects [scope] to show the drawn icon [icon] and no letter.
void expectIconOnly(Finder scope, String icon) {
  expect(iconIn(scope, icon), findsOneWidget, reason: 'the icon "$icon"');
  expect(
    find.descendant(of: scope, matching: find.byType(AppImagePlaceholder)),
    findsNothing,
    reason: 'no letter next to the icon',
  );
}
