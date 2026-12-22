import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icons.dart';

/// For `listenSelf` in the `build` of a feature's list of items: reports the
/// icons they store to [ItemIcons] under [feature]. No name is sent while the
/// first list loads.
void Function(AsyncValue<T>?, AsyncValue<T>) reportItemIcons<T>(
  Ref ref,
  String feature,
  List<KnownItemIcon> Function(T items) iconsOf,
) {
  final icons = ref.watch(itemIconsProvider.notifier)..holdAsking(feature);
  // Not on dispose: a rebuild disposes too, and the next build loads on. The
  // hold ends once the list arrives, or nobody looks at it any more.
  ref.onCancel(() => icons.releaseAsking(feature));
  return (_, next) {
    if (next.isLoading && !next.hasError) return;
    // Later: a provider may not change another one while it builds.
    scheduleMicrotask(() {
      if (next.value case final items? when ref.mounted) {
        icons.report(feature, iconsOf(items));
      }
      icons.releaseAsking(feature);
    });
  };
}

/// Gives the items of one feature their drawn icons for as long as [ref]
/// lives: after each change of [items], of the known icons and of the update
/// status it asks for the missing ones and has [store] write the known ones,
/// one write at a time.
///
/// [store] writes onto the items as they are stored then, and records no
/// change of the user. Nothing is written while the app is below the minimum
/// version or while that is unknown. [taken] and [shownAs] are those of
/// [ItemIcons.resolve].
void sweepItemIcons(
  Ref ref, {
  required ProviderListenable<Object?> items,
  required List<ItemIconCandidate> Function() candidates,
  required Future<void> Function(Map<String, ItemIconToStore> icons) store,
  Map<String, ItemIcon> Function()? taken,
  Map<String, String> Function()? shownAs,
}) {
  var running = false;
  var again = false;
  Future<void> sweep() async {
    if (running) {
      again = true;
      return;
    }
    running = true;
    do {
      again = false;
      if (!ref.mounted) break;
      final found = ref
          .read(itemIconsProvider.notifier)
          .resolve(
            candidates(),
            taken: taken?.call() ?? const {},
            shownAs: shownAs?.call() ?? const {},
          );
      final status = ref.read(appUpdateStatusProvider).value;
      if (found.isEmpty || status == null || status is AppUpdateRequired) {
        continue;
      }
      try {
        await store(found);
      } on Object catch (error) {
        // The next change of the items tries again.
        log('Storing icons failed (${error.runtimeType}).', name: 'ItemIcons');
      }
    } while (again);
    running = false;
  }

  void schedule() => scheduleMicrotask(sweep);
  ref
    ..listen(items, (_, _) => schedule(), fireImmediately: true)
    ..listen(itemIconsProvider, (_, _) => schedule())
    ..listen(appUpdateStatusProvider, (_, _) => schedule());
}
