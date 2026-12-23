// B10: the header button reads "Utensilien" with a pot.
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_header_tool.dart';
import 'package:yamt/features/kitchen_utensils/presentation/'
    'kitchen_utensils_page.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('B10: a header button "Utensilien" with a pot, no "Töpfe"', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);

    final word = find.text('Utensilien');
    expect(word, findsOneWidget, reason: 'a button "Utensilien"');
    expect(find.text('Töpfe'), findsNothing);
    expect(find.byTooltip('Töpfe'), findsNothing);
    final tool = find.ancestor(of: word, matching: find.byType(HomeHeaderTool));
    expect(tool, findsOneWidget, reason: 'it is a header tool');
    // The pot is our own drawing (kitchen_utensils U21), so no icon of the
    // icon font stands there, and with it no cabinet (issue #1043 point 1).
    expect(
      find.descendant(of: tool, matching: find.byType(SvgPicture)),
      findsOneWidget,
      reason: 'the drawn pot',
    );
    expect(
      find.descendant(of: tool, matching: find.byType(Icon)),
      findsNothing,
      reason: 'no second icon, so no cabinet',
    );
  });

  testWidgets('B10: a tap on "Utensilien" opens the page "Utensilien"', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);

    await app.tapText(tester, 'Utensilien');

    expect(find.byType(KitchenUtensilsPage), findsOneWidget);
    expect(find.text('Utensilien'), findsWidgets);
  });
}
