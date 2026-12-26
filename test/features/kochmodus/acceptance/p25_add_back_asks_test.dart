import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart' show stored;
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'p13_pick_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K41 and P25: "Doch dazugeben" on a line that was left out and that the
// cooking no longer knows (it is stored as left out, with no pick) asks
// "Welches nimmst du?"; the app never picks the food. A weight typed on such
// a line is stored together with the pick.

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open()
      ..extraOverrides = pickSearchOverrides(const PickSeams());
  });

  Future<void> open(WidgetTester tester) => openLines(
    tester,
    harness,
    lines: const ['400 g Hack'],
    foods: const ['Hack'],
    settlements: const [LineIgnored()],
    stock: [macroFood('hack', 'Hack', 2000)],
  );

  final sheet = find.byType(BottomSheet);
  Finder inSheet(Finder finder) => find.descendant(of: sheet, matching: finder);

  Future<void> tapTile(WidgetTester tester) async {
    await tester.tap(find.byKey(tileKey('line-0')));
    await harness.idle(tester);
  }

  testWidgets('K41: "Doch dazugeben" on a stored left-out line asks '
      '"Welches nimmst du?" and picks nothing itself', (tester) async {
    await open(tester);
    await tapTile(tester);

    // K81: "Doch dazugeben" stands behind "Optionen".
    await tapLineEntry(tester, harness, 'Doch dazugeben');

    expect(find.byKey(pickSheetKey), findsOneWidget);
    expect(find.byKey(pickWindowKey), findsWidgets);
    final run = await stored(tester, harness);
    expect(run.lineOf('line-0')!.settlement, isA<LineIgnored>());
    expect(run.reservations, isEmpty);
  });

  testWidgets('K41: the pick of the window brings the line back with the '
      'food I chose', (tester) async {
    await open(tester);
    await tapTile(tester);
    // K81: "Doch dazugeben" stands behind "Optionen".
    await tapLineEntry(tester, harness, 'Doch dazugeben');

    await tester.tap(pickOwn('hack').first);
    await harness.idle(tester);

    final run = await stored(tester, harness);
    final settlement = run.lineOf('line-0')!.settlement;
    expect(settlement, isA<LineAssigned>());
    expect((settlement as LineAssigned).takes.single.itemId, 'hack');
  });

  testWidgets('K41: closing the window changes nothing', (tester) async {
    await open(tester);
    await tapTile(tester);
    // K81: "Doch dazugeben" stands behind "Optionen".
    await tapLineEntry(tester, harness, 'Doch dazugeben');

    await tester.tapAt(const Offset(10, 10));
    await harness.idle(tester);

    expect(find.byKey(pickSheetKey), findsNothing);
    final run = await stored(tester, harness);
    expect(run.lineOf('line-0')!.settlement, isA<LineIgnored>());
  });

  testWidgets('K41: a weight typed on the left-out line and taken over asks '
      '"Welches nimmst du?", and the pick is stored with that weight', (
    tester,
  ) async {
    await open(tester);
    await tapTile(tester);
    for (final digit in [2, 5, 0]) {
      await tester.tap(inSheet(find.text('$digit')));
      await tester.pump();
    }
    await tester.tap(inSheet(find.text('250 g übernehmen')));
    await harness.idle(tester);
    expect(find.byKey(pickSheetKey), findsOneWidget);

    await tester.tap(pickOwn('hack').first);
    await harness.idle(tester);

    final line = (await stored(tester, harness)).lineOf('line-0')!;
    expect(line.settlement, isA<LineAssigned>());
    expect(line.weighed, 250);
  });
}
