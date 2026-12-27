// Shared setup of the picture acceptance tests (BI4, KI1-KI8, FF2). The app is
// the one of acceptance_harness.dart with the fakes of picture_fakes.dart; a
// test sees the AI only through what it was asked (count, texts, overlap).
//
// Names the tester INVENTED (nothing here reads a field of the build):
//   - the AI picture is told apart from an own photo by the picture widget of
//     a row: an own photo or an AI picture is an `AppCachedNetworkImage` in
//     the row picture (`ListKeys.rowPicture`, `ListKeys.headPicture`); the four
//     ingredients are not. The own photo of a test has the url [ownPhotoUrl],
//     so any other url is the AI picture.
//   - an own photo is a recipe with `imageUrl` (or `imageAssetId`), as saved
//     before this package (BI4: such a photo counts as own).
//   - "an older app version saved the recipe again" is `templates.save` of
//     the recipe as it was seeded (no field of this package).
//   - "the phone was closed" is `PictureStage.stop`.
import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_assignment_listener.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_signed_in_user.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'picture_fakes.dart';

/// The url of the own photo of a test recipe.
const ownPhotoUrl = 'https://example.test/own-photo.jpg';

/// A recipe of the Kochbuch for the picture tests: one distinctive [line], so
/// that the request of the AI tells which recipe it was.
PreparedMeal pictureRecipe(
  String id, {
  String? name,
  String? line,
  List<String> steps = const [],
  String? imageUrl,
  DateTime? added,
}) => listRecipe(
  id,
  name ?? 'Rezept $id',
  lines: [line ?? '1 Stück Zutat-$id'],
  imageUrl: imageUrl,
  added: added,
).copyWith(recipeInstructions: steps);

/// The household, the app, and the fakes of one picture test.
class PictureStage {
  new _(this.app);

  /// Opens the household with [recipes] in the Kochbuch.
  static Future<PictureStage> open({
    List<PreparedMeal> recipes = const [],
    FakeFirebaseFirestore? firestore,
  }) async => PictureStage._(
    await CookbookAcceptance.open(recipes: recipes, firestore: firestore),
  );

  /// The app and the household.
  final CookbookAcceptance app;

  /// The fakes of the AI, the storage, the network and the picker.
  final fakes = PictureFakes();

  /// The AI.
  FakePictureAi get ai => fakes.ai;

  /// What the clock of the phones says.
  DateTime now = acceptanceNow;

  /// Overrides a test adds (such as the link importer); set before [start].
  List<Override> extra = const [];

  /// The display name of the member; set before [start].
  String displayName = 'Ada';

  /// The e-mail address of the member; set before [start].
  String email = 'ada@example.test';

  /// The id of the member; set before [start].
  String uid = 'uid-1';

  /// Moves the clock of every phone by [by].
  void wait(Duration by) => now = now.add(by);

  bool _running = false;

  /// Starts the app (a phone) on the Kochbuch, or at [location]. A phone
  /// that is still open is closed first (the cook opens the app anew), unless
  /// [another]: then it is a second phone over the same household and the
  /// first one keeps running until [stop].
  Future<void> start(
    WidgetTester tester, {
    String? location,
    bool another = false,
  }) async {
    if (_running && !another) await stop(tester);
    _running = true;
    app.extraOverrides = [
      ...fakes.overrides,
      ...extra,
      appVersionProvider.overrideWith((ref) => '1.0.0'),
      // The runner starts only for an app that is up to date.
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(() => now),
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(
          FakeSignedInUser(uid, displayName: displayName, email: email),
        ),
      ),
      firebaseAuthProvider.overrideWithValue(
        FakeSignedInAuth(
          FakeSignedInUser(uid, displayName: displayName, email: email),
        ),
      ),
    ];
    // The real app puts the listener that starts the runner above its pages.
    app.appBuilder = (context, child) =>
        RecipeAssignmentListener(child: child!);
    await (location == null
        ? app.start(tester)
        : app.start(tester, location: location));
    await pumpWork(tester);
  }

  /// Closes the app of the phone on screen, as the cook does: nothing of it
  /// runs on.
  Future<void> stop(WidgetTester tester) async {
    _running = false;
    app.container.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  }

  /// Goes to the Kochbuch list, where the row pictures stand.
  Future<void> showKochbuch(WidgetTester tester) async {
    app.router.go(AppRoutes.homeInventoryTemplates);
    await app.settle(tester);
  }

  /// Lets the work in the background run: calls of the AI, uploads, writes.
  Future<void> pumpWork(WidgetTester tester) async {
    await app.settle(tester);
    await app.settle(tester);
  }

  /// Ends a test: calls that a closed phone left are ended, the image cache
  /// timers run out.
  Future<void> finish(WidgetTester tester) async {
    ai.endHeldCalls();
    await tester.pump(const Duration(seconds: 61));
    await app.drainImageCache(tester);
  }

  /// The recipe [id] as the household holds it.
  PreparedMeal stored(String id) =>
      app.templates.templates.firstWhere((recipe) => recipe.id == id);
}

/// The photo that the picture of the row of [recipeId] shows, by its url; or
/// `null` when it shows no photo (the four ingredients, or the letter).
String? rowPhotoUrl(String recipeId) =>
    _photoUrl(find.byKey(ListKeys.rowPicture(recipeId)));

/// Like [rowPhotoUrl] for the head of the open recipe page.
String? headPhotoUrl() => _photoUrl(find.byKey(ListKeys.headPicture));

String? _photoUrl(Finder scope) {
  final images = find
      .descendant(of: scope, matching: find.byType(AppCachedNetworkImage))
      .evaluate();
  if (images.isEmpty) return null;
  return (images.first.widget as AppCachedNetworkImage).imageUrl;
}

/// The address of the AI picture of [recipeId]: the fixed name `cover.jpg`
/// in the folder of the recipe (also how old Rezeptidee pictures look).
String aiPictureUrl(String recipeId) =>
    'https://example.test/households/h1/recipes/$recipeId/images/cover.jpg';

/// Whether a recipe holds an own photo, as it is saved: a local photo, or an
/// address that is not the AI picture (its decoded path does not end in
/// `recipes/<id>/images/cover.jpg`).
bool hasOwnPhoto(PreparedMeal recipe) {
  if (recipe.imageAssetId != null) return true;
  final url = recipe.imageUrl;
  if (url == null) return false;
  final path = Uri.decodeFull(url).split('?').first;
  return !RegExp(r'recipes/[^/]+/images/cover\.jpg$').hasMatch(path);
}
