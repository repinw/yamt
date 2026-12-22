import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';

/// The Vorrat item that an entry, a suggestion or a plan need comes from, and
/// the image that item showed last, as the feature that owns the Vorrat
/// knows them. The image is null when the item has none.
typedef ShoppingStockLink = ({String itemId, String? imageUrl});

/// Defines shopping list item.
class ShoppingListItem {
  /// The shopping list item.
  const new({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.normalizedBrand,
    required this.quantity,
    required this.estimatedUnitPrice,
    this.brand,
    this.note,
    this.plannedFor,
    this.stock,
    this.icon,
    this.sources = const [],
    this.isFavorite = false,
    this.isArchived = false,
    this.isDone = false,
    this.repeatEveryDays = 0,
    this.repeatQuantity = 1,
    this.nextDueDate,
    this.isPrivate = false,
  });

  /// Creates a [ShoppingListItem] for from json. [isPrivate] tells where the
  /// document was stored; it is not part of the document.
  factory fromJson(Map<String, dynamic> json, {bool isPrivate = false}) {
    return ShoppingListItem(
      id: _stringValue(json['id']),
      name: _stringValue(json['name']),
      brand: _nullableStringValue(json['brand']),
      note: _nullableStringValue(json['note']),
      plannedFor: shoppingPlannedMealFromJson(json['planned_for']),
      stock: _stockFromJson(json['inventory_item_id'], json['image_url']),
      icon: ItemIcon.fromNullableJson(json['icon']),
      sources: _stringList(json['sources']),
      normalizedName: _stringValue(json['normalized_name']),
      normalizedBrand: _stringValue(json['normalized_brand']),
      quantity: _intValue(json['quantity']),
      estimatedUnitPrice: _doubleValue(json['estimated_unit_price']),
      isFavorite: json['is_favorite'] == true,
      isArchived: json['is_archived'] == true,
      isDone: _boolValue(json['is_done']),
      repeatEveryDays: (json['repeat_every_days'] as num?)?.toInt() ?? 0,
      repeatQuantity: (json['repeat_quantity'] as num?)?.toInt() ?? 1,
      nextDueDate: DateTime.tryParse(json['next_due_date']?.toString() ?? ''),
      isPrivate: isPrivate,
    );
  }

  /// The id.
  final String id;

  /// The name.
  final String name;

  /// The brand.
  final String? brand;

  /// A free note, such as "500 g".
  final String? note;

  /// The planned meal the entry is for, shown in the language of the reader.
  final ShoppingPlannedMeal? plannedFor;

  /// The Vorrat item the entry was put on the list from, with the last image
  /// the tile showed for it; null for an entry typed by hand.
  final ShoppingStockLink? stock;

  /// The drawn icon of the entry; null when it was never asked.
  final ItemIcon? icon;

  /// The cook runs and meals whose recipe lines went on this entry, so that
  /// the same one asking twice adds nothing.
  final List<String> sources;

  /// The normalized name.
  final String normalizedName;

  /// The normalized brand.
  final String normalizedBrand;

  /// The quantity.
  final int quantity;

  /// The estimated unit price.
  final double estimatedUnitPrice;

  /// Keep as a reusable favorite after removing it from the list.
  final bool isFavorite;

  /// Saved product currently outside the shopping list.
  final bool isArchived;

  /// In the cart: ticked off, with [quantity] kept as it was asked for.
  final bool isDone;

  /// Calendar-day recurrence interval; zero disables recurrence.
  final int repeatEveryDays;

  /// Quantity restored by the next recurrence.
  final int repeatQuantity;

  /// Next scheduled local calendar date.
  final DateTime? nextDueDate;

  /// On the private list of the user rather than the household list. Where
  /// the entry is stored says so, the stored document does not.
  final bool isPrivate;

  /// Whether removing the list entry must retain its saved settings.
  bool get isSaved => isFavorite || repeatEveryDays > 0;

