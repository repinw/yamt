// G17 (look): in "Icon ändern" the scrolled grid keeps a fixed gap to the
// picture at the top left and to "Fertig".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../../../features/diary/acceptance/meal_views_harness.dart'
    show loadRealFonts;
import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

void main() {
  // The test font is so wide that the header text would wrap and hide that
  // the grid starts right at the picture.
  setUpAll(loadRealFonts);

  testWidgets('G17: scrolled, a gap stays between the picture and the grid '
      'and above "Fertig"; unscrolled the first row is no farther away than '
      'that gap', (tester) async {
    final world = await IconWorld.open(tester);
    // `apfel` stands in the first visible part, so the grid opens at the top
    // (E75): "unscrolled" below means that. A grid that opens scrolled to its
    // framed tile only keeps the gaps.
    await world.seed(
      tester,
      shopping: [shoppingEntry('Olivenöl', icon: 'apfel')],
    );
    await world.start(tester);
    await tester.longPress(find.byKey(ShoppingListPageKeys.tile('Olivenöl')));
    await settle(tester);
    await tester.tap(changePicture);
    await settle(tester);
    // A phone of 360 x 800 dp, on which the grid is longer than the sheet.
    tester.view
      ..physicalSize = const Size(720, 1600)
      ..devicePixelRatio = 2;
    await settle(tester);

    Finder below(Finder scope) =>
        find.descendant(of: scope, matching: find.byType(AppItemPicture));
    final picture = below(iconSheet).first;
    final firstTile = below(
      find.descendant(of: iconSheet, matching: find.byType(GridView)),
    ).first;
    final grid = find.descendant(
      of: iconSheet,
      matching: find.byKey(AppSheet.scrollKey),
    );
    final done = find.descendant(
      of: iconSheet,
      matching: find.byType(FilledButton),
    );

    final restDistance =
        tester.getRect(firstTile).top - tester.getRect(picture).bottom;
    await tester.drag(grid, const Offset(0, -107));
    await settle(tester);

    expect(
      tester.getRect(firstTile).top,
      lessThan(tester.getRect(grid).top),
      reason: 'setup: the grid scrolled the first row out',
    );
    final gap = tester.getRect(grid).top - tester.getRect(picture).bottom;
    expect(gap, greaterThan(0), reason: 'No tile touches the picture.');
    expect(
      restDistance,
      lessThanOrEqualTo(gap + 0.5),
      reason: 'Unscrolled, the first row stands no farther than the gap.',
    );
    expect(
      tester.getRect(done).top - tester.getRect(grid).bottom,
      greaterThan(0),
      reason: 'No tile touches "Fertig".',
    );
    await drain(tester);
  });
}
