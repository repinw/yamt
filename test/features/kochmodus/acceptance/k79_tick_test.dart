// K79: on "Bereitlegen" a tap on the picture ticks the line off, as an
// optional checklist that is kept only while the page stays open.
import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'line_menu_harness.dart';
import 'prep_tiles_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // What a screen reader says of the picture of "250 g Hörnchennudeln".
  Finder ready(String line, {bool on = true}) => find.bySemanticsLabel(
    on ? '$line, liegt bereit' : '$line, liegt nicht bereit',
  );
  const noodles = '250 g Hörnchennudeln';

  Future<void> tick(WidgetTester tester, int line) async {
    await tester.ensureVisible(prepPicture(line));
    await tester.tap(prepPicture(line));
    await harness.idle(tester);
  }

  testWidgets('K79: by default not ticked; a tap on the picture ticks it, '
      'another tap undoes it', (tester) async {
    await openPrep(tester, harness);
    expect(ready(noodles, on: false), findsOneWidget);
    expect(ready(noodles), findsNothing);

    await tick(tester, 1);
    expect(ready(noodles), findsOneWidget);
    expect(ready(noodles, on: false), findsNothing);

    await tick(tester, 1);
    expect(ready(noodles, on: false), findsOneWidget);
  });

  testWidgets('K79: the picture is a switch', (tester) async {
    await openPrep(tester, harness);

    final off = tester.getSemantics(ready(noodles, on: false));
    expect(off.flagsCollection.isToggled, Tristate.isFalse);
    await tick(tester, 1);
    final on = tester.getSemantics(ready(noodles));
    expect(on.flagsCollection.isToggled, Tristate.isTrue);
  });

  testWidgets('K79: a tap on the picture opens no sheet and no menu', (
    tester,
  ) async {
    await openPrep(tester, harness);

    await tick(tester, 1);

    expect(find.byType(BottomSheet), findsNothing);
    expect(lineMenu, findsNothing);
  });

  testWidgets('K79: the tick stays after step 1 and back to "Bereitlegen"', (
    tester,
  ) async {
    await openPrep(tester, harness);
    await tick(tester, 1);

    await tapPlace(tester, harness, '1');
    expect(onMise, findsNothing);
    await tapPlace(tester, harness, 'Bereitlegen');

    expect(ready(noodles), findsOneWidget);
  });

  testWidgets('K79: the tick is gone after closing and reopening the page, '
      'and it is not stored with the cooking', (tester) async {
    final id = await openPrep(tester, harness);
    final before = await stored(tester, harness);

    await tick(tester, 1);
    expect(await stored(tester, harness), before);

    // Close the cooking page, then open it again.
    harness.router.pop();
    await harness.idle(tester);
    unawaited(harness.router.push<void>(AppRoutes.homeCookRunPath(id)));
    await harness.idle(tester);

    expect(ready(noodles, on: false), findsOneWidget);
  });

  testWidgets('K79: "Alles liegt bereit" works with any ticks and changes '
      'nothing in the cooking', (tester) async {
    await openPrep(tester, harness);
    await tick(tester, 1);
    await tick(tester, 2);
    final before = await stored(tester, harness);

    await tapText(tester, harness, 'Alles liegt bereit');

    expect(onMise, findsNothing);
    final after = await stored(tester, harness);
    expect(after.lines, before.lines);
  });

  testWidgets('K79: a left-out line has no circle and a tap on its picture '
      'does nothing', (tester) async {
    await openPrep(tester, harness);
    const kuemmel = '1 TL Kümmel';
    expect(ready(kuemmel), findsNothing);
    expect(ready(kuemmel, on: false), findsNothing);

    await tick(tester, 9);

    expect(ready(kuemmel), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('K79: leaving out a ticked line removes its tick, and after '
      '"Doch dazugeben" it is not ticked', (tester) async {
    await openPrep(tester, harness);
    await tick(tester, 1);

    await openLineMenuOnMise(tester, harness, 'line-1');
    await tapLineEntry(tester, harness, 'Weglassen');
    expect(ready(noodles), findsNothing);
    expect(ready(noodles, on: false), findsNothing);

    await openLineMenuOnMise(tester, harness, 'line-1');
    await tapLineEntry(tester, harness, 'Doch dazugeben');

    expect(ready(noodles, on: false), findsOneWidget);
    expect(ready(noodles), findsNothing);
  });

  testWidgets('K79: a line that says "nicht gewogen" can be ticked', (
    tester,
  ) async {
    await openPrep(tester, harness);
    const sugar = '1 Prise(n) Zucker';
    expect(ready(sugar, on: false), findsOneWidget);

    await tick(tester, 7);

    expect(ready(sugar), findsOneWidget);
  });
}
