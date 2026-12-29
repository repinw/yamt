// Shared setup of the acceptance tests of lib/features/cookbook_new/
// CRITERIA.md. The expectations live in the test files; this file only drives
// the app: the real route tree (buildAppRoutes) in German over fake
// repositories, the Kochbuch tab inside the home shell, and the helpers that
// find and tap what the criteria name by its text.
import 'dart:async';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/device/screen_wake_lock.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_image_generator.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/data/ingredient_list_scan_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/data/cooked_meal_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_repository.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_local_notifications.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_recipe_assignment_client.dart';
import '../../../helpers/fake_recipe_estimate_client.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/fake_voice_search_service.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../kochmodus/application/cook_services_harness.dart';

/// The fixed "now" of every acceptance test.
final DateTime acceptanceNow = DateTime.utc(2026, 12, 4, 12);

/// A recipe of the Kochbuch with lines, steps, and portions.
PreparedMeal savedRecipe({
  String id = 'recipe-1',
  String name = 'Nudelsalat',
  int portions = 2,
  List<String> lines = const ['200 g Nudeln', '1 Dose Mais'],
  List<String> steps = const [],
  Map<String, Object?>? assignment,
}) {
  final base = PreparedMeal(
    id: id,
    name: name,
    totalPortions: portions,
    remainingPortions: 0,
    totalKcal: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    createdAt: acceptanceNow,
    updatedAt: acceptanceNow,
    components: const [],
    recipeIngredients: lines,
    recipeInstructions: steps,
  );
  if (assignment == null) return base;
  // The stored form of the AI assignment on the recipe document.
  return PreparedMeal.fromJson({
    ...base.toJson(),
    'recipe_ai_assignment': assignment,
  });
}

/// The stored form of the AI assignment of a recipe with [lines] and
/// [steps]: per step the lines it uses as `(line index, mention)` pairs.
Map<String, Object?> assignmentOf(
  List<String> lines,
  List<String> steps, {
  List<List<(int, String)>>? stepLines,
}) => {
  'key': recipeAssignmentKey(lines, steps),
  'steps': [
    for (var i = 0; i < steps.length; i++)
      {
        'lines': [
          for (final (line, mention)
              in stepLines?[i] ?? const <(int, String)>[])
            {'line': line, 'mention': mention},
        ],
      },
  ],
};

/// [run] without its network picture: the fixture's `imageUrl` would start a
/// 10 s timer of the network image widget that no test waits for.
CookRun withoutPicture(CookRun run) =>
    CookRun.fromJson({...run.toJson(), 'image_url': null});

/// [recipe] with an estimate of one portion and the given macros.
PreparedMeal withEstimate(
  PreparedMeal recipe, {
  double kcal = 340,
  double protein = 7,
  double carbs = 44,
  double fat = 14,
}) => recipe.copyWith(
  recipeEstimate: RecipeEstimate(
    kcal: kcal,
    protein: protein,
    carbs: carbs,
    fat: fat,
    portions: recipe.totalPortions,
    linesKey: recipeLinesKey(recipe.recipeIngredients),
    createdAt: acceptanceNow,
    // Each line holds an even part of the whole recipe.
    lines: [
      for (final _ in recipe.recipeIngredients)
        RecipeLineNutrition(
          kcal: kcal,
          protein: protein,
          carbs: carbs,
          fat: fat,
        ).scaled(recipe.totalPortions / recipe.recipeIngredients.length),
    ],
  ),
);

/// A Vorrat item named [name], kept in [unit].
InventoryItem stockNamed(
  String id,
  String name, {
  String? imageUrl,
  int grams = 1000,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
}) => InventoryItem.create(
  id: id,
  name: name,
  entryDate: DateTime.utc(2026, 11),
  storeName: 'Laden',
  quantity: 1,
  initialAmount: grams,
  currentAmount: grams,
  amountUnit: unit,
  imageUrl: imageUrl,
);

/// The household of one test, the app on top of it, and what the tests do
/// with both.
class CookbookAcceptance {
  new _(this.kitchen);

  /// Opens the household, with [recipes] in the Kochbuch and [stock] in the
  /// Vorrat.
  static Future<CookbookAcceptance> open({
    List<PreparedMeal> recipes = const [],
    List<InventoryItem> stock = const [],
    FakeFirebaseFirestore? firestore,
  }) async {
    final acceptance = CookbookAcceptance._(
      await CookHarness.open(firestore: firestore),
    );
    acceptance.kitchen.templates = FakePreparedMealTemplateRepository(
      templates: recipes,
    );
    acceptance.kitchen.inventory.items = List.of(stock);
    return acceptance;
  }