  /// On the list and still to buy.
  bool get isOpen => !isArchived && !isDone;

  /// On the list and ticked off.
  bool get isInCart => !isArchived && isDone;

  /// To json.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'brand': brand,
      'note': note,
      'planned_for': shoppingPlannedMealToJson(plannedFor),
      'inventory_item_id': stock?.itemId,
      'image_url': stock?.imageUrl,
      if (icon != null) 'icon': icon!.toJson(),
      'sources': sources,
      'normalized_name': normalizedName,
      'normalized_brand': normalizedBrand,
      'quantity': quantity,
      'estimated_unit_price': estimatedUnitPrice,
      'is_favorite': isFavorite,
      'is_archived': isArchived,
      'is_done': isDone,
      'repeat_every_days': repeatEveryDays,
      'repeat_quantity': repeatQuantity,
      'next_due_date': nextDueDate?.toIso8601String(),
    };
  }

  /// Copy with.
  ShoppingListItem copyWith({
    String? id,
    String? name,
    String? brand,
    String? note,
    bool clearNote = false,
    ShoppingPlannedMeal? plannedFor,
    bool clearPlannedFor = false,
    ShoppingStockLink? stock,
    ItemIcon? icon,
    List<String>? sources,
    String? normalizedName,
    String? normalizedBrand,
    int? quantity,
    double? estimatedUnitPrice,
    bool? isFavorite,
    bool? isArchived,
    bool? isDone,
    int? repeatEveryDays,
    int? repeatQuantity,
    DateTime? nextDueDate,
    bool clearNextDueDate = false,
  }) {
    return ShoppingListItem(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      note: clearNote ? null : note ?? this.note,
      plannedFor: clearPlannedFor ? null : plannedFor ?? this.plannedFor,
      stock: stock ?? this.stock,
      icon: icon ?? this.icon,
      sources: sources ?? this.sources,
      normalizedName: normalizedName ?? this.normalizedName,
      normalizedBrand: normalizedBrand ?? this.normalizedBrand,
      quantity: quantity ?? this.quantity,
      estimatedUnitPrice: estimatedUnitPrice ?? this.estimatedUnitPrice,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      isDone: isDone ?? this.isDone,
      repeatEveryDays: repeatEveryDays ?? this.repeatEveryDays,
      repeatQuantity: repeatQuantity ?? this.repeatQuantity,
      nextDueDate: clearNextDueDate ? null : nextDueDate ?? this.nextDueDate,
      isPrivate: isPrivate,
    );
  }

  static String _stringValue(Object? value) {
    if (value is String) {
      return value;
    }
    throw FormatException('Expected a string but got: $value');
  }

  static String? _nullableStringValue(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException('Expected a nullable string but got: $value');
  }

  static ShoppingStockLink? _stockFromJson(Object? itemId, Object? imageUrl) {
    final id = _nullableStringValue(itemId);
    final image = _nullableStringValue(imageUrl);
    if (id == null && image != null) {
      throw FormatException(
        'Expected an item id with the image but got: $image',
      );
    }
    return id == null ? null : (itemId: id, imageUrl: image);
  }

  /// Temporary compatibility, added in 3.11.1: removed in 3.14.0. A missing
  /// field reads as an empty list; items from before `sources` have none.
  static List<String> _stringList(Object? value) {
    if (value == null) {
      return const [];
    }
    if (value is List && value.every((entry) => entry is String)) {
      return List<String>.unmodifiable(value);
    }
    throw FormatException('Expected a list of strings but got: $value');
  }

  static bool _boolValue(Object? value) {
    if (value is bool) {
      return value;
    }
    throw FormatException('Expected a bool but got: $value');
  }

  static int _intValue(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    throw FormatException('Expected an int but got: $value');
  }

  static double _doubleValue(Object? value) {
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    throw FormatException('Expected a double but got: $value');
  }
}
