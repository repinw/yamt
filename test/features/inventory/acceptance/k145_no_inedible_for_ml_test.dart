import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;

// Source: K145 in lib/features/inventory/CRITERIA.md (#1062, finding 36):
// "Nicht essbaren Anteil abziehen" (K118) shows only for food measured in
// grams. Which food has a peel is not guessed from its name (user rule: no
// word lists in matchers). Not tested here: "Orangensaft" from the search
// measured in ml, and an entry that already has an inedible share (they need
// a search server fixture in ml and a diary entry with a share).

void main() {
  setUpAll(loadAppFonts);

  const label = 'Nicht essbaren Anteil abziehen';

  testWidgets('K145: Vorrat "Milch", 1000 ml: the line is not shown', (
    tester,
  ) async {
    phone(tester);
    await openItemPage(tester, milch(left: 1000));
    expect(find.text(label), findsNothing);
  });

  testWidgets('K145: Vorrat "Banane" in grams: shown, as today', (
    tester,
  ) async {
    phone(tester);
    await openItemPage(tester, stockFood('Banane', id: 'banane'));
    expect(find.text(label), findsOneWidget);
  });

  testWidgets('K145: Vorrat "Speisequark" in grams: shown, no guess by '
      'name', (tester) async {
    phone(tester);
    await openItemPage(tester, stockFood('Speisequark', id: 'quark'));
    expect(find.text(label), findsOneWidget);
  });
}
