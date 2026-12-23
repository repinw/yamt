/// One product read from an imported list.
class ShoppingImportLine {
  /// Creates a line.
  const new({required this.name, required this.quantity, this.note});

  /// The product name, trimmed and never empty.
  final String name;

  /// How many to buy, at least one.
  final int quantity;

  /// An amount or remark that is not a count, such as "500 g".
  final String? note;

  /// This line with [name].
  ShoppingImportLine withName(String name) =>
      ShoppingImportLine(name: name, quantity: quantity, note: note);
}

/// What the reader found in an imported list: the products and the lines
/// that are not a product.
class ShoppingImportReading {
  /// Creates a reading.
  const new({required this.lines, required this.skipped});

  /// Reads the answer of the import template:
  /// `{"items": [{"name", "quantity", "note"?}], "skipped": [...]}`. The
  /// template also names a shelf per item, which is ignored: there are none.
  /// Throws a [FormatException] on any other shape.
  factory fromJson(Object? json) {
    if (json case {
      'items': final List<Object?> items,
      'skipped': final List<Object?> skipped,
    }) {
      return ShoppingImportReading(
        lines: [for (final item in items) _lineFromJson(item)],
        skipped: [
          for (final line in skipped)
            if (line is String) line else throw _wrongShape('skipped', line),
        ],
      );
    }
    throw _wrongShape('reading', json);
  }

  /// The products, in the order of the list.
  final List<ShoppingImportLine> lines;

  /// The lines that are not a product, as written.
  final List<String> skipped;
}

/// How many lines of a pasted list hold something.
int shoppingImportLineCount(String text) =>
    text.split('\n').where((line) => line.trim().isNotEmpty).length;

ShoppingImportLine _lineFromJson(Object? json) {
  if (json case {'name': final String name, 'quantity': final int quantity}
      when name.trim().isNotEmpty && quantity >= 1) {
    // The template marks the note optional, so it may be left out.
    final note = json['note'];
    if (note is! String?) throw _wrongShape('note', note);
    final trimmedNote = note?.trim();
    return ShoppingImportLine(
      name: name.trim(),
      quantity: quantity,
      note: trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
    );
  }
  throw _wrongShape('item', json);
}

FormatException _wrongShape(String what, Object? value) =>
    FormatException('Unexpected shopping import $what: $value');
