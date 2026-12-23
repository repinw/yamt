/// Readers of the values of a stored shopping list item. Each throws a
/// [FormatException] on a value of another type.
library;

import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// A stored string.
String shoppingStringValue(Object? value) {
  if (value is String) {
    return value;
  }
  throw FormatException('Expected a string but got: $value');
}

/// A stored string or nothing.
String? shoppingNullableStringValue(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  throw FormatException('Expected a nullable string but got: $value');
}

/// The stored link to a Vorrat item: its id and the image it showed.
ShoppingStockLink? shoppingStockValue(Object? itemId, Object? imageUrl) {
  final id = shoppingNullableStringValue(itemId);
  final image = shoppingNullableStringValue(imageUrl);
  if (id == null && image != null) {
    throw FormatException('Expected an item id with the image but got: $image');
  }
  return id == null ? null : (itemId: id, imageUrl: image);
}

/// Temporary compatibility, added in 3.11.1: removed in 3.14.0. A missing
/// field reads as an empty list; items from before `sources` have none.
List<String> shoppingStringListValue(Object? value) {
  if (value == null) {
    return const [];
  }
  if (value is List && value.every((entry) => entry is String)) {
    return List<String>.unmodifiable(value);
  }
  throw FormatException('Expected a list of strings but got: $value');
}

/// The stored recipe names; none when the field is not there.
List<String> shoppingRecipesValue(Object? value) =>
    value == null ? const [] : shoppingStringListValue(value);

/// A stored time as local time, or nothing.
DateTime? shoppingNullableTimeValue(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    return DateTime.parse(value).toLocal();
  }
  throw FormatException('Expected a nullable time but got: $value');
}

/// A stored truth value.
bool shoppingBoolValue(Object? value) {
  if (value is bool) {
    return value;
  }
  throw FormatException('Expected a bool but got: $value');
}

/// A stored whole number.
int shoppingIntValue(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  throw FormatException('Expected an int but got: $value');
}

/// A stored number.
double shoppingDoubleValue(Object? value) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Expected a double but got: $value');
}
