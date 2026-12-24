import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';

/// The plain food picked in "Produkt ersetzen" (K72), which only "Ersetzen"
/// of the replace bar takes. A change of the search text drops it, so nothing
/// is replaced by a food that no longer shows.
class ProductSearchReplacePick extends ValueNotifier<ProductSearchRow?> {
  /// Creates the pick of the search typed into [_search].
  new(this._search) : _text = _search.text, super(null) {
    _search.addListener(_dropOnNewText);
  }

  final TextEditingController _search;
  String _text;

  /// Picks the food of [row], or drops it when it is picked already.
  void toggle(ProductSearchRow row) => value = value?.id == row.id ? null : row;

  // The controller also tells about the cursor, which changes no text.
  void _dropOnNewText() {
    if (_search.text == _text) return;
    _text = _search.text;
    value = null;
  }

  @override
  void dispose() {
    _search.removeListener(_dropOnNewText);
    super.dispose();
  }
}
