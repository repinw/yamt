import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icon_drawings_update.dart';

part 'item_icons.g.dart';

const _logName = 'ItemIcons';
const _choicesHold = 'choices';

/// The one place that knows the drawn icons of foods and asks the server for
/// them (#967).
///
/// Features report the icons their items store and hand in the items without a
/// picture. Names are collected and sent in the background, each once per app
/// run, at most fifty per request. A name answered "later" and one of a failed
/// request are not asked again before the next app start. The user sees
/// nothing of a failure, and no name is logged.
///
/// It also holds the own choices of [useChoices], which show before every
/// other icon; a name with a choice is not asked.
@Riverpod(keepAlive: true)
class ItemIcons extends _$ItemIcons {
  /// The keys of the names asked or waiting in this run, each with the state
  /// of the server's list at that time.
  final _asked = <String, int?>{};

  /// The names that wait for the next request, by key, each with the food name
  /// the user sees.
  final _waiting = <String, ({String name, String shown})>{};

  /// The features that still load their items.
  final _holds = <String, Completer<void>>{};
  bool _sending = false;

  ItemIconChoiceRepository? _choices;
  final _choiceReads = <StreamSubscription<Map<String, String>>>[];
  bool _watchesDrawings = false;

  @override
  KnownItemIcons build() {
    ref.onDispose(_stopReadingChoices);
    return KnownItemIcons();
  }

  /// Reads the own choices from [repository] from now on. While those of the
  /// household load, no name is sent.
  void useChoices(ItemIconChoiceRepository repository) {
    final previous = _choices;
    _choices = repository;
    holdAsking(_choicesHold);
    // Later: the caller may still build.
    scheduleMicrotask(() {
      if (ref.mounted && identical(repository, _choices)) {
        _readChoices(repository, forget: !repository.hasSameOwners(previous));
      }
    });
  }

  /// Saves [icon] as the own choice for [name], for the private list with
  /// [isPrivate]. Returns false when the save fails; nothing is queued then.
  Future<bool> choose(
    String name,
    String icon, {
    required bool isPrivate,
  }) async {
    final repository = _choices;
    try {
      if (repository == null) throw StateError('No store for icon choices.');
      await repository.saveChoice(name, icon, isPrivate: isPrivate);
    } on Object catch (error) {
      log('Saving a choice failed (${error.runtimeType}).', name: _logName);
      return false;
    }
    // Not onto the choices of another household or user that took over.
    if (ref.mounted && identical(repository, _choices)) {
      final before = isPrivate ? state.privateChoices : state.choices;
      _setChoices(isPrivate, {...before, KnownItemIcons.keyOf(name): icon});
    }
    return true;
  }

  void _readChoices(
    ItemIconChoiceRepository repository, {
    required bool forget,
  }) {
    _stopReadingChoices();
    if (forget) {
      state = state.choosing(household: const {}, private: const {});
    }
    var failed = false;
    for (final isPrivate in [false, true]) {
      void loaded(Map<String, String> choices) {
        _setChoices(isPrivate, choices);
        if (!isPrivate) releaseAsking(_choicesHold);
      }

      _choiceReads.add(
        repository
            .watchChoices(isPrivate: isPrivate)
            .listen(
              loaded,
              onError: (Object error) {
                // One line also when both documents are denied.
                if (!failed) {
                  log(
                    'Reading the choices failed (${error.runtimeType}).',
                    name: _logName,
                  );
                }
                failed = true;
                loaded(const {});
              },
            ),
      );
    }
  }

  void _stopReadingChoices() {
    for (final read in _choiceReads) {
      unawaited(read.cancel());
    }
    _choiceReads.clear();
  }

  void _setChoices(bool isPrivate, Map<String, String> choices) {
    final before = isPrivate ? state.privateChoices : state.choices;
    if (const MapEquality<String, String>().equals(before, choices)) return;
    state = isPrivate
        ? state.choosing(private: choices)
        : state.choosing(household: choices);
    if (choices.isEmpty) return;
    // A choice of another phone may need newer drawings.
    ref
        .read(itemIconDrawingsUpdateProvider.notifier)
        .shows(choices.values.toSet());
    if (_watchesDrawings) return;
    _watchesDrawings = true;
    ref.listen(itemIconDrawingsProvider, (_, next) {
      if (next.value case final drawings?) {
        state = state.drawing(drawings.keys.toSet());
      }
    }, fireImmediately: true);
  }

  /// Replaces the icons that the items of [feature] store.
  void report(String feature, List<KnownItemIcon> icons) {
    const equality = ListEquality<KnownItemIcon>();
    if (equality.equals(state.stored[feature] ?? const [], icons)) return;
    state = state.reporting(feature, icons);
  }

