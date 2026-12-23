import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item_values.dart';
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
    this.addedAt,
    DateTime? doneAt,
    this.recipes = const [],
  }) : doneAt = isDone ? doneAt : null;

  /// Creates a [ShoppingListItem] for from json. [isPrivate] tells where the
  /// document was stored; it is not part of the document.
  factory fromJson(Map<String, dynamic> json, {bool isPrivate = false}) {
    return ShoppingListItem(
      id: shoppingStringValue(json['id']),
      name: shoppingStringValue(json['name']),
      brand: shoppingNullableStringValue(json['brand']),
      note: shoppingNullableStringValue(json['note']),
      plannedFor: shoppingPlannedMealFromJson(json['planned_for']),
      stock: shoppingStockValue(json['inventory_item_id'], json['image_url']),
      icon: ItemIcon.fromNullableJson(json['icon']),
      sources: shoppingStringListValue(json['sources']),
      normalizedName: shoppingStringValue(json['normalized_name']),
      normalizedBrand: shoppingStringValue(json['normalized_brand']),
      quantity: shoppingIntValue(json['quantity']),
      estimatedUnitPrice: shoppingDoubleValue(json['estimated_unit_price']),
      isFavorite: json['is_favorite'] == true,
      isArchived: json['is_archived'] == true,
      isDone: shoppingBoolValue(json['is_done']),
      repeatEveryDays: (json['repeat_every_days'] as num?)?.toInt() ?? 0,
      repeatQuantity: (json['repeat_quantity'] as num?)?.toInt() ?? 1,
      nextDueDate: DateTime.tryParse(json['next_due_date']?.toString() ?? ''),
      isPrivate: isPrivate,
      addedAt: shoppingNullableTimeValue(json['added_at']),
      doneAt: shoppingNullableTimeValue(json['done_at']),
      recipes: shoppingRecipesValue(json['recipes']),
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

  /// When the entry came onto the list; the open entries stand in this order.
  /// Null when that is not known.
  ///
  /// Stays optional also after 3.15.0: an entry that cannot be read is
  /// skipped, and the next save would delete it.
  final DateTime? addedAt;

  /// When the entry was ticked off; null while it is not ticked, also when it
  /// was before, and if that is not known.
  ///
  /// Stays optional also after 3.15.0, as [addedAt] does.
  final DateTime? doneAt;

  /// The names of the recipes the entry is on the list for.
  final List<String> recipes;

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
      // In UTC, so members in other time zones read the same order.
      'added_at': addedAt?.toUtc().toIso8601String(),
      'done_at': doneAt?.toUtc().toIso8601String(),
      // Written only when there is one.
      if (recipes.isNotEmpty) 'recipes': recipes,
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
    DateTime? addedAt,
    DateTime? doneAt,
    List<String>? recipes,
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
      addedAt: addedAt ?? this.addedAt,
      doneAt: doneAt ?? this.doneAt,
      recipes: recipes ?? this.recipes,
    );
  }
}
