import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/progress/application/progress_trends_provider.dart';
import 'package:yamt/features/progress/application/progress_weight_list_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_weight_list.dart';

part 'progress_last_weighings_provider.g.dart';

const _count = 3;

/// The last weighings of [scope] that count, newest first.
@riverpod
Future<List<ProgressWeighing>> progressLastWeighings(
  Ref ref,
  ProgressScope scope,
) async {
  final (trends, list) = await (
    ref.watch(progressTrendsProvider(scope).future),
    ref.watch(progressWeightListProvider(ProgressWeightRange.all).future),
  ).wait;
  final (first, last) = (trends.days.first.day, trends.days.last.day);
  return List.unmodifiable(
    list.runs
        .expand((run) => run.weighings)
        .where(
          (weighing) =>
              !weighing.isIgnored &&
              !weighing.day.isBefore(first) &&
              !weighing.day.isAfter(last),
        )
        .take(_count),
  );
}
