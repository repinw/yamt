/// A recipe line for the shopping list: its `text` as the page shows it, and
/// the count of `pieces` when the recipe says the line in pieces, `null`
/// otherwise (grams, ml, a line typed by hand).
typedef ShoppingRecipeLine = ({String text, int? pieces});
