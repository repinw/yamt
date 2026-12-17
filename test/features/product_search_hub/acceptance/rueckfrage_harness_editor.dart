import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_form_field.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form/manual_product_photo_section.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Key of the X of the product editor.
const editorCloseKey = Key('receipt_review_manual_close_button');

/// Key of the button on the page below the editor that opens it.
const openEditorKey = Key('rueckfrage_open_editor');

final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8'
  'AAAAASUVORK5CYII=',
);

/// A camera that gives a photo of a front the AI cannot read, so the photo
/// stays and no field is filled.
class FakePhotos implements ProductPhotoRepository {
  final saved = <String>[];

  @override
  Future<ProductPhoto?> loadCameraPhoto() async =>
      ProductPhoto(path: 'front', bytes: _pixel, mimeType: 'image/png');

  @override
  Future<String?> loadBarcode(ProductPhoto photo) async => null;

  @override
  Future<ProductFrontDetails> loadFrontDetails(ProductPhoto photo) async =>
      throw Exception('not readable');

  @override
  Future<ProductPhotoUpload> saveProductPhotos({
    required ProductPhoto? front,
    required ProductPhoto? nutritionTable,
    required String barcode,
    required String name,
  }) async {
    saved.add(name);
    return ProductPhotoUpload(
      frontAddress: 'gs://bucket/front.jpg',
      done: Completer<void>().future,
    );
  }

  @override
  Future<ProductPhotoUpload> savePrivateFrontPhoto(ProductPhoto front) async {
    saved.add(front.path);
    return ProductPhotoUpload(
      frontAddress: 'gs://bucket/private.jpg',
      done: Completer<void>().future,
    );
  }

  @override
  Future<Uint8List> readPrivatePhoto(String address) =>
      throw UnimplementedError();
}

/// The page below the editor, and what the editor handed back.
class EditorApp {
  /// Creates the record.
  new(this.photos);

  /// The photo repository behind the editor.
  final FakePhotos photos;

  /// Whether the editor closed.
  bool closed = false;

  /// What the editor handed back when it closed (null: nothing saved).
  Object? result;
}

/// A food of the Vorrat: "Dinkelbrot", 240 kcal per 100 g.
InventoryItem dinkelbrot({String id = 'dinkelbrot', double kcal = 240}) =>
    InventoryItem.create(
      id: id,
      name: 'Dinkelbrot',
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
      weight: '500 g',
      initialAmount: 500,
      currentAmount: 500,
      amountUnit: InventoryAmountUnit.gram,
      nutrition: GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: kcal,
        per100Fat: 2,
        per100SaturatedFat: 0.5,
        per100Carbs: 45,
        per100Sugar: 3,
        per100Protein: 9,
        per100Salt: 1,
      ),
    );

/// An item that the search hands to the editor: [name] as typed, an empty
/// one for "Produkt erstellen" without text.
InventoryItem searchItem({String name = '', String? barcode}) =>
    InventoryItem.create(
      id: 'new-item',
      name: name,
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
      barcode: barcode,
    );

/// Opens the product editor in German over a page with a button, with only
/// the photo repository faked.
///
/// [item] is what the editor opens with; [isEdit] opens it on a saved food;
/// [recent] is a recent item that fills it after it opened.
Future<EditorApp> pumpProductEditor(
  WidgetTester tester, {
  required InventoryItem item,
  bool isEdit = false,
  InventoryItem? recent,
  List<Override> overrides = const [],
}) async {
  final photos = FakePhotos();
  final app = EditorApp(photos);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => Scaffold(
          body: FilledButton(
            key: openEditorKey,
            onPressed: () async {
              final result = await pushManualProductSearchPage<Object?>(
                context: context,
                args: ManualProductSearchRouteArgs.editor(
                  config: InventoryReceiptManualProductConfig(
                    item: item,
                    isEdit: isEdit,
                  ),
                  showEatImmediatelyOption: false,
                  initialAction:
                      InventoryReceiptManualProductAction.addToInventory,
                  showActionSelector: false,
                  initialRecentItem: recent,
                  isEdit: isEdit,
                ),
              );
              app
                ..closed = true
                ..result = result;
            },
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
  tester.view.physicalSize = const Size(411 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      productPhotoRepositoryProvider.overrideWithValue(photos),
      ...overrides,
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
  await tester.tap(find.byKey(openEditorKey));
  await tester.pumpAndSettle();
  expect(find.byKey(editorCloseKey), findsOneWidget, reason: 'editor open');
  return app;
}

/// Types [text] into [field] of the open editor.
Future<void> typeInField(
  WidgetTester tester,
  ManualProductFormField field,
  String text,
) async {
  await tester.ensureVisible(find.byKey(field.key));
  await tester.enterText(find.byKey(field.key), text);
  await tester.pumpAndSettle();
}

/// What [field] of the open editor shows.
String fieldText(WidgetTester tester, ManualProductFormField field) =>
    tester.widget<TextField>(find.byKey(field.key)).controller?.text ?? '';

/// Takes the front photo of the package.
Future<void> takeFrontPhoto(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(ManualProductPhotoSection.frontKey));
  await tester.tap(find.byKey(ManualProductPhotoSection.frontKey));
  await tester.pumpAndSettle();
}
