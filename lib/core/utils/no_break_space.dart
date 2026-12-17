/// A space that never wraps to a new line.
const noBreakSpace = '\u00A0';

/// [text] with every space a no-break space, so it stays on one line: an
/// amount with its unit, a date, or the kcal of a food.
String keepTogether(String text) => text.replaceAll(' ', noBreakSpace);

final _numberAndWord = RegExp(r'(\d\.?) (?=\S)');

/// [text] typed by a person, with a no-break space after each number, so a
/// number never stands apart from its unit or month: "500 g", "24. Dez.".
String keepNumbersWithUnits(String text) => text.replaceAllMapped(
  _numberAndWord,
  (match) => '${match[1]}$noBreakSpace',
);
