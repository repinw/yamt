import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

part 'eaten_entry_icons.g.dart';

/// The diary entries eaten from the Vorrat that have no drawn icon yet, such
/// as of a food that went straight from the search into the diary: the food
/// name by entry id (#967).
@Riverpod(keepAlive: true)
class EatenEntryIcons extends _$EatenEntryIcons {
  @override
  Map<String, String> build() => const {};

  /// Gives [entry] the icon of its food once it is known, unless it has one
  /// or a picture.
  void follow(CalorieEntry entry) {
    if (entry.icon?.name != null || entry.imageUrl != null) return;
    state = {...state, entry.id: entry.name};
  }

  /// The entries [entryIds] have their icon.
  void done(Iterable<String> entryIds) {
    final next = {...state};
    entryIds.forEach(next.remove);
    state = next;
  }
}

/// Stores the icon of each of [EatenEntryIcons] once it is known. It asks
/// for no name: the Vorrat item asks.
@riverpod
void eatenEntryIconSweep(Ref ref) {
  sweepItemIcons(
    ref,
    items: eatenEntryIconsProvider,
    candidates: () => [
      for (final MapEntry(:key, :value)
          in ref.read(eatenEntryIconsProvider).entries)
        (id: key, name: value, icon: null, mayAsk: false),
    ],
    store: (icons) async {
      final diary = ref.read(calorieLogRepositoryProvider);
      final stored = <String>[];
      for (final MapEntry(:key, :value) in icons.entries) {
        // An entry the server does not have yet, such as one just eaten, is
        // followed on.
        if (await diary.updateEntryIcon(key, value)) stored.add(key);
      }
      if (!ref.mounted || stored.isEmpty) return;
      ref.read(eatenEntryIconsProvider.notifier).done(stored);
    },
  );
}
