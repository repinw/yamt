import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/local_image_store.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_meal_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_picture.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_cover.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/fake_ai_chef.dart' show fakePictureBytes;
import '../../../../helpers/fake_cook_run_repository.dart';
import '../../../../helpers/fake_signed_in_user.dart';
import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../../support/prepared_meal_test_data.dart';

/// A store whose bytes arrive when the test says so.
class _SlowImages implements LocalImageStore {
  final bytes = Completer<Uint8List?>();

  @override
  Future<Uint8List?> readBytes(LocalImageRef imageRef) => bytes.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

PreparedMeal _recipe({
  List<String> lines = const ['200 g Reis', '100 g Linsen'],
  String? imageAssetId,
}) => preparedMealTestData(
  id: 'r1',
  imageAssetId: imageAssetId,
).copyWith(name: 'Linsensuppe', recipeIngredients: lines);

Future<void> _pump(
  WidgetTester tester,
  PreparedMeal recipe, {
  LocalImageStore? images,
}) async {
  final container = ProviderContainer(
    overrides: [
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser('uid-1')),
      ),
      cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
      preparedMealTemplatesProvider.overrideWith(
        (ref) => Stream.value([recipe]),
      ),
      inventoryItemsProvider.overrideWith(
        () => FakeInventoryItems(Stream.value(const [])),
      ),
      if (images != null) localImageStoreProvider.overrideWithValue(images),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 200,
              child: RecipePicture(recipe: recipe),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a Vorlage shows what its tile shows, no ingredients', (
    tester,
  ) async {
    await _pump(tester, _recipe(lines: const []));
    await tester.pump();

    expect(find.byType(CookbookMealPicture), findsOneWidget);
    expect(find.byType(RecipeLinePicture), findsNothing);
  });

  testWidgets('while the own photo loads the surface stays empty, with no '
      'ingredients and no letter', (tester) async {
    final images = _SlowImages();
    await _pump(tester, _recipe(imageAssetId: 'photo'), images: images);
    // The recipes and their states have long arrived; only the photo not.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(AppImageSurface), findsOneWidget);
    expect(find.byType(RecipeLinePicture), findsNothing);
    expect(find.byType(AppImagePlaceholder), findsNothing);
    expect(find.byType(PreparedMealCover), findsNothing);

    images.bytes.complete(fakePictureBytes);
    await tester.pump();
    await tester.pump();

    expect(find.byType(PreparedMealCover), findsOneWidget);
    expect(find.byType(RecipeLinePicture), findsNothing);
  });

  testWidgets('an own photo that is not stored shows the ingredients', (
    tester,
  ) async {
    final images = _SlowImages();
    await _pump(tester, _recipe(imageAssetId: 'photo'), images: images);
    await tester.pump();

    images.bytes.complete(null);
    await tester.pumpAndSettle();

    expect(find.byType(PreparedMealCover), findsNothing);
    expect(find.byType(RecipeLinePicture), findsNWidgets(2));
  });
}
