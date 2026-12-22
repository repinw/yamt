import 'package:meta/meta.dart';
import 'package:yamt/core/domain/item_icon.dart';

/// A drawn icon that an item of the household stores, as its feature reports
/// it, with the id and the name of that item.
typedef KnownItemIcon = ({String itemId, String name, ItemIcon icon});

/// An item without a picture: `name` is the food name the user sees, `icon`
/// what the item stores. Without `mayAsk` its name never leaves the phone.
typedef ItemIconCandidate = ({
  String id,
  String name,
  ItemIcon? icon,
  bool mayAsk,
});

/// The `icon` that the item still called `name` should store.
typedef ItemIconToStore = ({String name, ItemIcon icon});

/// Whether [next] takes the place of [current] on an item: a named icon stays
/// for good, and a "nothing fits" never replaces a newer one.
bool replacesIcon(ItemIcon? current, ItemIcon next) =>
    current == null ||
    current.name == null &&
        current != next &&
        (next.name != null || next.generation >= current.generation);

/// The stored content [stored], which holds its `name` and `icon`, with the
/// icon of [toStore] on it and everything else as it is; null when there is
/// nothing to store: it is called differently, or its icon stays (see
/// [replacesIcon]).
Map<String, dynamic>? storedWithIcon(
  Map<String, dynamic> stored,
  ItemIconToStore? toStore,
) {
  if (toStore == null || stored['name'] != toStore.name) return null;
  final current = ItemIcon.fromNullableJson(stored['icon']);
  if (!replacesIcon(current, toStore.icon)) return null;
  return {...stored, 'icon': toStore.icon.toJson()};
}

/// The drawn icons that are known for food names (#967): the user's own
/// choices, those that the items of the household store, and what the server
/// answered in this app run.
@immutable
class KnownItemIcons {
  /// What the features reported in [stored], the server's [answers] up to
  /// [generation], and the own [choices] and [privateChoices].
  new({
    this.stored = const {},
    this.answers = const {},
    this.generation,
    this.choices = const {},
    this.privateChoices = const {},
    this.drawable,
  });

  /// The named icons that items of the household store, per feature.
  final Map<String, List<KnownItemIcon>> stored;

  /// What the server answered in this app run, by [keyOf] the name.
  final Map<String, ItemIcon> answers;

  /// The state of the server's list in its last answer; null before one.
  final int? generation;

  /// The icon that the household chose, by [keyOf] the name.
  final Map<String, String> choices;

  /// The icon that the user chose for entries of the private list, by [keyOf]
  /// the name.
  final Map<String, String> privateChoices;

  /// The icons that have a drawing; null while that is unknown.
  final Set<String>? drawable;

  late final Map<String, ItemIcon> _byName = {
    for (final icons in stored.values)
      for (final known in icons) keyOf(known.name): known.icon,
  };

  late final Map<String, ItemIcon> _byItemId = {
    for (final icons in stored.values)
      for (final known in icons) known.itemId: known.icon,
  };

  /// What makes two names the same: case and spaces at the ends do not count.
  static String keyOf(String name) => name.trim().toLowerCase();

  /// The icon that an item of the household called [name] stores, or null.
  ItemIcon? storedByName(String name) => _byName[keyOf(name)];

  /// The icon that the item [itemId] stores, or null.
  ItemIcon? ofItem(String itemId) => _byItemId[itemId];

  /// The icon for [name]: a same-named item's, else the server's answer,
  /// which may be "nothing fits". Null when neither is known.
  ItemIcon? ofName(String name) => storedByName(name) ?? answers[keyOf(name)];

  /// Whether the household chose an icon for [name]; such a name is not asked
  /// from the server.
  bool hasChoice(String name) => choices.containsKey(keyOf(name));

  /// The own choice for [name] that can be drawn, or null. It shows before
  /// every other icon and is never stored on an item. With [isPrivate], for
  /// an entry of the private list, its choice goes before the household's.
  String? choiceFor(String name, {bool isPrivate = false}) {
    final key = keyOf(name);
    return _drawn(isPrivate ? privateChoices[key] : null) ??
        _drawn(choices[key]);
  }

  /// The name of the drawn icon that an item called [name] shows, which
  /// itself stores [own]; null for the letter.
  String? shownIcon(String name, ItemIcon? own) =>
      choiceFor(name) ?? own?.name ?? ofName(name)?.name;

  String? _drawn(String? icon) =>
      drawable?.contains(icon) ?? true ? icon : null;

  /// These with the icons that [feature] reports now.
  KnownItemIcons reporting(String feature, List<KnownItemIcon> icons) =>
      _with(stored: {...stored, feature: icons});

  /// These with the [newAnswers] of the server's list at [newGeneration].
  KnownItemIcons answered(
    Map<String, ItemIcon> newAnswers,
    int newGeneration,
  ) => _with(answers: {...answers, ...newAnswers}, generation: newGeneration);

  /// These with the own [household] choices or those of the [private] list
  /// replaced.
  KnownItemIcons choosing({
    Map<String, String>? household,
    Map<String, String>? private,
  }) => _with(choices: household, privateChoices: private);

  /// These with the icons that have a drawing.
  KnownItemIcons drawing(Set<String> names) => _with(drawable: names);

  KnownItemIcons _with({
    Map<String, List<KnownItemIcon>>? stored,
    Map<String, ItemIcon>? answers,
    int? generation,
    Map<String, String>? choices,
    Map<String, String>? privateChoices,
    Set<String>? drawable,
  }) => KnownItemIcons(
    stored: stored ?? this.stored,
    answers: answers ?? this.answers,
    generation: generation ?? this.generation,
    choices: choices ?? this.choices,
    privateChoices: privateChoices ?? this.privateChoices,
    drawable: drawable ?? this.drawable,
  );
}
