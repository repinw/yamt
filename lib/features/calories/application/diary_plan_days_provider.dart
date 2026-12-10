import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';

part 'diary_plan_days_provider.g.dart';

/// The days from [earliestDay] to [latestDay] that hold open plans, for the
/// calendar dots.
///
/// Accepting a plan deletes it, so every plan read here is still open.
@riverpod
Future<Set<DateTime>> diaryPlanDays(
  Ref ref,
  DateTime earliestDay,
  DateTime latestDay,
) {
  // Plan writes bump the revision.
  ref.watch(calorieOverviewRevisionProvider);
  return ref
      .watch(plannedEntryRepositoryProvider)
      .loadPlannedDays(earliestDay, latestDay);
}
