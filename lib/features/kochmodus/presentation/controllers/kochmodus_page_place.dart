import 'package:yamt/features/kochmodus/presentation/models/kochmodus_stored_step.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

/// One change of a cook run.
typedef KochmodusEdit = CookRun Function(CookRun run);

/// The place of the shared cooking that this page shows: its tab and the step
/// of the guide. The cook's own moves go anywhere and show at once; what
/// another member stores takes the page only forward, and not at all once the
/// cook moved by hand. A page opened anew starts at the stored place.
class KochmodusPagePlace {
  /// The shown tab, `null` for the run's, before the first stored run or own
  /// move.
  KochmodusStep? step;

  /// The shown step of the guide, `null` like [step].
  int? guide;

  /// Whether the cook moved this page by hand.
  bool moved = false;

  /// Takes in the [stored] run.
  void follow(CookRun stored) {
    final next = kochmodusStepOf(stored.step);
    final on = step ??= next;
    final at = guide ??= stored.guideStep;
    if (moved) return;
    if (next.index > on.index || (next == on && stored.guideStep > at)) {
      step = next;
      guide = stored.guideStep;
    }
  }

  /// The cook's own move to the tab [tab] that opens once the change leading
  /// there is stored: returns what then opens it, unless he opened another
  /// place meanwhile. Without [tab], nothing.
  void Function() advance(KochmodusStep? tab) {
    if (tab == null) return () {};
    final shown = step;
    moved = true;
    return () {
      if (step == shown) step = tab;
    };
  }

  /// The cook's own move to the tab [to] and to the step [guide] of the guide,
  /// `null` for either to stay. Returns the change that stores it, after [also]
  /// in the same change; `null` when there is nothing to store, as for a tab of
  /// a cooking that is not [stored] yet.
  KochmodusEdit? move(
    KochmodusStep? to,
    CookRun? stored, {
    int? guide,
    KochmodusEdit? also,
  }) {
    step = to ?? step;
    this.guide = guide ?? this.guide;
    moved = true;
    if (stored == null && guide == null && also == null) return null;
    return (run) {
      final changed = also?.call(run) ?? run;
      final guided = guide == null ? changed : changed.guideTo(guide);
      final tab = to == null ? null : kochmodusStepToStore(guided, to);
      return tab == null ? guided : guided.toStep(tab);
    };
  }
}
