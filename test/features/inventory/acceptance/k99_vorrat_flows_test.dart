import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_activity_timeline/inventory_activity_event_picture.dart';
import 'package:yamt/features/product_search_hub/data/product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/models/manual_product_form_field.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_completion_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_page_route.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../../../helpers/fake_barcode_sources.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';
import 'icons_harness.dart';

// Source: K99, K98 (the sign rows) and K100 in lib/features/inventory/
// CRITERIA.md (#967), with core widgets G3, G4 and G15: where a Vorrat
// item's icon is asked for, taken along or kept. Production code does the
// copying (the completion of the product search, the swap, the delete and
// its undo, the rest question); the test starts from stored data one step
// before. The fake icon server is the only server.
//
// A barcode scan and "created by hand" end in the same completion of the
// product search hub ("In den Vorrat"), so they are driven through it; the
// camera and the scanner page are the scanner feature's ground. The receipt
// row is covered by the scanner tests (I2).

final List<Override> _stockOverrides = [
  globalBarcodeCandidateRepositoryProvider.overrideWithValue(
    FakeGlobalBarcodeCandidateRepository(),
  ),
  globalFoodItemRepositoryProvider.overrideWithValue(
    FakeGlobalFoodItemRepository(),
  ),
];

/// Puts [item] into the Vorrat the way "In den Vorrat" does, on the page
/// that shows the Vorrat.
Future<void> _putIntoVorrat(
  WidgetTester tester,
  IconVorrat app,
  InventoryItem item,
) async {
  final context = tester.element(find.byType(InventoryPage));
  await completeProductSearchHubResult(
    context: context,
    args: const ProductSearchHubRouteArgs.inventory(),
    sourceKey: 'scan',
    result: toVorratResult(item),
    container: app.container,
  );
  await settle(tester);
}

Future<InventoryItem> _storedNamed(IconVorrat app, String name) async =>
    (await app.vorrat.readAll()).firstWhere((item) => item.name == name);

