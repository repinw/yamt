// Shared setup of the tests of "Bearbeiten" (#1028, step 4: E1-E3, F8-F13,
// F17, F19-F21): the real recipe page and the real edit page in German over
// the fakes of `ShownApp`, opened by a tap on "Bearbeiten" as a cook does,
// and the moves of a cook on that page. Buttons are found by their label
// (text or tooltip); what has no label carries a key. The keys the builder
// must provide:
//
// - `recipe-editor-name`: the name field (or a parent of it)
// - `recipe-editor-portions`: the "Portionen" block, with the stepper value
//   and "Original für 4"; `recipe-editor-less` and `recipe-editor-more`:
//   the stepper buttons
// - `recipe-editor-row-<i>`: line i of the list as shown (from 0) with its
//   amount, food, "statt …", "Austauschen", and "Entfernen";
//   `ingredient_amount_edit-<i>`: its amount button
// - `ingredient_amount_edit-field`, `recipe-editor-swap-field`: the text field
//   of the amount and of the swap sheet
// - `recipe-editor-step-<i>`: step i with its "Entfernen"
// - `recipe-editor-add-line` (exists): the row "Zutat hinzufügen"
// - `recipe-save-sheet`, `recipe-save-name` (the field "Name der
//   Fassung"), `recipe-save-difference` (the difference line)
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_page.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'recipe_page_harness.dart';

export 'recipe_page_harness.dart';

/// The edit page, open on top of the recipe page.
class EditApp {
  new _(this.tester, this.router, this.app);

  final WidgetTester tester;
  final GoRouter router;
  final ShownApp app;

  /// The recipe as the Kochbuch stores it now.
  PreparedMeal get original => app.templates.templates.single;

  /// The stored Fassungen of the recipe after the writes landed.
  Future<List<RecipeVersion>> stored() async {
    await tester.runAsync(app.settle);
    return (await tester.runAsync(app.versions.readAll))!;
  }

  Finder row(int index) => find.byKey(key('recipe-editor-row-$index'));

  /// The lines of the list as shown, how many.
  int get rowCount => find
      .byWidgetPredicate((widget) {
        final id = widget.key;
        return id is ValueKey<String> &&
            RegExp(r'^recipe-editor-row-\d+$').hasMatch(id.value);
      })
      .evaluate()
      .length;

  /// The texts of line [index], joined.
  String rowText(int index) => textOf(row(index));

  /// The edit page, while it is open.
  Finder get open => find.byKey(RecipeEditorPage.closeKey);

  Finder get saveSheet => find.byKey(key('recipe-save-sheet'));

  Future<void> pump() => settlePage(tester);

  Future<void> tapKey(String name) async {
    await tester.tap(find.byKey(key(name)));
    await pump();
  }

  /// Taps the button that reads [label] (text or tooltip) under [within].
  Future<void> tapLabel(String label, {Finder? within}) async {
    final byText = within == null
        ? find.text(label)
        : find.descendant(of: within, matching: find.text(label));
    final byTip = within == null
        ? find.byTooltip(label)
        : find.descendant(of: within, matching: find.byTooltip(label));
    final target = byText.evaluate().isNotEmpty ? byText : byTip;
    expect(target, findsWidgets, reason: 'Expected a button "$label".');
    await tester.tap(target.first);
    await pump();
  }

  Finder _field(Key fieldKey) {
    final inside = find.descendant(
      of: find.byKey(fieldKey),
      matching: find.byType(TextField),
    );
    return inside.evaluate().isNotEmpty ? inside : find.byKey(fieldKey);
  }

