// Shared setup of the tests of F16 "Für dieses Kochen ändern": the whole app
// over a household with a running cooking, the page opened with "Bearbeiten",
// and the readings of what was stored. The cooking is stored for real (a fake
// Firestore with the real repository), so a test reads the freshest stored run
// and plays "another device" through the repository.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../kochmodus/amount_keypad.dart';
import 'acceptance_harness.dart'
    show CookbookAcceptance, fieldWithHint, stockNamed, tapRecipeMenuItem;
import 'recipe_page_harness.dart';

export 'acceptance_harness.dart' show labelled, stockNamed;
export 'recipe_page_harness.dart';

/// The title of the page.
const editTitle = 'Für dieses Kochen ändern';

/// The button that takes the changes.
const applyLabel = 'Für dieses Kochen übernehmen';

/// The box of the page.
const editBox =
    'Das Original bleibt, wie es ist. Nach dem Kochen kannst du dir das als '
    'Fassung merken.';

/// What the page "Für dieses Kochen ändern" must carry (keys for the builder).
Key amountKey(String lineId) => key('cooking-edit-amount-$lineId');
Key removeKey(String lineId) => key('cooking-edit-remove-$lineId');
Key get portionsMoreKey => key('cooking-edit-portions-more');
Key get portionsLessKey => key('cooking-edit-portions-less');
Key get portionsCountKey => key('cooking-edit-portions');

/// The household of a test of F16 with the page open on the recipe page.
class CookingEdit {
  new _(this.app, this.tester, this.run);

  /// Starts the app over a household that cooks [run] of [recipe]; the Vorrat
  /// has [stock], the Fassungen [versions]. Ends on the recipe page.
  static Future<CookingEdit> open(
    WidgetTester tester,
    CookRun run, {
    PreparedMeal? recipe,
    List<InventoryItem> stock = const [],
    List<RecipeVersion> versions = const [],
  }) async {
    final app = (await tester.runAsync(
      () => CookbookAcceptance.open(
        recipes: [recipe ?? pageOriginal()],
        stock: stock,
      ),
    ))!;
    await tester.runAsync(() async {
      await app.kitchen.syncStoredItems();
      final scope = (
        householdId: 'h1',
        firestore: app.kitchen.firestore,
        cipher: app.kitchen.cipher,
      );
      final repository = RecipeVersionRepository(scope: scope);
      for (final version in versions) {
        await repository.save(version);
      }
      await app.kitchen.start(run);
    });
    return CookingEdit._(app, tester, run)
      ..versionsRepository = RecipeVersionRepository(
        scope: (
          householdId: 'h1',
          firestore: app.kitchen.firestore,
          cipher: app.kitchen.cipher,
        ),
      );
  }

  final CookbookAcceptance app;
  final WidgetTester tester;

  /// The run as the test stored it.
  final CookRun run;

  late RecipeVersionRepository versionsRepository;

  /// Shows the recipe page of the example recipe.
  Future<void> showRecipe() async {
    await app.start(tester);
    // The photo cache plans its clean-up in ten seconds; let it run before
    // the household goes (tear-downs run the other way round).
    addTearDown(() => app.drainImageCache(tester));
    await app.openRecipe(tester, recipeId);
  }

  /// Taps "Bearbeiten" in the menu "⋯" of the recipe page (R8).
  Future<void> tapEdit() => tapRecipeMenuItem(tester, app, 'Bearbeiten');

  /// The recipe page, then "Bearbeiten".
  Future<void> openEditPage() async {
    await showRecipe();
    await tapEdit();
  }

  /// Whether the page "Für dieses Kochen ändern" is on screen.
  bool get onEditPage => find.text(editTitle).evaluate().isNotEmpty;

  Future<void> tapKey(Key target) async {
    expect(find.byKey(target), findsOneWidget, reason: 'Expected $target.');
    await tester.tap(find.byKey(target));
    await app.settle(tester);
  }

  /// Sets the amount of the line [lineId] in this cooking to [amount].
  Future<void> setAmount(String lineId, int amount) async {
    await tapKey(amountKey(lineId));
    await tapAmountDigits(tester, '$amount');
    await tapKey(KochmodusAmountSheet.applyKey);
  }

  /// Adds the typed line [text] with the row "Zutat hinzufügen".
  Future<void> addLine(String text) async {
    const hint = 'Nächste Zutat, z. B. 1 Zwiebel';
    if (fieldWithHint(hint).evaluate().isEmpty) {
      await app.tapLabel(tester, 'Zutat hinzufügen');
    }
    await app.typeInto(tester, hint, text);
    await app.pressEnter(tester);
  }

  /// Taps "Für dieses Kochen übernehmen".
  Future<void> apply() => app.tapText(tester, applyLabel);

  /// The portions that the page shows in the stepper.
  String get shownPortions =>
      textOf(find.byKey(portionsCountKey)).replaceAll(RegExp(r'\D'), '');

  Future<void> portionsUp(int times) async {
    for (var i = 0; i < times; i++) {
      await tapKey(portionsMoreKey);
    }
  }

  Future<void> portionsDown(int times) async {
    for (var i = 0; i < times; i++) {
      await tapKey(portionsLessKey);
    }
  }

  /// The run as it is stored now, or `null` when none is.
  Future<CookRun?> stored() async =>
      await tester.runAsync<CookRun?>(() => app.kitchen.storedRun(run.id));

  /// What another device does to the stored run.
  Future<void> otherDevice(CookRun Function(CookRun run) change) async {
    await tester.runAsync(() => app.kitchen.runs.mutate(run.id, change));
    await app.settle(tester);
  }

  /// Another device ends the cooking.
  Future<void> otherDeviceEnds() async {
    await tester.runAsync(() => app.kitchen.removeRun(run.id));
    await app.settle(tester);
  }

  /// All stored data but the cook runs, as text.
  Future<String> everythingButRuns() async {
    final dump =
        jsonDecode(app.kitchen.firestore.dump()) as Map<String, Object?>;
    Object? strip(Object? node) => node is Map
        ? {
            for (final entry in node.entries)
              if (entry.key != 'cook_runs') entry.key: strip(entry.value),
          }
        : node;
    return jsonEncode(strip(dump));
  }

  /// A text that stands on the recipe page (or the edit page) by [part].
  Finder text(String part) => txtHas(part);

  /// Whether nothing under [finder] is cut with "…".
  void expectWhole(Finder finder) {
    expect(finder, findsOneWidget);
    expectNothingCut(finder);
    expect(tester.takeException(), isNull);
  }

  /// Makes the screen narrow and the text large, as F21 says.
  void narrowLarge() {
    tester.view
      ..physicalSize = const Size(320, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.appBuilder = (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(2)),
      child: child!,
    );
  }
}

/// The lines of the example recipe of F16's portion example.
const portionLines = [
  '240 g Reis',
  '500 g Rinderhack',
  '800 g Spitzkohl',
  '200 g Möhren',
  '1 TL Paprikapulver',
  '1 TL Kümmel',
];

/// The Vorrat of the portion example: Rinderhack with 1000 g, Chinakohl with
/// 900 g.
List<InventoryItem> portionStock() => [
  stockNamed('i-hack', 'Rinderhack'),
  stockNamed('i-china', 'Chinakohl', grams: 900),
];
