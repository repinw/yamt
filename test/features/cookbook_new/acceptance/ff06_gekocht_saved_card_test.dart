// FF2 at the "Gekocht" page: with "Ins Kochbuch" and a new recipe that has
// lines and no own photo, the page stays after saving and asks for the photo;
// in every other case it closes as before. The page closes once the card is
// through ("Später", the photo saved), every way out says that the meal is
// saved, a meal deleted elsewhere does not close it, and a failing last
// cooking does not take the card away.
import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_cookbook_switch.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_header.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_save_bar.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'ff_card_harness.dart';
import 'ki_harness.dart';

const _savedInCookbook = 'Eintopf ist im Vorrat und im Kochbuch';
const _savedInStock = 'Eintopf ist im Vorrat';

PreparedMeal _pot({
  List<String> lines = const ['200 g Reis'],
  String? imageUrl,
}) => preparedMealTestData(
  id: 'pot-1',
  name: 'Eintopf',
).copyWith(inPot: true, recipeIngredients: lines, imageUrl: imageUrl);

Finder get _page => find.byType(CookedMealPage);

// The household, the app on the Kochbuch, and the pot meal; then the page
// "Gekocht" on top, as the Kochbuch opens it.
Future<PictureStage> _openPage(
  WidgetTester tester, {
  PreparedMeal? pot,
  List<Override> extra = const [],
}) async {
  final stage = await PictureStage.open();
  stage.fakes.ai.fails = true;
  stage.extra = extra;
  await stage.start(tester);
  final meals = SealedCollection(
    stage.app.kitchen.firestore.collection('households/h1/prepared_meals'),
    cipher: stage.app.kitchen.cipher,
  );
  await tester.runAsync(() async {
    await meals.reference
        .doc('pot-1')
        .set(await meals.seal('pot-1', (pot ?? _pot()).toJson()));
  });
  unawaited(stage.app.router.push<void>(AppRoutes.homeCookedMealPath('pot-1')));
  await stage.pumpWork(tester);
  expect(_page, findsOneWidget, reason: 'precondition: the page is open');
  return stage;
}

// Lets writes land and frames run for about a second: short enough that a
// snack bar of the page is still on screen.
Future<void> _shortly(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 30));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
  }
}

// "Ja" and the way through the files, without the long waits of [tapJa].
Future<void> _ja(WidgetTester tester) async {
  await tester.tap(yesButton);
  await _shortly(tester);
  final files = find.text('Bild hinzufügen');
  if (files.evaluate().isNotEmpty) {
    await tester.tap(files);
    await _shortly(tester);
  }
}

// Taps "Speichern". With [inCookbook] the write of the new recipe is held
// until the meal's own change has reached the page (the order a device has:
// the snapshot of a local write comes first), so that the tests of the way
// out do not depend on the race of the first test of the first group.
Future<void> _save(
  WidgetTester tester,
  PictureStage stage, {
  required bool inCookbook,
  bool raceFree = true,
}) async {
  final hold = Completer<void>();
  if (inCookbook) {
    await tester.tap(find.byKey(CookedMealCookbookSwitch.switchKey));
    await stage.pumpWork(tester);
    if (raceFree) stage.app.templates.writeHold = hold;
  }
  await tester.tap(find.byKey(CookedMealSaveBar.saveKey));
  await _shortly(tester);
  if (!hold.isCompleted) hold.complete();
  await _shortly(tester);
}