  /// The household: cook runs, Vorrat, and the saved recipes.
  final CookHarness kitchen;

  /// The saved recipes.
  FakePreparedMealTemplateRepository get templates => kitchen.templates;

  /// The AI estimate of a recipe.
  final estimate = FakeRecipeEstimateClient();

  /// What the pasted-text template answers; throws like an offline AI.
  Future<String?> Function(Map<String, Object?> inputs) recipeText = (
    inputs,
  ) async => throw StateError('offline');

  /// The preferences of this device.
  final preferences = MemoryAppPreferences();

  /// Overrides that a test adds last, such as the AI assignment of a Z test.
  List<Override> extraOverrides = const [];

  /// The `builder` of the app, such as one that puts a listener the real app
  /// has above the pages.
  TransitionBuilder? appBuilder;

  /// Called with the container of each start, before the first frame.
  void Function(ProviderContainer container)? onStarted;

  /// The container of the app on screen.
  late ProviderContainer container;

  /// The router of the app on screen.
  late GoRouter router;

  /// A tall phone screen, so a long page builds whole.
  void tallScreen(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(900, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Starts the app on the Kochbuch tab (or at [location]) in German. Calling
  /// it again is a second start of the app over the same household.
  Future<void> start(
    WidgetTester tester, {
    String location = AppRoutes.homeInventoryTemplates,
  }) async {
    tallScreen(tester);
    // The image cache of product photos asks the platform for a folder.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
    // No acceptance test may reach the real AI image generator: a test that
    // needs one brings its own through [extraOverrides].
    var reachedRealAi = false;
    addTearDown(() {
      if (reachedRealAi) {
        fail('A test reached the real AI image generator.');
      }
    });
    final navigatorKey = GlobalKey<NavigatorState>();
    final observer = RouteObserver<ModalRoute<void>>();
    container = ProviderContainer(
      overrides: withExtraOverrides([
        aiChefImageGeneratorProvider.overrideWithValue(
          AiChefImageGenerator(
            imageBytesClient: (prompt) async {
              reachedRealAi = true;
              throw StateError('No real AI in an acceptance test.');
            },
          ),
        ),
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('uid-1')),
        ),
        firebaseAuthProvider.overrideWithValue(
          FakeSignedInAuth(FakeSignedInUser('uid-1', displayName: 'Ada')),
        ),
        appPreferencesProvider.overrideWithValue(preferences),
        clockProvider.overrideWithValue(() => acceptanceNow),
        householdDataScopeProvider.overrideWithValue((
          householdId: 'h1',
          firestore: kitchen.firestore,
          cipher: kitchen.cipher,
        )),
        cookRunRepositoryProvider.overrideWithValue(kitchen.runs),
        cookedMealRepositoryProvider.overrideWithValue(kitchen.meals),
        inventoryItemRepositoryProvider.overrideWithValue(kitchen.inventory),
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          kitchen.templates,
        ),
        kitchenUtensilRepositoryProvider.overrideWithValue(
          FakeKitchenUtensilRepository(),
        ),
        localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
        voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
        screenWakeLockProvider.overrideWithValue(
          ScreenWakeLock(toggle: ({required on}) async {}),
        ),
        ingredientListTemplateClientProvider.overrideWithValue(
          (inputs) async => null,
        ),
        recipeTextTemplateClientProvider.overrideWithValue(
          (inputs) => recipeText(inputs),
        ),
        recipeEstimateTemplateClientProvider.overrideWithValue(
          estimate.request,
        ),
        // The Z tests bring their own fake AI.
        if (!extraOverrides.any(
          (o) => o.origin == recipeAssignmentTemplateClientProvider,
        ))
          recipeAssignmentTemplateClientProvider.overrideWithValue(
            FakeRecipeAssignmentClient().request,
          ),
        navigatorKeyProvider.overrideWithValue(navigatorKey),
        appRouteObserverProvider.overrideWithValue(observer),
        appRouterProvider.overrideWith(
          (ref) => GoRouter(
            navigatorKey: navigatorKey,
            observers: [observer],
            initialLocation: location,
            routes: buildAppRoutes(ref),
          ),
        ),
      ], extraOverrides),
    );
    addTearDown(container.dispose);
    router = container.read(appRouterProvider);
    onStarted?.call(container);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: appBuilder,
        ),
      ),
    );
    await settle(tester);
  }

  /// Lets streams deliver, writes land, and sheets and pages slide in.
  Future<void> settle(WidgetTester tester) async {
    for (var round = 0; round < 80; round++) {
      await tester.pump(const Duration(milliseconds: 25));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      if (round % 20 == 19) {
        // Cook run writes are encrypted and need real time.
        await tester.runAsync(kitchen.settle);
      }
    }
  }

  /// Lets the cleanup timer that a network picture of the image cache starts
  /// (10 s, `flutter_cache_manager`) run out, so that no timer outlives the
  /// test. Call it at the end of a test that shows a Vorrat photo.
  Future<void> drainImageCache(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 11));
  }

  /// Taps the one widget whose text is [text]. A missing or ambiguous text
  /// fails with that text in the message.
  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text);
    expect(target, findsOneWidget, reason: 'Expected the text "$text".');
    await tester.tap(target);
    await settle(tester);
  }

  /// Taps the one button that is named [label] by its tooltip or its text.
  Future<void> tapLabel(WidgetTester tester, String label) async {
    final target = labelled(label);
    expect(target, findsOneWidget, reason: 'Expected a button "$label".');
    await tester.tap(target);
    await settle(tester);
  }

  /// Types [text] into the field with the hint [hint] and leaves the field
  /// focused.
  Future<void> typeInto(WidgetTester tester, String hint, String text) async {
    final field = fieldWithHint(hint);
    expect(field, findsOneWidget, reason: 'Expected a field with "$hint".');
    await tester.tap(field);
    await tester.pump();
    await tester.enterText(field, text);
    await tester.pump();
  }

  /// Presses Enter on the keyboard in the focused field.
  Future<void> pressEnter(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  /// Opens the menu "Neues Rezept" with the button "Rezept" at the bottom
  /// right.
  Future<void> openNewRecipeMenu(WidgetTester tester) async {
    await tapText(tester, 'Rezept');
  }

  /// Walks "Rezept", "Selbst tippen" to page 1 of the guided recipe.
  Future<void> startTyping(WidgetTester tester) async {
    await openNewRecipeMenu(tester);
    await tapText(tester, 'Selbst tippen');
  }

  /// Types the name and the lines of a new recipe on pages 1 and 2 and stops
  /// before page 3.
  Future<void> typeNameAndLines(
    WidgetTester tester, {
    String name = 'Nudelsalat',
    List<String> lines = const ['200 g Nudeln', '1 Dose Mais'],
  }) async {
    await startTyping(tester);
    await typeInto(tester, 'z. B. Nudelsalat', name);
    await tapText(tester, 'Weiter zu den Zutaten');
    for (final line in lines) {
      await typeInto(tester, 'z. B. 1 Zwiebel', line);
      await tapLabel(tester, 'Zutat hinzufügen');
    }
  }

  /// Types a whole new recipe by hand up to page 3 with [steps] added.
  Future<void> typeWholeRecipe(
    WidgetTester tester, {
    String name = 'Nudelsalat',
    List<String> lines = const ['200 g Nudeln', '1 Dose Mais'],
    List<String> steps = const [],
  }) async {
    await typeNameAndLines(tester, name: name, lines: lines);
    await tapText(tester, 'Weiter zur Zubereitung');
    for (final (i, step) in steps.indexed) {
      // E4: the hint names the first step, then the next one.
      await typeInto(
        tester,
        i == 0 ? 'Erster Schritt, z. B. Nudeln kochen' : 'Nächster Schritt',
        step,
      );
      await tapLabel(tester, 'Schritt hinzufügen');
    }
  }

  /// The recipe saved under [name], or `null`.
  PreparedMeal? saved(String name) {
    for (final recipe in templates.templates) {
      if (recipe.name == name) return recipe;
    }
    return null;
  }

  /// Opens the recipe page of [recipeId] on top of the Kochbuch.
  Future<void> openRecipe(WidgetTester tester, String recipeId) async {
    unawaited(router.push<void>(AppRoutes.homeRecipePath(recipeId)));
    await settle(tester);
  }
}

