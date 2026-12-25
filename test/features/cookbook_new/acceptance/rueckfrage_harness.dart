// Shared setup of the acceptance tests of "Rückfrage vor Datenverlust"
// (lib/features/cookbook_new/CRITERIA.md, D1). Expectations live in the test
// files.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';

/// The Kochbuch of D1: the recipe "Linsensuppe" and the Vorlage "Müsli-Bowl".
Future<CookbookAcceptance> openKochbuch(WidgetTester tester) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      savedRecipe(name: 'Linsensuppe'),
      preparedMealTestData(id: 'v1', name: 'Müsli-Bowl'),
    ],
  );
  await app.start(tester);
  expect(find.text('Linsensuppe'), findsOneWidget);
  expect(find.text('Müsli-Bowl'), findsOneWidget);
  return app;
}

/// Long presses the card named [name] and taps "Entfernen" in its menu.
Future<void> removeByLongPress(
  WidgetTester tester,
  CookbookAcceptance app,
  String name,
) async {
  await tester.longPress(find.text(name));
  await app.settle(tester);
  await app.tapText(tester, 'Entfernen');
}

/// Opens the recipe page of "Linsensuppe" and taps "Entfernen" in its menu
/// "⋯" (D1, R8).
Future<void> removeByPageMenu(
  WidgetTester tester,
  CookbookAcceptance app,
) async {
  await app.openRecipe(tester, 'recipe-1');
  await tapRecipeMenuItem(tester, app, 'Entfernen');
}

/// Leaves the open question by [way] and lets the Kochbuch settle.
Future<void> leaveBy(
  WidgetTester tester,
  CookbookAcceptance app,
  QuestionWayOut way,
) async {
  expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');
  await leaveQuestionBy(tester, way);
  await app.settle(tester);
}

/// Expects the open confirm dialog to be the question [title] with the deed
/// button "Entfernen" on the left, [sentence] below the title and the safe
/// button "Behalten" on the right.
void expectRemoveQuestion(
  WidgetTester tester, {
  required String title,
  required String sentence,
}) {
  expectQuestion(
    tester,
    title: title,
    deed: 'Entfernen',
    sentence: sentence,
    safe: safeKeep,
  );
}

/// The sentence for a recipe.
const recipeSentence = 'Wir löschen das Rezept aus dem Kochbuch.';

/// The sentence for a Vorlage.
const vorlageSentence = 'Wir löschen die Vorlage aus dem Kochbuch.';

/// Taps the deed button of the question.
Future<void> tapRow(WidgetTester tester, CookbookAcceptance app) async {
  await tapDeed(tester, settle: false);
  await app.settle(tester);
}