void main() {
  group('FF2: when the page stays', () {
    testWidgets('the change of the meal that reaches the page after the save '
        'flow does not close it', (tester) async {
      final stage = await _openPage(tester);

      await _save(tester, stage, inCookbook: true, raceFree: false);

      expect(_page, findsOneWidget);
      expect(photoCard, findsOneWidget);
      expect(find.byKey(CookedMealPage.doneElsewhereKey), findsNothing);
      await stage.finish(tester);
    });

    testWidgets('"Ins Kochbuch", a recipe with lines and no own photo: the '
        'page stays with the one card', (tester) async {
      final stage = await _openPage(tester);

      await _save(tester, stage, inCookbook: true);

      expect(_page, findsOneWidget);
      expect(photoCard, findsOneWidget);
      expect(find.text(_savedInCookbook), findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('without "Ins Kochbuch": the page closes with the snack bar', (
      tester,
    ) async {
      final stage = await _openPage(tester);

      await _save(tester, stage, inCookbook: false);

      expect(_page, findsNothing);
      expect(photoCard, findsNothing);
      expect(find.text(_savedInStock), findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('"Ins Kochbuch" for a Vorlage without lines: closes', (
      tester,
    ) async {
      final stage = await _openPage(tester, pot: _pot(lines: const []));

      await _save(tester, stage, inCookbook: true);

      expect(_page, findsNothing);
      expect(photoCard, findsNothing);
      expect(find.text(_savedInCookbook), findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('"Ins Kochbuch" for a meal with its own photo: closes', (
      tester,
    ) async {
      final stage = await _openPage(tester, pot: _pot(imageUrl: ownPhotoUrl));

      await _save(tester, stage, inCookbook: true);

      expect(_page, findsNothing);
      expect(photoCard, findsNothing);
      expect(find.text(_savedInCookbook), findsOneWidget);
      await stage.finish(tester);
    });
  });

  group('FF3/FF4: the way out of the saved page', () {
    testWidgets('"Später" closes the page, once, with the snack bar', (
      tester,
    ) async {
      final stage = await _openPage(tester);
      await _save(tester, stage, inCookbook: true);

      await tester.tap(laterButton);
      await _shortly(tester);

      expect(_page, findsNothing);
      expect(find.text(_savedInCookbook), findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('the photo saved closes the page at once, with the snack bar', (
      tester,
    ) async {
      final stage = await _openPage(tester);
      await _save(tester, stage, inCookbook: true);

      await _ja(tester);

      expect(_page, findsNothing);
      expect(find.text(_savedInCookbook), findsOneWidget);
      expect(stage.fakes.storage.uploads, hasLength(1));
      await stage.finish(tester);
    });

    testWidgets('a failing photo keeps the card with "Erneut versuchen"', (
      tester,
    ) async {
      final stage = await _openPage(tester);
      await _save(tester, stage, inCookbook: true);
      stage.fakes.storage.uploadError = Exception('no network');

      await _ja(tester);

      expect(_page, findsOneWidget);
      expect(photoCard, findsOneWidget);
      expect(retryButton, findsOneWidget);
      expect(saveFailedLine, findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('X leaves the page with the snack bar', (tester) async {
      final stage = await _openPage(tester);
      await _save(tester, stage, inCookbook: true);

      await tester.tap(find.byKey(CookedMealHeader.closeKey));
      await _shortly(tester);

      expect(_page, findsNothing);
      expect(find.text(_savedInCookbook), findsOneWidget);
      await stage.finish(tester);
    });

    testWidgets('the back gesture while the photo is saving pops once, shows '
        'one snack bar, and the upload goes on', (tester) async {
      final stage = await _openPage(tester);
      await _save(tester, stage, inCookbook: true);
      final upload = Completer<void>();
      stage.fakes.storage.uploadGates.add(upload.future);

      await _ja(tester);
      expect(_page, findsOneWidget, reason: 'the upload holds the page');
      await tester.binding.handlePopRoute();
      await _shortly(tester);

      expect(_page, findsNothing);
      expect(find.text(_savedInCookbook), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('recipe-photo-card')),
        findsNothing,
      );
      upload.complete();
      await _shortly(tester);
      expect(stage.fakes.storage.uploads, hasLength(1));
      expect(hasOwnPhoto(stage.app.templates.templates.single), isTrue);
      expect(find.text(_savedInCookbook), findsOneWidget, reason: 'still one');
      await stage.finish(tester);
    });
  });

  group('the saved page against what happens around it', () {
    testWidgets('a meal deleted elsewhere does not close it', (tester) async {
      final stage = await _openPage(tester);
      await _save(tester, stage, inCookbook: true);

      await tester.runAsync(
        () => stage.app.kitchen.firestore
            .collection('households/h1/prepared_meals')
            .doc('pot-1')
            .delete(),
      );
      await stage.pumpWork(tester);

      expect(_page, findsOneWidget);
      expect(photoCard, findsOneWidget);
      expect(find.byKey(CookedMealPage.doneElsewhereKey), findsNothing);
      await stage.finish(tester);
    });

    testWidgets('a failing write of the last cooking keeps the card', (
      tester,
    ) async {
      // Without a household scope the repository cannot write.
      final stage = await _openPage(
        tester,
        extra: [
          recipeLastCookRepositoryProvider.overrideWithValue(
            RecipeLastCookRepository(scope: null),
          ),
        ],
      );

      await _save(tester, stage, inCookbook: true);

      expect(_page, findsOneWidget);
      expect(photoCard, findsOneWidget);
      await stage.finish(tester);
    });
  });
}