/// [base] with every override of [extra] taking the place of the one of the
/// same provider (a container refuses two overrides of one provider).
List<Override> withExtraOverrides(List<Override> base, List<Override> extra) {
  // Of two extras of one provider the later one counts.
  final last = {for (final override in extra) override.origin: override};
  return [
    for (final override in base)
      if (!last.containsKey(override.origin)) override,
    ...last.values,
  ];
}

/// The button or tool named [label] by its tooltip, else by its text.
Finder labelled(String label) {
  final byTooltip = find.byTooltip(label);
  if (byTooltip.evaluate().isNotEmpty) return byTooltip;
  return find.text(label);
}

/// The text field whose hint is [hint].
Finder fieldWithHint(String hint) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.hintText == hint,
);

/// Whether the button that shows [label] can be tapped.
bool isEnabled(WidgetTester tester, String label) {
  final button = find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
  expect(button, findsOneWidget, reason: 'Expected a button "$label".');
  return tester.widget<ButtonStyleButton>(button).enabled;
}

/// The empty text field whose top lies below the text [heading] and closest
/// to it, such as the field that adds a step under "Wie machst du es?".
Finder emptyFieldBelow(WidgetTester tester, String heading) {
  final headingY = tester.getTopLeft(find.text(heading)).dy;
  TextField? best;
  var bestY = double.infinity;
  for (final element in find.byType(TextField).evaluate()) {
    final field = element.widget as TextField;
    if (field.controller?.text.isNotEmpty ?? true) continue;
    final y = tester.getTopLeft(find.byWidget(field)).dy;
    if (y > headingY && y < bestY) {
      best = field;
      bestY = y;
    }
  }
  return best == null ? find.byType(Never) : find.byWidget(best);
}

