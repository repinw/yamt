// Shared moves of B22 and B23: the three pages with fields that add lines,
// opened on a small phone with the keyboard up.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_editor_route_args.dart';

import 'acceptance_harness.dart';
import 'edit_harness.dart' hide recipeId;

export 'acceptance_harness.dart' show CookbookAcceptance, fieldWithHint;
export 'edit_harness.dart' hide recipeId;

const ingredientHint = 'z. B. 1 Zwiebel';
const nextIngredientHint = 'Nächste Zutat, z. B. 1 Zwiebel';
const stepHint = 'Erster Schritt, z. B. Nudeln kochen';
const nextStepHint = 'Nächster Schritt';

/// A small phone of 360 x 640 whose keyboard takes [keyboard] of it.
void smallScreen(WidgetTester tester, {double keyboard = 280}) {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
}

/// "Selbst tippen" up to page 2, the ingredients, on the small phone.
Future<CookbookAcceptance> openGuidedIngredients(WidgetTester tester) async {
  final app = await CookbookAcceptance.open();
  await app.start(tester);
  await app.startTyping(tester);
  await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
  await app.tapText(tester, 'Weiter zu den Zutaten');
  smallScreen(tester);
  await settlePage(tester);
  return app;
}

/// "Selbst tippen" up to page 3, the steps, on the small phone.
Future<void> openGuidedSteps(WidgetTester tester) async {
  final app = await openGuidedIngredients(tester);
  await addWithEnter(tester, const [ingredientHint], 'Salz');
  await app.tapText(tester, 'Weiter zur Zubereitung');
}

/// The one-page editor of a new recipe on the small phone.
Future<void> openNewEditor(WidgetTester tester) async {
  final app = await CookbookAcceptance.open();
  await app.start(tester);
  unawaited(
    app.router.push<void>(
      AppRoutes.homeRecipeNew,
      extra: const RecipeEditorRouteArgs(),
    ),
  );
  smallScreen(tester);
  await settlePage(tester);
}

/// "Bearbeiten" of the saved recipe on the small phone.
Future<EditApp> openSmallEditor(WidgetTester tester) async {
  final app = await openEditor(tester, width: 360, height: 640);
  smallScreen(tester);
  await settlePage(tester);
  return app;
}

/// The add field with one of [hints].
Finder addField(List<String> hints) => find.byWidgetPredicate(
  (widget) =>
      widget is TextField && hints.contains(widget.decoration?.hintText),
);

/// Scrolls only as far as needed to show the add field, as a cook does, types
/// [text], and presses Enter.
Future<void> addWithEnter(
  WidgetTester tester,
  List<String> hints,
  String text,
) async {
  final field = addField(hints);
  for (final policy in [
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  ]) {
    await Scrollable.ensureVisible(
      tester.element(field),
      alignmentPolicy: policy,
    );
    await settlePage(tester);
  }
  await tester.enterText(field, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await settlePage(tester);
}
