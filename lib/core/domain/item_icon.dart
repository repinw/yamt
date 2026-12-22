import 'package:meta/meta.dart';

/// The drawn icon that an item without a picture stores (#967): what the
/// server answered for its name. An item without one was never asked.
@immutable
class ItemIcon {
  /// The answer [name] at the server's [generation].
  const new({required this.name, required this.generation});

  /// The icon [name] that came with a food or was chosen by hand, without
  /// asking the server, whose own generations start at 1.
  const new given(String this.name) : generation = 0;

  /// Parses the stored `{"name": ..., "generation": ...}`.
  factory fromJson(Map<String, dynamic> json) {
    if (json case {
      'name': final String? name,
      'generation': final int generation,
    }) {
      return ItemIcon(name: name, generation: generation);
    }
    throw FormatException('Expected an item icon but got: $json');
  }

  /// Parses the `icon` field of a stored item; null when it has none.
  static ItemIcon? fromNullableJson(Object? value) {
    if (value == null) return null;
    if (value is Map) {
      return ItemIcon.fromJson(Map<String, dynamic>.from(value));
    }
    throw FormatException('Expected an item icon but got: $value');
  }

  /// The name of the drawn icon, or null when the server found none that
  /// fits.
  final String? name;

  /// The state of the server's list when it answered.
  final int generation;

  /// Whether the server is asked for the name again while its list is at
  /// [current]. A named icon is kept for good; only "nothing fits" from an
  /// older state is asked again, so phones that know different states do not
  /// overwrite each other.
  bool asksAgain(int current) => name == null && generation < current;

  /// The stored shape.
  Map<String, dynamic> toJson() => {'name': name, 'generation': generation};

  @override
  bool operator ==(Object other) =>
      other is ItemIcon && other.name == name && other.generation == generation;

  @override
  int get hashCode => Object.hash(name, generation);
}

/// The name of a drawn icon in German and English.
typedef ItemIconLabel = ({String de, String en});

/// The drawings of the icons: the carried ones, or the ones the server
/// delivered later.
@immutable
class ItemIconSet {
  /// The [drawings] in the state [pictures], with their [labels].
  const new({
    required this.pictures,
    required this.drawings,
    required this.labels,
  });

  /// The state of the drawings, as the server names it.
  final String pictures;

  /// The SVG text per icon name, in the server's order.
  final Map<String, String> drawings;

  /// What each icon is called, per icon name.
  final Map<String, ItemIconLabel> labels;
}

/// What the server answered to one request for names.
@immutable
class ItemIconAnswer {
  /// One answer of the server.
  const new({
    required this.generation,
    required this.pictures,
    required this.icons,
  });

  /// The state of the server's list; a newer one asks "nothing fits" names
  /// again.
  final int generation;

  /// The state of the server's drawings.
  final String pictures;

  /// The icon name per asked name; null when none fits. A name the server
  /// cannot answer now is not in it.
  final Map<String, String?> icons;
}