/// The menu "⋯" in the head of the recipe page (R8). The key is the one the
/// builder must give it.
const recipeMenuKey = ValueKey<String>('recipe-menu');

/// Opens the menu "⋯" of the recipe page and taps its entry [label]
/// ("Bearbeiten" or "Entfernen", R8). No pencil and no trash stand on the
/// photo any more.
Future<void> tapRecipeMenuItem(
  WidgetTester tester,
  CookbookAcceptance app,
  String label,
) async {
  expect(
    find.byKey(recipeMenuKey),
    findsOneWidget,
    reason: 'Expected the menu "⋯" in the head of the recipe page (R8).',
  );
  await tester.tap(find.byKey(recipeMenuKey));
  await app.settle(tester);
  expect(find.text(label), findsOneWidget, reason: 'Expected "$label" in it.');
  await tester.tap(find.text(label));
  await app.settle(tester);
}

/// Opens the edit page of the saved recipe [recipeId] with "Bearbeiten" in
/// the menu "⋯" of its recipe page (E1, R8).
Future<void> openEditPage(
  WidgetTester tester,
  CookbookAcceptance app,
  String recipeId,
) async {
  await app.openRecipe(tester, recipeId);
  await tapRecipeMenuItem(tester, app, 'Bearbeiten');
}

/// Never built; stands for "no such widget" in a finder.
class Never extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The table of T7: what a typed line becomes when it is added.
const splitRows = <(String, List<String>)>[
  (
    '200 g Nudeln, Dose Mais, 1 Zwiebel',
    ['200 g Nudeln', 'Dose Mais', '1 Zwiebel'],
  ),
  ('Nudeln, Mais, Thunfisch', ['Nudeln', 'Mais', 'Thunfisch']),
  ('Nudeln; Mais', ['Nudeln', 'Mais']),
  ('Nudeln, Mais; Thunfisch', ['Nudeln', 'Mais', 'Thunfisch']),
  ('0,5 l Milch', ['0,5 l Milch']),
  ('1,5 kg Mehl, 2 Eier', ['1,5 kg Mehl', '2 Eier']),
  ('Tomaten, gehackt', ['Tomaten', 'gehackt']),
  ('1.5 l Milch', ['1.5 l Milch']),
  ('Salz. Pfeffer', ['Salz. Pfeffer']),
  ('1 Zwiebel', ['1 Zwiebel']),
];

/// Every text of [root]: plain texts, and the spans of rich texts joined.
List<String> textsIn(WidgetTester tester, Finder root) => [
  for (final element
      in find.descendant(of: root, matching: find.byType(RichText)).evaluate())
    (element.widget as RichText).text.toPlainText(),
];

/// The text of the first bold span in the rich texts of [root], or `null`.
String? boldSpanIn(WidgetTester tester, Finder root) {
  String? bold;
  bool visit(InlineSpan span) {
    if (span is TextSpan) {
      final weight = span.style?.fontWeight;
      if (weight != null && weight.value >= FontWeight.w700.value) {
        final text = span.text;
        if (text != null && text.trim().isNotEmpty) {
          bold = text.trim();
          return false;
        }
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        if (!visit(child)) return false;
      }
    }
    return true;
  }

  for (final element
      in find
          .descendant(of: root, matching: find.byType(RichText))
          .evaluate()) {
    if (!visit((element.widget as RichText).text)) break;
  }
  return bold;
}

/// The text [text] however its letters are cased (the card draws its title
/// in capitals).
Finder textIgnoringCase(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text.toPlainText().toLowerCase() == text.toLowerCase(),
);
