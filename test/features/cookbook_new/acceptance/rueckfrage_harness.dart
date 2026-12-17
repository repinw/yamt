// Shared setup of the acceptance tests of "Rückfrage vor Datenverlust"
// (lib/features/cookbook_new/CRITERIA.md, D1). Expectations live in the test
// files.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';

/// The ways out of a sheet.
enum Way { close, scrim, back, drag }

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

/// Opens the recipe page of "Linsensuppe" and taps its trash.
Future<void> removeByTrash(WidgetTester tester, CookbookAcceptance app) async {
  await app.openRecipe(tester, 'recipe-1');
  await app.tapLabel(tester, 'Entfernen');
}

/// Leaves the top sheet by [way].
Future<void> leaveBy(
  WidgetTester tester,
  CookbookAcceptance app,
  Way way,
) async {
  switch (way) {
    case Way.close:
      await tester.tap(find.byKey(AppSheet.closeKey).last);
    case Way.scrim:
      await tester.tapAt(const Offset(5, 5));
    case Way.back:
      await tester.binding.handlePopRoute();
    case Way.drag:
      await tester.flingFrom(
        tester.getCenter(find.byKey(AppSheet.handleKey).last),
        const Offset(0, 800),
        2000,
      );
  }
  await app.settle(tester);
}

/// Expects the open choice sheet to be the question [title] with one red row
/// "Entfernen" and [sentence] below it.
void expectRemoveQuestion(
  WidgetTester tester, {
  required String title,
  required String sentence,
}) {
  expect(find.text(title), findsOneWidget, reason: 'no question "$title"');
  final first = find.byKey(AppChoiceSheet.choiceKey(0));
  expect(first, findsOneWidget);
  expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsNothing);
  final label = find.descendant(of: first, matching: find.text('Entfernen'));
  expect(label, findsOneWidget, reason: 'no row "Entfernen"');
  expect(
    find.descendant(of: first, matching: find.text(sentence)),
    findsOneWidget,
    reason: 'no sentence "$sentence"',
  );
  expect(
    tester.widget<Text>(label).style?.color,
    Theme.of(tester.element(first)).colorScheme.error,
  );
  for (final wrong in ['Abbrechen', 'OK', 'Ja']) {
    expect(find.text(wrong), findsNothing);
  }
  expect(find.byType(AlertDialog), findsNothing);
  expect(find.byType(Dialog), findsNothing);
}

/// The sentence for a recipe.
const recipeSentence = 'Wir löschen das Rezept aus dem Kochbuch.';

/// The sentence for a Vorlage.
const vorlageSentence = 'Wir löschen die Vorlage aus dem Kochbuch.';

/// Taps the one row of the question.
Future<void> tapRow(WidgetTester tester, CookbookAcceptance app) async {
  await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
  await app.settle(tester);
}
