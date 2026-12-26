// The options of a line (K80, K81). "Weglassen", "Doch dazugeben" and "Nicht
// wiegen" stand in the menu of the line, not under the keypad: from the sheet
// "Wiegen" through its button "Optionen", on "Bereitlegen" through a tap on the
// text of the tile. Every test that chooses one of them goes through here, so
// a later change of the way happens in one place.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_menu_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_prep_tiles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../presentation/kochmodus_cooking_harness.dart';

/// The menu of a line.
Finder get lineMenu => find.byType(KochmodusLineMenuSheet);

/// [finder] inside the menu of a line.
Finder inLineMenu(Finder finder) =>
    find.descendant(of: lineMenu, matching: finder);

/// The button "Optionen" of the sheet "Wiegen".
Finder get weighOptions => find.byKey(KochmodusWeighSheet.optionsKey);

/// Key of "Austauschen" in the menu of a line (the builder names it
/// `KochmodusLineMenuSheet.swapKey`).
const lineSwapKey = ValueKey<String>('kochmodus-line-swap');

/// Key of "Doch wiegen" in the menu of a line (the builder names it
/// `KochmodusLineMenuSheet.weighAgainKey`).
const lineWeighAgainKey = ValueKey<String>('kochmodus-line-weigh-again');

/// The entry of the menu that [text] names: "Menge ändern", "Austauschen",
/// "Nicht wiegen" or "Doch wiegen" (one place, says either), and "Weglassen"
/// or "Doch dazugeben" (one entry that says either).
Finder lineEntry(String text) => find.byKey(switch (text) {
  'Menge ändern' => KochmodusLineMenuSheet.changeAmountKey,
  'Austauschen' => lineSwapKey,
  'Nicht wiegen' => KochmodusLineMenuSheet.notWeighedKey,
  'Doch wiegen' => lineWeighAgainKey,
  'Weglassen' || 'Doch dazugeben' => KochmodusLineMenuSheet.leaveOutKey,
  _ => throw ArgumentError('no entry "$text" in the menu of a line'),
});

/// Opens the menu of the line [lineId] on "Bereitlegen": a tap on its text.
Future<void> openLineMenuOnMise(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String lineId,
) async {
  final text = find.byKey(KochmodusPrepTiles.textKey(lineId));
  expect(text, findsOneWidget, reason: 'the text of the tile "$lineId"');
  await tester.ensureVisible(text);
  await tester.pump();
  await tester.tap(text);
  await harness.idle(tester);
  expect(lineMenu, findsOneWidget, reason: 'the menu of "$lineId" opens');
}

/// Opens "Wiegen" of the line [lineId] on "Bereitlegen": its menu, then
/// "Menge ändern".
Future<void> openWeighOnMise(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String lineId,
) async {
  await openLineMenuOnMise(tester, harness, lineId);
  await tapLineEntry(tester, harness, 'Menge ändern');
}

/// Opens the menu from the sheet "Wiegen": a tap on "Optionen".
Future<void> openWeighOptions(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async {
  expect(weighOptions, findsOneWidget, reason: 'the button "Optionen"');
  await tester.tap(weighOptions);
  await harness.idle(tester);
  expect(lineMenu, findsOneWidget, reason: 'the menu opens over "Wiegen"');
}

/// Taps the entry [text] of the menu of a line. When only the sheet "Wiegen"
/// is open, it opens the menu through "Optionen" first.
Future<void> tapLineEntry(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String text,
) async {
  if (lineMenu.evaluate().isEmpty) await openWeighOptions(tester, harness);
  expect(
    inLineMenu(find.text(text)),
    findsOneWidget,
    reason: 'the entry "$text"',
  );
  await tester.tap(lineEntry(text));
  await harness.idle(tester);
}

/// Whether the menu of a line offers [text].
bool offers(String text) => inLineMenu(find.text(text)).evaluate().isNotEmpty;

/// The tile of the line `line-[i]` on "Bereitlegen".
Finder prepTile(int i) => find.byKey(KochmodusPrepTiles.tileKey('line-$i'));

/// The picture of the tile of the line `line-[i]` on "Bereitlegen": a tap on it
/// ticks the line off.
Finder prepPicture(int i) =>
    find.byKey(KochmodusPrepTiles.pictureKey('line-$i'));

/// The text of the tile of the line `line-[i]` on "Bereitlegen": a tap on it
/// opens the menu.
Finder prepText(int i) => find.byKey(KochmodusPrepTiles.textKey('line-$i'));

/// Every tile on "Bereitlegen".
Finder get allPrepTiles {
  final tile = KochmodusPrepTiles.tileKey('').value;
  final parts = [
    KochmodusPrepTiles.pictureKey('').value,
    KochmodusPrepTiles.textKey('').value,
  ];
  return find.byWidgetPredicate((widget) {
    final key = widget.key;
    return key is ValueKey<String> &&
        key.value.startsWith(tile) &&
        !parts.any(key.value.startsWith);
  }, description: 'a tile on "Bereitlegen"');
}

/// That the sheet "Wiegen" offers "Optionen" and none of the entries of that
/// menu itself under its keypad (K81).
void expectOptionsBehindButton() {
  expect(weighOptions, findsOneWidget, reason: 'the button "Optionen"');
  for (final text in ['Weglassen', 'Doch dazugeben', 'Nicht wiegen']) {
    expect(
      find.descendant(
        of: find.byType(KochmodusWeighSheet),
        matching: find.text(text),
      ),
      findsNothing,
      reason: '"$text" does not stand under the keypad',
    );
  }
}
