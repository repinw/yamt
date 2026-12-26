import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// P45: "Menge für dieses Kochen" has the keys of "Wiegen" (K41): the number is
// entered on the keypad, the phone's keyboard never opens. These helpers tap
// the keys of the open sheet: the keypad of `KochmodusKeypad` is a block of
// `FilledButton`s with the digit as their text and "⌫" as an icon.

/// The open sheet.
Finder get _sheet => find.byType(BottomSheet);

/// The key for [digit] of the keypad in the open sheet.
Finder amountDigitKey(int digit) => find.descendant(
  of: _sheet,
  matching: find.widgetWithText(FilledButton, '$digit'),
);

/// The key ⌫ of the keypad in the open sheet.
Finder get amountBackspaceKey => find.descendant(
  of: _sheet,
  matching: find.widgetWithIcon(FilledButton, Icons.backspace_rounded),
);

/// Taps the keys for the digits of [digits], one after the other.
Future<void> tapAmountDigits(WidgetTester tester, String digits) async {
  for (final char in digits.split('')) {
    // On a small phone with big text the keys can be below the fold.
    await tester.ensureVisible(amountDigitKey(int.parse(char)));
    await tester.pump();
    await tester.tap(amountDigitKey(int.parse(char)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Taps ⌫ [times] times.
Future<void> tapAmountBackspace(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(amountBackspaceKey, warnIfMissed: false);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Empties the number with ⌫.
Future<void> clearAmount(WidgetTester tester) => tapAmountBackspace(tester, 6);

/// The number the sheet shows: the digits of a text that is no key, or `''`.
String shownAmount(WidgetTester tester) {
  for (final element
      in find.descendant(of: _sheet, matching: find.byType(Text)).evaluate()) {
    final text = element.widget as Text;
    final data = text.data;
    if (data == null || !RegExp(r'^\d+$').hasMatch(data)) continue;
    final inKey = find
        .ancestor(of: find.byWidget(text), matching: find.byType(FilledButton))
        .evaluate()
        .isNotEmpty;
    if (!inKey) return data;
  }
  return '';
}

/// Whether the phone's keyboard is wanted: a text input in the open sheet.
bool amountSheetHasTextInput() => find
    .descendant(of: _sheet, matching: find.byType(EditableText))
    .evaluate()
    .isNotEmpty;

/// What [shownAmount] reads when no number is typed: nothing, or the "0" of
/// an empty keypad display.
final Matcher noAmountShown = anyOf(isEmpty, '0');