  /// Says that [feature] loads its items: no name is sent until
  /// [releaseAsking], so a same-named item is found first. Holding again
  /// keeps the one hold.
  void holdAsking(String feature) =>
      _holds.putIfAbsent(feature, Completer<void>.new);

  /// Ends the hold of [feature].
  void releaseAsking(String feature) => _holds.remove(feature)?.complete();

  /// The icon that the item [itemId] stores, or null.
  ItemIcon? ofItem(String itemId) => state.ofItem(itemId);

  /// The icons known now, for a service that looks them up later.
  KnownItemIcons known() => state;

  /// Returns, by item id, the icons known now that [items] should store, and
  /// asks for the names of the others in the background. A stored icon with a
  /// name stays; a stored "nothing fits" is asked again once the server names
  /// a newer state of its list. [taken] holds, by item id, the icon of the
  /// item that one comes from; it goes before a same-named one. [shownAs]
  /// holds, by item id, the food name the user sees where it is not the name
  /// that is asked: with a choice for either, nothing is asked.
  Map<String, ItemIconToStore> resolve(
    Iterable<ItemIconCandidate> items, {
    Map<String, ItemIcon> taken = const {},
    Map<String, String> shownAs = const {},
  }) {
    final found = <String, ItemIconToStore>{};
    final shown = <String>{};
    final generation = state.generation;
    for (final item in items) {
      final stored = item.icon;
      if (stored?.name case final name?) {
        shown.add(name);
        continue;
      }
      final source = taken[item.id];
      if (source == null &&
          stored != null &&
          (generation == null || !stored.asksAgain(generation))) {
        continue;
      }
      final known = source ?? state.ofName(item.name);
      // A "nothing fits" of an older state of the list is asked again.
      if (known != null &&
          (known.name != null ||
              generation != null && !known.asksAgain(generation))) {
        if (known != stored) found[item.id] = (name: item.name, icon: known);
        if (known.name case final name?) shown.add(name);
      } else if (item.mayAsk) {
        _queue(item.name, shownAs[item.id] ?? item.name);
      }
    }
    if (shown.isNotEmpty) {
      ref.read(itemIconDrawingsUpdateProvider.notifier).shows(shown);
    }
    if (_waiting.isNotEmpty) unawaited(_send());
    return found;
  }

  void _queue(String name, String shown) {
    final sent = name.trim();
    if (!ItemIconRepository.canAsk(sent) || _hasChoice(sent, shown)) return;
    final key = KnownItemIcons.keyOf(name);
    final generation = state.generation;
    // Asked before: only again when its answer is from an older state.
    if (_asked.containsKey(key) &&
        (_asked[key] == generation || !state.answers.containsKey(key))) {
      return;
    }
    _asked[key] = generation;
    _waiting[key] = (name: sent, shown: shown);
  }

  bool _hasChoice(String name, String shown) =>
      state.hasChoice(name) || state.hasChoice(shown);

  Future<void> _send() async {
    if (_sending) return;
    _sending = true;
    // Collects the names of this turn into one request.
    await Future<void>.microtask(() {});
    while (_holds.isNotEmpty) {
      await Future.wait([for (final hold in _holds.values) hold.future]);
    }
    while (ref.mounted && _waiting.isNotEmpty) {
      await _request(_nextBatch());
    }
    _sending = false;
  }

  /// Up to one request of waiting names, without those for which an item of
  /// the household has an icon or the household a choice by now.
  Map<String, String> _nextBatch() {
    final batch = <String, String>{};
    for (final key in _waiting.keys.toList()) {
      if (batch.length == ItemIconRepository.maxNamesPerRequest) break;
      final (:name, :shown) = _waiting.remove(key)!;
      if (state.storedByName(name) == null && !_hasChoice(name, shown)) {
        batch[key] = name;
      } else {
        _asked.remove(key);
      }
    }
    return batch;
  }

  Future<void> _request(Map<String, String> batch) async {
    if (batch.isEmpty) return;
    try {
      final answer = await ref
          .read(itemIconRepositoryProvider)
          .loadIcons(batch.values.toList());
      if (!ref.mounted) return;
      state = state.answered({
        for (final MapEntry(:key, value: name) in batch.entries)
          if (answer.icons.containsKey(name))
            key: ItemIcon(
              name: answer.icons[name],
              generation: answer.generation,
            ),
      }, answer.generation);
      ref.read(itemIconDrawingsUpdateProvider.notifier).named(answer.pictures);
    } on Object catch (error) {
      // Only the kind: the request holds names.
      log('Asking for icons failed (${error.runtimeType}).', name: _logName);
    }
  }
}
