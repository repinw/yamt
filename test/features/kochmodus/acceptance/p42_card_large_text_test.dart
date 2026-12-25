// P42 (Look): the card at large text and 320 dp, in light and dark: whole
// words, no ellipsis, 48 dp buttons, the end screen scrolls to the whole card.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeData;

import '../presentation/kochmodus_cooking_harness.dart';
import 'p33_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  for (final scale in [1.3, 2.0]) {
    for (final (mode, theme) in [
      ('light', ThemeData.light()),
      ('dark', ThemeData.dark()),
    ]) {
      testWidgets('P42: text scale $scale, 320 dp, $mode: the card is whole', (
        tester,
      ) async {
        await openEnd(
          tester,
          harness,
          changedRun(),
          width: 320,
          textScale: scale,
          theme: theme,
        );
        await finishCooking(tester, harness);

        final card = find.byKey(versionCardKey);
        await tester.ensureVisible(find.byKey(versionSkipKey));
        await harness.idle(tester);
        for (final text in [
          'Als Fassung merken?',
          'Hack 400 statt 500 g · ohne Kümmel',
          'Das Original bleibt, wie es ist.',
          'Merken',
          'Nur dieses Mal',
        ]) {
          expect(inKey(versionCardKey, text), findsOneWidget, reason: text);
        }
        for (final text in tester.widgetList<Text>(
          find.descendant(of: card, matching: find.byType(Text)),
        )) {
          expect(text.overflow, isNot(TextOverflow.ellipsis));
          expect(text.maxLines, isNull);
        }
        for (final key in [versionKeepKey, versionSkipKey]) {
          expect(
            tester.getSize(find.byKey(key)).height,
            greaterThanOrEqualTo(48),
          );
        }
        await tester.ensureVisible(find.text('Zum Kochbuch'));
        await harness.idle(tester);
        expect(find.text('Zum Kochbuch'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('P42: the sheet scrolls when it is higher than the screen', (
    tester,
  ) async {
    await openEnd(tester, harness, changedRun(), width: 320, textScale: 2);
    await finishCooking(tester, harness);

    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));

    expect(find.byKey(saveSheetKey), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(saveSheetKey),
        matching: find.byType(Scrollable),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });
}
