// K84 (Look): the bar of places and the switch "Schritt | Zutaten" are lower
// than before, the text of the bar is smaller, and every place and every half
// of the switch keeps a touch area of at least 48 high. "Schritt 1 von 4"
// stays beside the switch. Before 2026-12-25 a place and a half of the switch
// were 48 high and their text had the size of a button label.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_view_switch.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The size of a button label of the theme: the size the text had before.
  double labelSize(WidgetTester tester, Finder text) =>
      Theme.of(tester.element(text)).textTheme.labelLarge!.fontSize!;

  double sizeOf(WidgetTester tester, Finder text) => tester
      .renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)).first,
      )
      .text
      .style!
      .fontSize!;

  // The visible plate behind a text: the nearest material around it.
  double plateHeight(WidgetTester tester, Finder text) => tester
      .getSize(find.ancestor(of: text, matching: find.byType(Material)).first)
      .height;

  for (final label in ['Bereitlegen', 'Utensilien', '4', 'Portionen']) {
    testWidgets('K84: the place "$label" is lower than 48, its text smaller, '
        'and a tap 23 above or below its middle still chooses it', (
      tester,
    ) async {
      await openExample(tester, harness, at: 3, width: 411);
      await tester.ensureVisible(place(label));
      await tester.pump();

      expect(
        plateHeight(tester, place(label)),
        lessThan(48),
        reason: 'the bar is lower than before',
      );
      expect(
        sizeOf(tester, place(label)),
        lessThan(labelSize(tester, place(label))),
        reason: 'the text of the bar is smaller',
      );
      final middle = tester.getCenter(place(label));
      for (final dy in [-23.0, 23.0]) {
        // Choose another place first, so the tap has an effect to see.
        await tapPlace(tester, harness, label == '4' ? 'Utensilien' : '4');
        await tester.ensureVisible(place(label));
        await tester.pump();
        await tester.tapAt(
          Offset(tester.getCenter(place(label)).dx, middle.dy + dy),
        );
        await harness.idle(tester);
        expect(isMarked(tester, label), isTrue, reason: 'a tap at $dy');
      }
    });
  }

  testWidgets('K84: K49 still holds: every place is a whole word', (
    tester,
  ) async {
    await openExample(tester, harness, at: 3, width: 360);

    expect(tester.takeException(), isNull);
    expect(barPlaces(tester).first, 'Bereitlegen');
    expect(barPlaces(tester).last, 'Portionen');
  });

  for (final (name, key) in [
    ('Schritt', KochmodusViewSwitch.stepKey),
    ('Zutaten', KochmodusViewSwitch.ingredientsKey),
  ]) {
    testWidgets('K84: the half "$name" of the switch has a lower plate and '
        'smaller text', (tester) async {
      await openExample(tester, harness, at: 3, width: 411);
      final text = find.descendant(
        of: find.byKey(key),
        matching: find.text(name),
      );

      expect(
        plateHeight(tester, text),
        lessThan(40),
        reason: 'the visible plate is lower than before (40)',
      );
      expect(
        sizeOf(tester, text),
        lessThan(labelSize(tester, text)),
        reason: 'the text is smaller',
      );
    });
  }

  for (final dy in [-23.0, 23.0]) {
    testWidgets('K84: a tap $dy from the middle of "Zutaten" opens the list, '
        'and from "Schritt" goes back', (tester) async {
      await openExample(tester, harness, at: 3, width: 411);
      final list = find.byKey(KochmodusViewSwitch.ingredientsKey);
      final back = find.byKey(KochmodusViewSwitch.stepKey);

      await tester.tapAt(tester.getCenter(list) + Offset(0, dy));
      await harness.idle(tester);
      expect(find.text('Zutat dazu'), findsOneWidget);

      await tester.tapAt(tester.getCenter(back) + Offset(0, dy));
      await harness.idle(tester);
      expect(find.text('Zutat dazu'), findsNothing);
    });
  }

  testWidgets('K84: "Schritt 4 von 7" stays beside the switch', (tester) async {
    // The app theme: the test font is wider than any phone shows.
    await openLook(tester, harness, at: 3);

    final progress = tester.getCenter(find.text('Schritt 4 von 7'));
    final switchBox = tester.getRect(find.byKey(KochmodusViewSwitch.stepKey));
    expect(progress.dy, inInclusiveRange(switchBox.top, switchBox.bottom));
    expect(progress.dx, lessThan(switchBox.left));
  });
}
