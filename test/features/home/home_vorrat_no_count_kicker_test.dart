import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/home_top_bar.dart';

import 'acceptance/acceptance_harness.dart';

void main() {
  // #1021: the Vorrat header shows the title alone, never a line such as
  // "19 Lebensmittel" above it.
  for (final emptyVorrat in [false, true]) {
    testWidgets('Vorrat header has no item-count kicker '
        '(${emptyVorrat ? 'empty' : 'with foods'})', (tester) async {
      await pumpHomeShell(
        tester,
        tab: AcceptanceTab.vorrat,
        emptyVorrat: emptyVorrat,
      );

      final bar = find.byType(HomeTopBar);
      expect(bar, findsOneWidget);
      expect(tester.widget<HomeTopBar>(bar).kicker, isNull);
      expect(find.descendant(of: bar, matching: find.text('Vorrat')), findsOne);
      final counts = find.descendant(
        of: bar,
        matching: find.textContaining(RegExp(r'^\d+ \S+')),
      );
      expect(counts, findsNothing);
    });
  }
}
