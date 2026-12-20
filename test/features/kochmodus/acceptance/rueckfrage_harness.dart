// Shared setup of the acceptance tests of "Rückfrage vor Datenverlust"
// (lib/features/kochmodus/CRITERIA.md, D1). Expectations live in the test
// files.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_discard_menu.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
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

/// Leaves the open question by [way] and lets the cooking page settle.
Future<void> leaveBy(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  QuestionWayOut way,
) async {
  await leaveQuestionBy(tester, way);
  await harness.idle(tester);
}

/// Expects the open confirm dialog to be "Kochen verwerfen?": deed button
/// "Verwerfen" on the left, safe button "Behalten" on the right.
void expectDiscardQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Kochen verwerfen?',
  deed: 'Verwerfen',
  sentence: discardSentence,
  safe: safeKeep,
);