void main() {
  group('K99: a new Vorrat item gets its icon', () {
    testWidgets('K99: a product "Joghurt 3,5 %" created by hand, without '
        'photo: "J", then `joghurt`; "Joghurt 3,5 %" is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Joghurt 3,5 %': 'joghurt'})
        ..hold();
      final app = await pumpVorratWithIcons(
        tester,
        items: const [],
        server: server,
        extraOverrides: _stockOverrides,
      );
      await _putIntoVorrat(tester, app, foundFood('Joghurt 3,5 %'));
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      final row = rowOf((await _storedNamed(app, 'Joghurt 3,5 %')).id);

      expectLetterOnly(row, 'J');
      server.release();
      await untilShown(tester, iconIn(row, 'joghurt'));
      expectIconOnly(row, 'joghurt');
      expect(server.askedNames, ['Joghurt 3,5 %']);
    });

    testWidgets('K99: a barcode scan of a product with a picture: the '
        'picture, nothing is sent', (tester) async {
      final server = FakeItemIconServer();
      final app = await pumpVorratWithIcons(
        tester,
        items: const [],
        server: server,
        extraOverrides: _stockOverrides,
      );
      await _putIntoVorrat(
        tester,
        app,
        foundFood('Hähnchenbrust').copyWith(
          barcode: '4006381333931',
          imageUrl: 'https://images.example.test/haehnchen.jpg',
        ),
      );
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
      final row = rowOf((await _storedNamed(app, 'Hähnchenbrust')).id);
      expect(anyIconIn(row), findsNothing);
    });

    testWidgets('K99: a barcode scan of "Hähnchenbrust" without a picture: '
        '"H", then `haehnchen`; "Hähnchenbrust" is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Hähnchenbrust': 'haehnchen'})
        ..hold();
      final app = await pumpVorratWithIcons(
        tester,
        items: const [],
        server: server,
        extraOverrides: _stockOverrides,
      );
      await _putIntoVorrat(
        tester,
        app,
        foundFood('Hähnchenbrust').copyWith(barcode: '4006381333931'),
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      final row = rowOf((await _storedNamed(app, 'Hähnchenbrust')).id);

      expectLetterOnly(row, 'H');
      server.release();
      await untilShown(tester, iconIn(row, 'haehnchen'));
      expect(server.askedNames, ['Hähnchenbrust']);
    });

    testWidgets('K99: a deleted "Joghurt 3,5 %" with `joghurt` brought back '
        'by "Rückgängig": `joghurt`, nothing is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Joghurt 3,5 %': 'ei'});
      final item = withStoredIcon(food('j1', 'Joghurt 3,5 %'), 'joghurt');
      final app = await pumpVorratWithIcons(
        tester,
        items: [item],
        server: server,
      );
      final controller = app.container.read(
        inventoryItemsControllerProvider.notifier,
      );

      expect(await controller.deleteItem('j1'), isTrue);
      await settle(tester);
      expect(rowOf('j1'), findsNothing, reason: 'the item is gone');
      await controller.undoLastDeletedItem();
      await settle(tester);

      expectIconOnly(rowOf('j1'), 'joghurt');
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);
    });

    testWidgets('K99: "Produkt wechseln" from "Joghurt 3,5 %" to '
        '"Hähnchenbrust" without a picture: "H", then `haehnchen`; only '
        '"Hähnchenbrust" is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Hähnchenbrust': 'haehnchen'})
        ..hold();
      final item = withStoredIcon(food('j1', 'Joghurt 3,5 %'), 'joghurt');
      final app = await pumpVorratWithIcons(
        tester,
        items: [item],
        server: server,
      );
      await app.container
          .read(inventoryItemsControllerProvider.notifier)
          .swapItemCandidate(
            itemId: 'j1',
            resolvedProduct: GlobalFoodItem.create(
              id: 'cat-1',
              name: 'Hähnchenbrust',
              storeName: 'Aldi',
              now: DateTime(2026, 12),
            ),
            sharing: FoodSharing.forNewItem(
              staysPrivate: true,
              requiresGlobalPersistence: false,
              picksCatalogProduct: false,
              picksExternalProduct: false,
              hasBarcode: false,
            ),
          );
      await settle(tester);
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);

      expectLetterOnly(rowOf('j1'), 'H');
      server.release();
      await untilShown(tester, iconIn(rowOf('j1'), 'haehnchen'));
      expect(server.askedNames, ['Hähnchenbrust']);
    });

    testWidgets('K99: the rest of "Skyr" with `joghurt` put back after '
        'eating (rest question): the rest keeps `joghurt`', (tester) async {
      final server = FakeItemIconServer(answers: {'Skyr': 'ei'});
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: [iconServerOverride(server)],
      );
      final skyr = withStoredIcon(
        foundFood('Skyr')
            .copyWith(weight: '450 g', initialAmount: 450, currentAmount: 450),
        'joghurt',
      );

      await startEatingStraightIntoDiary(tester, eatNowResult(skyr, 150));
      await tester.tap(find.text('In den Vorrat'));
      await settleDirectEat(tester);

      final rest = (await app.vorrat.readAll()).where((i) => i.name == 'Skyr');
      expect(rest, hasLength(1), reason: 'the rest is in the Vorrat');
      expect(rest.single.currentAmount, 300);
      expect(rest.single.productSnapshot.icon?.name, 'joghurt');
    });
  });

  group('K98: signs that stay', () {
    testWidgets('K98: an item without a name keeps the cutlery sign, and '
        'nothing is sent for it', (tester) async {
      final server = FakeItemIconServer();
      await pumpVorratWithIcons(
        tester,
        items: [food('nameless', '')],
        server: server,
      );
      await pumpForAsking(tester);

      final row = rowOf('nameless');
      expect(
        find.descendant(
          of: row,
          matching: find.byIcon(Icons.restaurant_rounded),
        ),
        findsOneWidget,
      );
      expect(anyIconIn(row), findsNothing);
      expect(server.askedNames, isEmpty);
      expect(server.refusedPosts, isEmpty);
    });

    testWidgets('K98: a row in the Verlauf without a picture keeps its '
        'action sign: no letter, no drawn icon, nothing is sent', (
      tester,
    ) async {
      final server = FakeItemIconServer(answers: {'Milk': 'milch'});
      await tester.pumpWidget(
        ProviderScope(
          overrides: [iconServerOverride(server)],
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: InventoryActivityEventPicture(
                  tiltLeft: true,
                  event: InventoryActivityEvent(
                    id: 'event-1',
                    type: InventoryActivityEventType.itemConsumed,
                    actorUserId: 'user-1',
                    actorDisplayName: 'Alex',
                    happenedAt: DateTime(2026, 4, 7, 12),
                    itemId: 'item-1',
                    itemName: 'Milk',
                    amount: 1,
                    amountScale: 1,
                    beforeQuantity: 2,
                    afterQuantity: 1,
                    beforeCurrentAmount: 0,
                    afterCurrentAmount: 0,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await pumpForAsking(tester);

      expect(
        find.byKey(InventoryActivityEventPicture.iconKey('event-1')),
        findsOneWidget,
      );
      expect(
        anyIconIn(find.byType(InventoryActivityEventPicture)),
        findsNothing,
      );
      expect(server.requests, isEmpty);
    });
  });

  group('K100: an icon is never asked while I type', () {
    testWidgets('K100: typing "Joghurt" in the name field of a new product '
        'sends nothing', (tester) async {
      final server = FakeItemIconServer();
      final config = InventoryReceiptManualProductConfig(
        item: InventoryItem.create(
          id: 'item-1',
          name: '',
          entryDate: DateTime.parse('2026-10-10T10:00:00Z'),
          storeName: 'Rewe',
          quantity: 1,
        ),
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: AppRoutes.root,
            builder: (context, state) => Scaffold(
              body: FilledButton(
                key: const Key('open_editor'),
                onPressed: () => pushManualProductSearchPage<Object?>(
                  context: context,
                  args: ManualProductSearchRouteArgs.editor(
                    config: config,
                    showEatImmediatelyOption: false,
                    initialAction:
                        InventoryReceiptManualProductAction.addToInventory,
                    showActionSelector: false,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.productSearchChildFlow,
            redirect: redirectInvalidManualProductSearchRoute,
            pageBuilder: buildManualProductSearchRoutePage,
          ),
        ],
      );
      addTearDown(router.dispose);
      final container = ProviderContainer(
        overrides: [
          iconServerOverride(server),
          productPhotoRepositoryProvider.overrideWithValue(_NoPhotos()),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('de'),
            routerConfig: router,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open_editor')));
      await tester.pumpAndSettle();

      final field = find.byKey(ManualProductFormField.name.key);
      for (final text in ['J', 'Jo', 'Jogh', 'Joghurt']) {
        await tester.ensureVisible(field);
        await tester.enterText(field, text);
        await tester.pump(const Duration(milliseconds: 300));
      }
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
      expect(server.requests, isEmpty);
    });
  });
}

/// The editor only needs the repository to exist; no photo is taken here.
class _NoPhotos implements ProductPhotoRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
