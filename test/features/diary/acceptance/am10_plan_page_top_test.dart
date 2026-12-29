import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../inventory/acceptance/acceptance_harness.dart' show settle;
import 'am_harness.dart';

// Source: AM10 in lib/features/diary/CRITERIA.md (user 2026-12-29, "alle
// ähnliche seiten umbauen"). The plan is for tomorrow, 13.12., Frühstück.

List<String> _when(WidgetTester tester) =>
    textsUnder(tester, whenText).map(plainWords).toList();

void main() {
  setUpAll(loadAppFonts);

  testWidgets('AM10: "13. Dez." above "Frühstück" as text, "Verschieben" '
      'alone at the right end; a tap on the text does nothing', (tester) async {
    await openPlan(tester, plannedHaferflocken());

    expect(_when(tester), ['13. Dez.', 'Frühstück']);
    expect(textsUnder(tester, whenPill), ['Verschieben']);
    expect(find.text('Planen'), findsNothing);
    final row = tester.getRect(find.byKey(const Key('eat_head_top_row')));
    expect(row.right - tester.getRect(whenPill).right, lessThan(48));

    await tester.tap(whenText, warnIfMissed: false);
    await settle(tester);
    expect(find.byKey(EatWhenMenu.pickDayKey), findsNothing);
  });

  testWidgets('AM10: "Verschieben", "Abendessen": the text follows, the main '
      'button reads "Plan speichern", nothing is saved yet', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await tester.tap(whenPill);
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.mealKey(MealType.dinner)));
    await settle(tester);

    expect(_when(tester), ['13. Dez.', 'Abendessen']);
    expect(mainText(tester), 'Plan speichern');
    expect(account.plans.plans.single.mealType, MealType.breakfast);
  });

  testWidgets('AM10: text size 2.0: every word whole, "Verschieben" in a '
      'second row at the right end', (tester) async {
    await openPlan(tester, plannedHaferflocken());
    useScreen(tester, 2);
    await settle(tester);

    for (final (words, within) in [
      ('13. Dez.', whenText),
      ('Frühstück', whenText),
      ('Verschieben', whenPill),
    ]) {
      final text = paragraphOf(words, within: within);
      expectShownInFull(tester, text);
      expectNotClipped(tester, text, words);
      expectPartsOnOneLine(tester, text, [words]);
    }
    final text = tester.getRect(whenText);
    final button = tester.getRect(whenPill);
    // It does not fit beside "13. Dez." above "Frühstück" at this size.
    expect(button.top, greaterThanOrEqualTo(text.bottom - 0.5));
    expect(button.right, inInclusiveRange(360 - 48, 360));
    expect(tester.takeException(), isNull);
  });
}
