import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/application/household_scoped_list_feed.dart';
import 'package:yamt/features/inventory/application/prepared_meal_snapshots_migration.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'prepared_meals.g.dart';

/// The one live list of the Vorrat meals of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(preparedMealsProvider)`.
///
/// It watches the active household with its access recovery and starts the
/// old meal snapshots migration with the first list. `PreparedMealsController`
/// writes; the stream brings what it wrote.
@riverpod
class PreparedMeals extends _$PreparedMeals {
  late final _feed = HouseholdScopedListFeed<PreparedMeal>(
    ref: () => ref,
    watch: () => ref.read(preparedMealRepositoryProvider).watchAll(),
    setState: (next) => state = next,
    logName: 'PreparedMeals',
    recoveryMessage:
        'Rebuilding prepared meal stream after household access changed.',
  );

  @override
  FutureOr<List<PreparedMeal>> build() async {
    ref
      ..watch(householdDataOwnerUserIdProvider)
      ..watch(preparedMealRepositoryProvider)
      ..onDispose(() {
        unawaited(_feed.close());
      });
    await waitForHouseholdDataOwnerProfile(ref);
    if (!ref.mounted) {
      return const <PreparedMeal>[];
    }
    ref.watch(activeHouseholdIdProvider);
    return await migrateOldMealSnapshots(ref, _feed.start());
  }

  /// Starts watching the household again and shows loading meanwhile.
  Future<void> refresh() => _feed.refresh();
}
