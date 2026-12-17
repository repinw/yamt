import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_ai_search_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'food_estimate_photo_input.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_voice_search_service.dart';

/// Key of the X of the KI search.
const kiCloseKey = Key('food_estimate_close_button');

/// Key of the button on the page below that opens the KI search.
const openKiKey = Key('rueckfrage_open_ki');

final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8'
  'AAAAASUVORK5CYII=',
);

/// The photo and estimate sources behind the KI search; what was sent to the
/// KI shows in [descriptions].
class FakeEstimateSources implements FoodEstimateRepository {
  /// The descriptions that were sent to the KI.
  final descriptions = <String>[];

  @override
  Future<List<FoodEstimatePhoto>> loadPhotos({
    required bool fromCamera,
  }) async => [(mimeType: 'image/png', bytes: _pixel, address: null)];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async {
    descriptions.add(description);
    throw Exception('the test sends nothing to the KI');
  }
}

class _StoredPhotos extends Fake implements ProductPhotoRepository {
  @override
  Future<Uint8List> readPrivatePhoto(String address) async => _pixel;
}

/// What the page below the KI search saw.
class KiApp {
  /// Creates the record.
  new(this.sources);

  /// What reached the KI.
  final FakeEstimateSources sources;

  /// Whether the KI search closed.
  bool closed = false;
}

const _storedPhotoAddress = 'gs://yamt/users/u1/food_photos/p1.jpg';

/// A saved KI food: "Teller Nudeln mit Pesto" with one photo.
InventoryItem savedKiFood() {
  final base = InventoryItem.create(
    id: 'ki-food',
    name: 'Nudeln mit Pesto',
    entryDate: DateTime.utc(2026, 11),
    storeName: 'Aldi',
    quantity: 1,
    aiEstimated: true,
  );
  return base.copyWith(
    productSnapshot: base.productSnapshot.copyWith(
      aiEstimate: const SavedFoodEstimate(
        estimate: FoodEstimate(
          name: 'Nudeln mit Pesto',
          portionGrams: 400,
          kcalLean: 600,
          kcalRich: 900,
          per100: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
            per100Kcal: 180,
            per100Fat: 7,
            per100SaturatedFat: 1,
            per100Carbs: 22,
            per100Sugar: 2,
            per100Fiber: 2,
            per100Protein: 6,
            per100Salt: 0.8,
          ),
          ingredients: [
            FoodEstimateIngredient(name: 'Nudeln', grams: 300, kcal: 450),
          ],
        ),
        level: FoodEstimateLevel.normal,
        description: 'Teller Nudeln mit Pesto',
        photoUrls: [_storedPhotoAddress],
      ),
    ),
  );
}

/// Opens the KI search in German over a page with a button. [initialPrompt]
/// is the search text it opens with; [reestimates] opens it on a saved KI
/// food.
Future<KiApp> pumpKiSearch(
  WidgetTester tester, {
  String initialPrompt = '',
  bool reestimates = false,
}) async {
  final sources = FakeEstimateSources();
  final app = KiApp(sources);
  final item = reestimates
      ? savedKiFood()
      : InventoryItem.create(
          id: 'new-item',
          name: '',
          entryDate: DateTime.utc(2026, 11),
          storeName: 'Aldi',
          quantity: 1,
        );
  tester.view.physicalSize = const Size(411 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        foodEstimateRepositoryProvider.overrideWithValue(sources),
        productPhotoRepositoryProvider.overrideWithValue(_StoredPhotos()),
        voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              key: openKiKey,
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => ManualProductAiSearchPage(
                      item: item,
                      initialPrompt: initialPrompt,
                      reestimates: reestimates,
                      onResult: (_) {},
                    ),
                  ),
                );
                app.closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(openKiKey));
  await tester.pumpAndSettle();
  expect(find.byKey(kiCloseKey), findsOneWidget, reason: 'KI search open');
  return app;
}

/// Types [text] into the description field.
Future<void> typeDescription(WidgetTester tester, String text) async {
  await tester.enterText(
    find.byKey(ManualProductAiSearchPage.descriptionKey),
    text,
  );
  await tester.pumpAndSettle();
}

/// What the description field shows.
String descriptionText(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(ManualProductAiSearchPage.descriptionKey))
    .controller!
    .text;

/// Takes one photo with the camera.
Future<void> takePhoto(WidgetTester tester) async {
  await tester.tap(find.byKey(FoodEstimatePhotoInput.cameraKey));
  await tester.pumpAndSettle();
}

/// Taps the chip of [phrase] (the chip words come from the app).
Future<void> tapChip(WidgetTester tester, String phrase) async {
  final chip = find.byWidgetPredicate(
    (widget) => widget is Text && (widget.data ?? '').toLowerCase() == phrase,
  );
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await tester.pumpAndSettle();
}
