// Shared setup of the tests of the photo card (FF1-FF4, KI8). The card is
// `RecipePhotoCard({required String? recipeId, bool mentionsDiary = true})` in
// lib/features/inventory/presentation/widgets/recipe_photo_card.dart (build
// plan 4). Keys: recipe-photo-card, recipe-photo-yes, recipe-photo-later,
// recipe-photo-retry; the error is found by its text.
//
// "Pumped alone in a page": the household and the app of the stage run first
// (so that an AI picture can exist), then a page with only the card is put
// over the same providers.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'recipe_photo_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'ki_harness.dart';

/// The two sentences of the card (FF1).
const cardFirstSentence = 'Möchtest du für das Rezept ein Foto hinzufügen?';
const cardSecondSentence =
    'Das kannst du auch später erledigen, wenn du die Mahlzeit ins Tagebuch '
    'einträgst.';

/// The card, as the page of the test finds it.
Finder get photoCard => find.byKey(const ValueKey<String>('recipe-photo-card'));

/// "Ja" of the card.
Finder get yesButton => find.byKey(const ValueKey<String>('recipe-photo-yes'));

/// "Später" of the card.
Finder get laterButton =>
    find.byKey(const ValueKey<String>('recipe-photo-later'));

/// The way to try again.
Finder get retryButton =>
    find.byKey(const ValueKey<String>('recipe-photo-retry'));

/// The line that says the photo could not be saved.
Finder get saveFailedLine =>
    find.text('Das Foto konnte nicht gespeichert werden.');

/// Puts a page with only the card of [recipeId] over the running stage.
Future<void> pumpCardAlone(
  WidgetTester tester,
  PictureStage stage,
  String recipeId,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: stage.app.container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RecipePhotoCard(recipeId: recipeId),
          ),
        ),
      ),
    ),
  );
  await stage.pumpWork(tester);
}

/// Taps "Ja" and, where the page asks where the photo comes from, the way
/// through the files (the fake picker has no camera).
Future<void> tapJa(WidgetTester tester, PictureStage stage) async {
  await tester.tap(yesButton);
  await stage.app.settle(tester);
  final files = find.text('Bild hinzufügen');
  if (files.evaluate().isNotEmpty) {
    await stage.app.tapText(tester, 'Bild hinzufügen');
  }
  await stage.pumpWork(tester);
}
