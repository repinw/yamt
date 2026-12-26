import 'package:collection/collection.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

part 'kochmodus_ticked_controller.g.dart';

/// The ids of the lines ticked off on "Mise en place" while cooking the
/// [KochmodusTarget]: a checklist for the cook that changes nothing in the
/// cooking. The page's `KochmodusController` listens to it, so it lasts as long
/// as the page; it is neither stored nor shared. A line that is left out loses
/// its tick.
@riverpod
class KochmodusTickedController extends _$KochmodusTickedController {
  @override
  Set<String> build(KochmodusTarget target) {
    ref.listen(
      cookRunsProvider.select(
        (runs) =>
            runs.value?.firstWhereOrNull((run) => run.id == target.cookRunId),
      ),
      (_, run) {
        if (run == null) return;
        final kept = {
          for (final id in state)
            if (!_leftOut(run, id)) id,
        };
        if (kept.length != state.length) state = kept;
      },
    );
    return const {};
  }

  /// Ticks the line [lineId] off, or takes its tick away.
  void toggle(String lineId) => state = state.contains(lineId)
      ? ({...state}..remove(lineId))
      : {...state, lineId};

  static bool _leftOut(CookRun run, String lineId) =>
      run.lineOf(lineId)?.settlement is LineIgnored &&
      !run.isNotWeighed(lineId);
}
