import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import 'acceptance_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final scale in plainWordsTextScales) {
    testWidgets('K10-K13: the week kicker and the goal average fit on a '
        '360 dp phone at text size $scale', (tester) async {
      await pumpProgressPage(tester, scale: scale);

      expectTextWhole(tester, find.text('Abschnitt 3 · Tag 4 von 7'));
      expectTextWhole(tester, find.textContaining('Im Schnitt'));
    });

    testWidgets('K10-K13: the day type kickers fit on a 360 dp phone at '
        'text size $scale', (tester) async {
      await pumpProgressPage(tester, scale: scale);
      expectTextWhole(tester, find.text('Durchschnitt seit Zielstart'));

      await tester.tap(
        find.byKey(ProgressScopeSwitch.chipKey(ProgressScope.all)),
      );
      await tester.pumpAndSettle();
      expectTextWhole(tester, find.text('Durchschnitt aller Ziele'));
    });
  }
}
