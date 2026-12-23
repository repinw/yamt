// U21: one drawn pot is the icon of the utensils.
import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_header_tool.dart';
import 'package:yamt/core/widgets/home_shell_menu_button.dart';
import 'package:yamt/features/home/presentation/widgets/home_menu_panel.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_cover.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensils_button.dart';

import '../../home/acceptance/acceptance_harness.dart' as home;
import 'acceptance_harness.dart';
import 'photo_http.dart';
import 'sheet_harness.dart';
import 'tile_harness.dart';

/// The one drawn icon in [place]; it has the size and the colour of the place,
/// and neither of the icons used before stands there.
SvgPicture _pot(WidgetTester tester, Finder place) {
  expect(
    find.descendant(
      of: place,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Icon &&
            (widget.icon == Icons.takeout_dining_rounded ||
                widget.icon == Icons.soup_kitchen_rounded),
      ),
    ),
    findsNothing,
    reason: 'no box icon and no other pot icon',
  );
  final drawing = find.descendant(
    of: place,
    matching: find.byType(SvgPicture),
    matchRoot: true,
  );
  expect(drawing, findsOneWidget, reason: 'the drawn pot');
  final theme = IconTheme.of(tester.element(drawing));
  expect(tester.getSize(drawing), Size.square(theme.size!));
  final picture = tester.widget<SvgPicture>(drawing);
  expect(
    picture.colorFilter,
    ColorFilter.mode(theme.color!, BlendMode.srcIn),
    reason: 'one colour, the one of the place',
  );
  return picture;
}

void main() {
  testWidgets('U21: header button, tile and cover show the same drawn pot', (
    tester,
  ) async {
    final setup = await createSetup(tester);

    await openPage(
      tester,
      setup,
      rootBuilder: () => const Scaffold(body: KitchenUtensilsButton()),
    );
    final header = _pot(tester, find.byType(HomeHeaderTool));

    await openPage(
      tester,
      setup,
      rootBuilder: () =>
          const Scaffold(body: KitchenUtensilCover(label: '', size: 64)),
    );
    final cover = _pot(tester, find.byType(KitchenUtensilCover));

    await seedTile(
      tester,
      setup,
      id: 'c',
      name: 'Kleiner Topf',
      grams: 742,
      withPhoto: false,
    );
    await openPage(tester, setup);
    final tile = _pot(tester, potIcons());

    expect(cover.bytesLoader, header.bytesLoader, reason: 'the same pot');
    expect(tile.bytesLoader, header.bytesLoader, reason: 'the same pot');
  });

  testWidgets('U21: the menu entry "Utensilien" shows the drawn pot', (
    tester,
  ) async {
    await home.pumpHomeShell(tester);
    await home.tapAndSettle(tester, find.byKey(HomeShellMenuButton.buttonKey));

    _pot(tester, find.byKey(HomeMenuPanel.kitchenUtensilsTileKey));
  });

  testWidgets('U21: while a photo loads, the tile and the square of the '
      'sheet show the same drawn pot, no general picture icon', (tester) async {
    final setup = await createSetup(tester);
    await openPage(
      tester,
      setup,
      rootBuilder: () => const Scaffold(body: KitchenUtensilsButton()),
    );
    final header = _pot(tester, find.byType(HomeHeaderTool));

    await seedTile(tester, setup, id: 'a', name: 'Sieb', grams: 300);
    photoGate = Completer<void>();
    await openPage(tester, setup);

    final tile = _pot(tester, potIcons());
    expect(tile.bytesLoader, header.bytesLoader, reason: 'the same pot');
    expect(generalPictureIcon(), findsNothing);

    await openEditSheet(tester, name: 'Sieb');
    final inSheet = find.descendant(of: photoSquare(), matching: potIcons());
    final sheet = _pot(tester, inSheet);
    expect(sheet.bytesLoader, header.bytesLoader, reason: 'the same pot');
    expect(
      find.descendant(of: photoSquare(), matching: generalPictureIcon()),
      findsNothing,
      reason: 'no general picture icon in the square while it loads',
    );
  });

  testWidgets('U21: the empty square of "Utensil hinzufügen" shows the same '
      'drawn pot', (tester) async {
    final setup = await createSetup(tester);
    await openPage(
      tester,
      setup,
      rootBuilder: () => const Scaffold(body: KitchenUtensilsButton()),
    );
    final header = _pot(tester, find.byType(HomeHeaderTool));

    await openPage(tester, setup);
    await openAddSheet(tester);

    final sheet = _pot(
      tester,
      find.descendant(of: photoSquare(), matching: potIcons()),
    );
    expect(sheet.bytesLoader, header.bytesLoader, reason: 'the same pot');
  });
}
