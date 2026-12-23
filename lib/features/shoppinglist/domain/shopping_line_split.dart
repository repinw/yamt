/// A recipe line as the shopping list keeps it: the product as the name,
/// a bare count as the quantity, any other amount in front of it as the
/// note.
typedef ShoppingLineSplit = ({String name, String? note, int quantity});

final _count = RegExp(r'^[1-9]\d?$');

final _amount = RegExp(r'^(\d+([.,/]\d+)?|[½¼¾⅓⅔]|\d+-\d+)$');

/// Words of an amount that stand between the number and the product.
const _amountWords = {
  'g', 'kg', 'mg', 'ml', 'l', 'cl', 'dl', 'el', 'tl', 'msp', 'prise', //
  'prisen', 'stück', 'stk', 'dose', 'dosen', 'bund', 'zehe', 'zehen',
  'packung', 'packungen', 'pck', 'becher', 'glas', 'gläser', 'scheibe',
  'scheiben', 'tasse', 'tassen', 'handvoll', 'kleine', 'kleiner', 'kleines',
  'mittlere', 'mittlerer', 'mittleres', 'große', 'großer', 'großes', 'cup',
  'cups', 'tbsp', 'tsp', 'oz', 'lb', 'pinch', 'can', 'cans', 'clove',
  'cloves', 'small', 'medium', 'large', 'piece', 'pieces', 'gramm', 'liter',
  'milliliter', 'kilo', 'kilogramm', 'esslöffel', 'teelöffel', 'päckchen',
  'pkg', 'stange', 'stangen', 'blatt', 'blätter', 'würfel', 'flasche',
  'flaschen', 'zweig', 'zweige', 'messerspitze', 'tube', 'tuben', 'knolle',
  'knollen', 'kopf', 'köpfe', 'netz', 'beutel', 'tablespoon', 'tablespoons',
  'teaspoon', 'teaspoons', 'gram', 'grams', 'bunch', 'slice', 'slices',
};

final _fraction = RegExp(r'^(\d+/\d+|[½¼¾⅓⅔])$');

// A number with its word behind it and no space between, as in "200g".
final _glued = RegExp(r'^(\d+(?:[.,/]\d+)?|[½¼¾⅓⅔]|\d+-\d+)(\D.*)$');

bool _isAmountWord(String word) =>
    _amountWords.contains(word.toLowerCase().replaceAll('.', ''));

/// Whether [word] is a number written together with a word of an amount:
/// "200g", "1,5l". "7up" and "3,5%" are none.
bool isGluedShoppingAmount(String word) {
  final match = _glued.firstMatch(word);
  return match != null && _isAmountWord(match.group(2)!);
}

/// Puts the space into the glued amount at [at] of [words], if one is there.
void _unglue(List<String> words, int at) {
  if (at >= words.length || !isGluedShoppingAmount(words[at])) return;
  final match = _glued.firstMatch(words[at])!;
  words.replaceRange(at, at + 1, [match.group(1)!, match.group(2)!]);
}

/// The end of the number that starts at [from]: a fraction after it belongs
/// to it ("1 1/2", "2 ½").
int _numberEnd(List<String> words, int from) =>
    from + 1 < words.length && _fraction.hasMatch(words[from + 1])
    ? from + 2
    : from + 1;

/// Splits a recipe [line] into the product and the amount in front of it:
/// "2 Zwiebeln" is two of "Zwiebeln", "600 g Karotten" is "Karotten" with
/// the note "600 g", "1 mittlere Zwiebel" is "Zwiebel" with "1 mittlere". A
/// line without a leading amount stays the name whole; a line that is all
/// amount too. When a second amount with a word follows the first, the note
/// keeps both: "200 g 1 Packung Spaghetti" is "Spaghetti" with "200 g, 1
/// Packung". An amount may be written without a space ("200g Mehl"); the
/// note then reads with one.
ShoppingLineSplit splitShoppingLine(String line) {
  final whole = (name: line.trim(), note: null, quantity: 1);
  final words = line.trim().split(RegExp(r'\s+'));
  _unglue(words, 0);
  if (words.isEmpty || !_amount.hasMatch(words.first)) return whole;
  final starts = [0];
  var end = _numberEnd(words, 0);
  while (true) {
    while (end < words.length && _isAmountWord(words[end])) {
      end++;
    }
    _unglue(words, end);
    if (end >= words.length || !_amount.hasMatch(words[end])) break;
    final numberEnd = _numberEnd(words, end);
    if (numberEnd >= words.length || !_isAmountWord(words[numberEnd])) break;
    starts.add(end);
    end = numberEnd;
  }
  if (end == words.length) return whole;
  final name = words.sublist(end).join(' ');
  if (end == 1 && _count.hasMatch(words.first)) {
    return (name: name, note: null, quantity: int.parse(words.first));
  }
  // A bare count in front of a second amount is the quantity: "2 400 g
  // Dosen Tomaten" is two of "Tomaten" with "400 g Dosen".
  if (starts.length > 1 && starts[1] == 1 && _count.hasMatch(words.first)) {
    return (
      name: name,
      note: _amountNote(words, starts.sublist(1), end),
      quantity: int.parse(words.first),
    );
  }
  return (name: name, note: _amountNote(words, starts, end), quantity: 1);
}

/// The amounts that start at [starts] and end at [end], joined by a comma.
String _amountNote(List<String> words, List<int> starts, int end) {
  final amounts = [
    for (final (index, start) in starts.indexed)
      words
          .sublist(start, index + 1 < starts.length ? starts[index + 1] : end)
          .join(' '),
  ];
  return amounts.join(', ');
}
