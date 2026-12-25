import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Keys of the window "Welches nimmst du?" for tests outside the p13 to p32
// acceptance tests (their own finders are in acceptance/p13_pick_harness).

/// The row of the Vorrat food [itemId] in the window.
ValueKey<String> pickRowKey(String itemId) =>
    ValueKey<String>('search_row_own_$itemId');

/// The search field of the window.
const pickSearchFieldKey = Key('product_search_hub_search_field');

/// The window itself.
const pickWindowKey = ValueKey<String>('kochmodus-pick-sheet');

/// A text as the user reads it: the no-break spaces of the app (K20) count
/// as plain spaces.
Finder textRead(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ?? widget.textSpan?.toPlainText() ?? '').replaceAll(
            RegExp(r'\s+'),
            ' ',
          ) ==
          text,
  description: 'the text "$text"',
);