  Future<void> _enter(Finder field, String text) async {
    expect(field, findsOneWidget, reason: 'Expected the field to type into.');
    await tester.enterText(field, text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pump();
  }

  /// Types the new amount [text] into the amount button of line [index].
  Future<void> setAmount(int index, String text) async {
    await tester.tap(find.byKey(key('ingredient_amount_edit-$index')));
    await pump();
    await _enter(_field(key('ingredient_amount_edit-field')), text);
  }

  /// "Austauschen" at line [index], typing [text] into the swap sheet.
  Future<void> swap(int index, String text) async {
    await tapLabel('Austauschen', within: row(index));
    await _enter(_field(key('recipe-editor-swap-field')), text);
  }

  Future<void> remove(int index) => tapLabel('Entfernen', within: row(index));

  /// "Zutat hinzufügen", then [text] with Enter.
  Future<void> addLine(String text) async {
    await tapKey('recipe-editor-add-line');
    await _enter(fieldWith('Nächste Zutat, z. B. 1 Zwiebel'), text);
  }

  Finder fieldWith(String hint) => find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == hint,
  );

  /// Taps the stepper until it shows [portions].
  Future<void> setPortions(int portions) async {
    final current = int.parse(
      RegExp(r'\d+')
          .allMatches(
            textOf(find.byKey(key('recipe-editor-portions')))
                .replaceAll(RegExp(r'Original für \d+'), ''),
          )
          .first
          .group(0)!,
    );
    final step = portions > current ? 'more' : 'less';
    for (var i = 0; i < (portions - current).abs(); i++) {
      await tapKey('recipe-editor-$step');
    }
  }

  Future<void> setName(String name) async {
    final field = _field(key('recipe-editor-name'));
    expect(field, findsOneWidget);
    await tester.enterText(field, name);
    await pump();
  }

  /// "Weiter".
  Future<void> next() => tapLabel('Weiter');

  /// What the text field behind the key [name] holds.
  String fieldText(String name) =>
      tester.widget<TextField>(_field(key(name))).controller!.text;

  /// What stands in the field "Name der Fassung".
  String get saveName => tester
      .widget<TextField>(_field(key('recipe-save-name')))
      .controller!
      .text;

  Future<void> typeSaveName(String name) async {
    await tester.enterText(_field(key('recipe-save-name')), name);
    await pump();
  }
}

/// Opens the recipe page with [choose] shown, taps "Bearbeiten" in its menu
/// "⋯" (R8), and leaves
/// the edit page open. [store] is the Firestore of the versions.
Future<EditApp> openEditor(
  WidgetTester tester, {
  List<PreparedMeal>? recipes,
  List<RecipeVersion> versions = const [],
  List<CookRun> runs = const [],
  String? choose,
  VersionStore? store,
  double width = 400,
  double height = 3200,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  List<Override> extraOverrides = const [],
  bool holdsEstimates = false,
}) async {
  final shopping = FakeShoppingListRepository();
  addTearDown(shopping.dispose);
  final app = (await tester.runAsync(
    () => ShownApp.open(
      recipes: recipes ?? [pageOriginal()],
      versions: versions,
      runs: runs,
      store: store,
      holdsEstimates: holdsEstimates,
      extraOverrides: [
        shoppingListRepositoryProvider.overrideWithValue(shopping),
        ...extraOverrides,
      ],
    ),
  ))!;
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The image cache of product photos asks the platform for a folder.
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => Directory.systemTemp.path,
  );
  // The photo cache plans its clean-up in ten seconds; let it run.
  addTearDown(() => tester.pump(const Duration(seconds: 11)));
  if (choose != null) controllerOf(app).showVersion(choose);
  final router = GoRouter(
    initialLocation: AppRoutes.homeRecipePath(recipeId),
    routes: [
      GoRoute(
        path: AppRoutes.homeRecipe,
        builder: (context, state) =>
            RecipePage(recipeId: state.pathParameters['recipeId']!),
      ),
      GoRoute(
        path: AppRoutes.homeRecipeEdit,
        builder: (context, state) =>
            RecipeEditorPage(recipeId: state.pathParameters['recipeId']),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: app.container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: brightness),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await settlePage(tester);
  await tapPageMenuItem(tester, 'Bearbeiten');
  return EditApp._(tester, router, app);
}
