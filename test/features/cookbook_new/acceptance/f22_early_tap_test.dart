// F6, F13, F22, R5: "Vorbereiten" must not start the Original while the page
// does not know yet which Fassung it shows (the stream of the cook runs has
// not emitted). The main button stays in its place but is off, so a tap
// opens nothing; once the stream emits it is on and the cooking opens with
// the Fassung and its portions.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

// The stream of the cook runs waits for the test.
class _GatedRuns extends FakeCookRunRepository {
  final gate = Completer<void>();

  /// Set once the household is open: from then on a new stream waits.
  bool holding = false;

  @override
  Stream<List<CookRun>> watchAll() async* {
    if (holding) await gate.future;
    yield* super.watchAll();
  }
}

void main() {
  testWidgets('F22, R5: the cook runs are not known yet: "Vorbereiten" stays '
      'in its place, is off and opens nothing; then it opens the Fassung '
      'with its portions', (tester) async {
    final runs = _GatedRuns();
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [sixCook()],
      cookRunRepository: runs,
    );
    runs.holding = true;
    final page = await showPage(tester, app, choose: lastCookId);
    final cook = find.byKey(key('recipe-cook'));
    expect(cook, findsOneWidget);
    final before = tester.getTopLeft(cook);
    final start = page.location;

    await tester.tap(cook, warnIfMissed: false);
    await settlePage(tester);

    expect(page.location, start, reason: 'the early tap opens nothing');
    expect(
      find.descendant(
        of: cook,
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton && widget.onPressed != null,
        ),
      ),
      findsNothing,
      reason: 'the button is off',
    );

    runs.gate.complete();
    await settlePage(tester);

    expect(tester.getTopLeft(cook), before, reason: 'the button never jumps');
    await tester.tap(cook);
    await settlePage(tester);
    final query = Uri.parse(page.location).queryParameters;
    expect(Uri.parse(page.location).path, startsWith('/home/cook/'));
    expect(query[AppRoutes.homeCookVersionParam], lastCookId);
    expect(query[AppRoutes.homeCookPortionsParam], '6');
  });
}
