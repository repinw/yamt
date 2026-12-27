// Shared setup of the acceptance tests of "Rückfrage vor Datenverlust"
// (lib/features/cookbook_new/CRITERIA.md, D1). Expectations live in the test
// files.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

/// The Kochbuch of D1: the recipe "Linsensuppe" and the Vorlage "Müsli-Bowl".
/// With [onCards] "Linsensuppe" is a favourite that was cooked, so it has a
/// card in "Zuletzt gekocht" and in "Favoriten" (B34).
Future<CookbookAcceptance> openKochbuch(
  WidgetTester tester, {
  bool onCards = false,
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      savedRecipe(name: 'Linsensuppe').copyWith(pinned: onCards),
      listVorlage('v1', 'Müsli-Bowl'),
    ],
  );
  app.listOptions();
  if (onCards) {
    await app.seedLastCooks(tester, [
      lastCookOf('recipe-1', cookedAt: DateTime.utc(2026, 12, 22), kcal: 351),
    ]);
  }
  await app.start(tester);
  expect(find.byKey(ListKeys.row('recipe-1')), findsOneWidget);
  return app;
}

/// Long presses "Linsensuppe" in its row, or "Müsli-Bowl" on its card in the
/// row "Vorlagen", or "Linsensuppe" on its card [inRow], and taps "Entfernen"
/// in the menu.
Future<void> removeByLongPress(
  WidgetTester tester,
  CookbookAcceptance app,
  String name, {
  CardRow? inRow,
}) async {
  if (name == 'Müsli-Bowl') {
    await app.chooseRow(tester, CardRow.templates);
    await tester.longPress(find.byKey(ListKeys.card('v1')));
  } else if (inRow != null) {
    await app.chooseRow(tester, inRow);
    await tester.longPress(find.byKey(ListKeys.card('recipe-1')));
  } else {
    await tester.longPress(find.byKey(ListKeys.row('recipe-1')));
  }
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
