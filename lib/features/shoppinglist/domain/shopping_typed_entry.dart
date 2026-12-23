import 'package:yamt/features/shoppinglist/domain/shopping_line_split.dart';

final _times = RegExp(r'^([1-9]\d?)\s*[x×]\s+(.+)$');
final _count = RegExp(r'^[1-9]\d?$');
final _spaces = RegExp(r'\s+');

// A comma ends an item unless it is part of a number.
final _itemEnd = RegExp(r',(?<!\d,)|(?<=\d),(?!\d|$)');

/// Reads what the user typed: the product as the name, a count in front or at
/// the end as the quantity ("2 Milch", "Milch 2", "3x Milch"), and an amount
/// in front or at the end as the note ("500 g Hack", "Hack 500g"). Amounts
/// are the ones [splitShoppingLine] knows.
ShoppingLineSplit readShoppingTypedEntry(String input) {
  final front = _readFront(input.trim());
  if (front.note != null) return front;
  final words = front.name.split(_spaces);
  if (words.length < 2) return front;
  if (front.quantity == 1 && _count.hasMatch(words.last)) {
    return (
      name: words.sublist(0, words.length - 1).join(' '),
      note: null,
      quantity: int.parse(words.last),
    );
  }
  // An amount at the end is a number with at least one word of its own, or
  // glued to it. Put in front of the name it splits off like the amount of a
  // recipe line.
  for (var at = 1; at < words.length; at++) {
    if (at == words.length - 1 && !isGluedShoppingAmount(words[at])) continue;
    final name = words.sublist(0, at).join(' ');
    final end = splitShoppingLine('${words.sublist(at).join(' ')} $name');
    if (end.note != null && end.name == name) {
      return (
        name: name,
        note: end.note,
        quantity: front.quantity * end.quantity,
      );
    }
  }
  return front;
}

ShoppingLineSplit _readFront(String text) {
  final times = _times.firstMatch(text);
  if (times == null) return splitShoppingLine(text);
  final rest = splitShoppingLine(times.group(2)!);
  return (
    name: rest.name,
    note: rest.note,
    quantity: int.parse(times.group(1)!),
  );
}

/// The items of [input] that a comma has ended, and the `rest` still being
/// typed. A comma inside a number ("1,5") ends nothing.
({List<String> ended, String rest}) splitShoppingTypedItems(String input) {
  final parts = input.split(_itemEnd);
  final rest = parts.removeLast();
  return (ended: parts, rest: parts.isEmpty ? rest : rest.trimLeft());
}
