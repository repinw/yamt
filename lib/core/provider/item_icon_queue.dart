import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/known_item_icons.dart';

/// The names that `ItemIcons` still has to ask from the server, and those it
/// asked in this app run. While closed, it takes and holds none.
class ItemIconQueue {
  /// The keys of the names asked or waiting in this run, each with the state
  /// of the server's list at that time.
  final _asked = <String, int?>{};

  /// The names that wait for the next request, by key, each with the food name
  /// the user sees.
  final _waiting = <String, ({String name, String shown})>{};

  bool _open = true;

  /// Whether names may be taken and sent.
  bool get isOpen => _open;

  /// Whether a name waits.
  bool get hasWaiting => _waiting.isNotEmpty;

  /// Takes names again from now on.
  void open() => _open = true;

  /// Drops the waiting names, which may be added again later.
  void close() {
    _open = false;
    _waiting.keys.forEach(_asked.remove);
    _waiting.clear();
  }

  /// Puts [name] in line, unless [known] or an earlier request already deals
  /// with it. [shown] is the food name the user sees.
  void add(String name, String shown, KnownItemIcons known) {
    if (!_open) return;
    final sent = name.trim();
    if (!ItemIconRepository.canAsk(sent) || _hasChoice(known, sent, shown)) {
      return;
    }
    final key = KnownItemIcons.keyOf(name);
    final generation = known.generation;
    // Asked before: only again when its answer is from an older state.
    if (_asked.containsKey(key) &&
        (_asked[key] == generation || !known.answers.containsKey(key))) {
      return;
    }
    _asked[key] = generation;
    _waiting[key] = (name: sent, shown: shown);
  }

  /// Takes up to one request of waiting names, by key, without those for which
  /// an item of the household has an icon or the household a choice by now.
  Map<String, String> nextBatch(KnownItemIcons known) {
    final batch = <String, String>{};
    for (final key in _waiting.keys.toList()) {
      if (batch.length == ItemIconRepository.maxNamesPerRequest) break;
      final (:name, :shown) = _waiting.remove(key)!;
      if (known.storedByName(name) == null && !_hasChoice(known, name, shown)) {
        batch[key] = name;
      } else {
        _asked.remove(key);
      }
    }
    return batch;
  }

  bool _hasChoice(KnownItemIcons known, String name, String shown) =>
      known.hasChoice(name) || known.hasChoice(shown);
}
