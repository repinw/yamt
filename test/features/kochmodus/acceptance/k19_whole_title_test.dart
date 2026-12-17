// K19 (Look) of lib/features/kochmodus/CRITERIA.md (user 2026-12-17,
// "A: ganz zeigen"): the top bar of "Zuweisen" shows the whole name of the
// recipe, wrapping over as many lines as it needs, with no "...".
//
// The page is opened over a stored cooking at a phone width, at text scale
// 1.0, 1.3 and 2.0. No test asserts that the name fits one line.
//
// Red for the right reason today: the title has maxLines 1 with an ellipsis,
// so its paragraph reports didExceedMaxLines.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/look_text_checks.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';

const _name = 'Spaghetti Bolognese mit frischen Tomaten und Parmesan';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('K19: the top bar shows the whole recipe name at text scale '
        '$scale', (tester) async {
      await harness.store(
        tester,
        CookRun.fromJson({...buildCookRun().toJson(), 'name': _name}),
      );

      await harness.pumpAssign(
        tester,
        't1',
        width: 360,
        textScale: scale,
        locale: const Locale('de'),
      );

      final topBar = find
          .ancestor(
            of: find.byKey(KochmodusAssignPage.addLineKey),
            matching: find.byType(Row),
          )
          .first;
      expectShownInFull(tester, paragraphOf(_name, within: topBar));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
