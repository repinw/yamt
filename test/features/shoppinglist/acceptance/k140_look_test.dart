// Source: K140 (Look) of lib/features/shoppinglist/CRITERIA.md: no underlined
// field in "Regelmäßig kaufen", and the picked pick looks like the picked
// recipe chip of K112. The tests check the decision: what is drawn (fill and
// border of the chip), the decoration in effect (underline border or text
// underline), never dp values or color codes. Not tested (phone only): the
// colors in light and dark mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'regular_purchase_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K140: "Andere" picked, I tap the number of days: no field is '
      'drawn with only a line under the text', (tester) async {
    await openRegularWindow(tester, [storedEntry('Butter')]);
    await tapPick(tester, 'Andere');

    expect(underlinedThings(tester), isEmpty, reason: 'before typing');
    await tester.tap(daysNumber.first);
    await settle(tester);

    expect(
      inWindow(find.byType(EditableText)),
      findsOneWidget,
      reason: 'the number can be typed',
    );
    expect(underlinedThings(tester), isEmpty, reason: 'while I type');
  });

  testWidgets('K140: the date is not underlined', (tester) async {
    await openRegularWindow(tester, [storedEntry('Butter')]);

    expect(dateShown(tester), isNotNull);
    expect(underlinedThings(tester), isEmpty);
    expect(inWindow(find.textContaining('Erstmals am')), findsNothing);
  });

  testWidgets('K140: the picked pick looks like the picked recipe chip, the '
      'others like a chip that is not picked', (tester) async {
    await pumpListPage(
      tester,
      stored: [
        storedEntry('Hackfleisch', recipes: ['Lasagne']),
        storedEntry('Zahnpasta'),
      ],
      now: regularToday,
    );
    await tapAndSettle(tester, keyed('shopping_list_recipe_chip_Lasagne'));
    final pickedChip = await paintedAround(
      tester,
      find.descendant(
        of: keyed('shopping_list_recipe_chip_Lasagne'),
        matching: find.text('Lasagne'),
      ),
    );
    final plainChip = await paintedAround(
      tester,
      find.descendant(
        of: keyed('shopping_list_recipe_chip_all'),
        matching: find.text('Alles'),
      ),
    );
    expect(
      pickedChip.inside,
      isNot(pickedChip.outside),
      reason: 'the picked recipe chip is filled',
    );

    await openEntrySheet(tester, 'Hackfleisch');
    await tapRegularRow(tester);
    expect(regularWindow, findsOneWidget);

    final picked = await paintedAround(
      tester,
      inWindow(find.text('Jede Woche')),
    );
    expect(
      picked.inside,
      isNot(picked.outside),
      reason: 'the picked pick is filled, like the picked recipe chip',
    );
    expect(picked.inside, pickedChip.inside, reason: 'the same fill');
    for (final other in ['Alle 2 Wochen', 'Alle 4 Wochen', 'Andere']) {
      final look = await paintedAround(tester, inWindow(find.text(other)));
      expect(
        look.inside == look.outside,
        plainChip.inside == plainChip.outside,
        reason: '"$other" is filled like a chip that is not picked is',
      );
    }
  });

  testWidgets('K140: the title keeps clear of the drag handle, and "Speichern" '
      'has the room above it of the details sheet', (tester) async {
    await pumpListPage(
      tester,
      stored: [storedEntry('Butter')],
      now: regularToday,
    );
    await openEntrySheet(tester, 'Butter');
    final detailsRoom =
        tester.getTopLeft(keyed('shopping_list_sheet_done')).dy -
        tester.getRect(find.text('Von der Liste nehmen')).bottom;
    await tapRegularRow(tester);

    final handle = tester.getRect(find.byKey(AppSheet.handleKey));
    final sheetTop = tester.getTopLeft(regularWindow).dy;
    final titleTop = tester
        .getTopLeft(inWindow(find.text('Regelmäßig kaufen')))
        .dy;
    expect(
      titleTop - handle.bottom,
      greaterThanOrEqualTo(handle.top - sheetTop),
    );

    final row = tester.getRect(
      find.ancestor(
        of: inWindow(find.text('Zum ersten Mal')),
        matching: find.byType(ListTile),
      ),
    );
    final save = tester.getRect(
      find.ancestor(
        of: inWindow(find.text('Speichern')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(save.top - row.bottom, closeTo(detailsRoom, 6));
  });

  testWidgets('K140: at text size 2.0 the date stands below "Zum ersten Mal"', (
    tester,
  ) async {
    await openRegularWindow(
      tester,
      [storedEntry('Butter')],
      width: 360,
      height: 780,
      textScale: 2,
    );

    final title = tester.getRect(inWindow(find.text('Zum ersten Mal')));
    final date = tester.getRect(inWindow(find.textContaining('Dez.')));
    expect(date.top, greaterThanOrEqualTo(title.bottom));
  });
}
