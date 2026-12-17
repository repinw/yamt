// Shared setup of the acceptance tests of "Rückfrage vor Datenverlust"
// (lib/features/kochmodus/CRITERIA.md, D1). Expectations live in the test
// files.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_discard_menu.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';

/// The run id of every D1 test.
const runId = 'recipe-t1';

/// The sentence of the question.
const discardSentence =
    'Wir löschen dieses Kochen; was du nur dafür neu in den Vorrat '
    'gelegt hast, löschen wir mit.';

/// The ways out of a sheet.
enum Way { close, scrim, back, drag }

/// The two places "Verwerfen" lives in.
enum Place { vorbereiten, step }

/// A stored cooking at [step].
CookRun storedRun(CookRunStep step) => buildCookRun(
  step: step,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  lines: [
    textLine('line-0', '500 g Hackfleisch', settlement: const LineIgnored()),
    textLine('line-1', '200 g Karotten', settlement: const LineIgnored()),
  ],
);

/// Stores a cooking and opens "Vorbereiten" or a cooking step, in German.
Future<KochmodusCookingHarness> openCooking(
  WidgetTester tester,
  Place place,
) async {
  final harness = await KochmodusCookingHarness.open();
  addRecipe(harness, kochmodusRecipe());
  await harness.store(
    tester,
    storedRun(
      place == Place.vorbereiten ? CookRunStep.assign : CookRunStep.cook,
    ),
  );
  await openPage(
    tester,
    harness,
    place == Place.vorbereiten
        ? const KochmodusAssignPage(recipeId: 't1')
        : const KochmodusPage.run(runId: runId),
    locale: const Locale('de'),
  );
  return harness;
}

/// Opens the menu (⋮) and taps "Verwerfen".
Future<void> tapDiscard(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async {
  await tester.tap(find.byKey(KochmodusDiscardMenu.menuKey));
  await harness.idle(tester);
  await tester.tap(find.byKey(KochmodusDiscardMenu.discardKey));
  await harness.idle(tester);
}

/// Whether the cooking is still stored.
Future<bool> isStored(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async => (await tester.runAsync(() => harness.cook.storedRun(runId))) != null;

/// Whether the page of [place] is open.
Finder pageOf(Place place) => find.byType(
  place == Place.vorbereiten ? KochmodusAssignPage : KochmodusPage,
);

/// Leaves the top sheet by [way].
Future<void> leaveBy(
  WidgetTester tester,
  KochmodusCookingHarness harness,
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
  await harness.idle(tester);
}

/// Expects the open sheet to be "Kochen verwerfen?" with one red row.
void expectDiscardQuestion(WidgetTester tester) {
  expect(find.text('Kochen verwerfen?'), findsOneWidget);
  final first = find.byKey(AppChoiceSheet.choiceKey(0));
  expect(first, findsOneWidget);
  expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsNothing);
  final label = find.descendant(of: first, matching: find.text('Verwerfen'));
  expect(label, findsOneWidget, reason: 'no row "Verwerfen"');
  expect(
    find.descendant(of: first, matching: find.text(discardSentence)),
    findsOneWidget,
    reason: 'no sentence',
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
