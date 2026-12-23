import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_place.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_pot_pick.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cook_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_place_bar.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pots_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_prep_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

/// The cooking page before "Fertig": the top bar, the bar of places and the
/// place the cook is on. "Bereitlegen" and "Utensilien" are both stored as the
/// pots, so which of them is open is kept here, and so is what the cook chose
/// on "Utensilien" until it is stored.
class KochmodusCookingBody extends StatefulWidget {
  /// Creates the page of [view] for the cooking of [target].
  const new({required this.target, required this.view, super.key});

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  @override
  State<KochmodusCookingBody> createState() => _KochmodusCookingBodyState();
}

class _KochmodusCookingBodyState extends State<KochmodusCookingBody> {
  bool _atUtensils = false;
  // What was chosen on "Utensilien" and is not stored yet.
  KochmodusPotPick? _pick;

  @override
  void didUpdateWidget(KochmodusCookingBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Weiter · Kochen" stored the pots: the next visit starts from the run.
    if (oldWidget.view.step == KochmodusStep.pots &&
        widget.view.step != KochmodusStep.pots) {
      _atUtensils = false;
      _pick = null;
    }
  }

  // Opens [to]. Leaving "Utensilien" keeps a changed choice, as "Weiter ·
  // Kochen" does; with nothing chosen, the one from before stays.
  Future<void> _go(KochmodusPlace to) async {
    final view = widget.view;
    final from = kochmodusPlaceOf(view, atUtensils: _atUtensils).spot;
    final shown = kochmodusShownPick(view, _pick);
    final keep =
        from == KochmodusSpot.utensils &&
        to.spot != KochmodusSpot.utensils &&
        _pick != null &&
        kochmodusPickReady(view, shown);
    final utensils = kochmodusPickedUtensils(view, shown);
    if (kochmodusStepAt(to.spot) == KochmodusStep.pots) {
      setState(() => _atUtensils = to.spot == KochmodusSpot.utensils);
    }
    final done = await KochmodusActionFlow.run(context, widget.target, (
      controller,
    ) async {
      if (keep &&
          !await controller.change(
            (run) => shown.counted
                ? run.withCounted()
                : kochmodusWithPots(run, utensils),
          )) {
        return false;
      }
      if (to.guide case final guide? when !await controller.guideTo(guide)) {
        return false;
      }
      return await controller.goTo(kochmodusStepAt(to.spot));
    });
    if (done && mounted && to.spot != KochmodusSpot.utensils) {
      setState(() => _pick = null);
    }
  }

  void _onGo(KochmodusPlace to) => unawaited(_go(to));

  @override
  Widget build(BuildContext context) {
    final target = widget.target;
    final view = widget.view;
    final here = kochmodusPlaceOf(view, atUtensils: _atUtensils);
    final shown = kochmodusShownPick(view, _pick);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KochmodusStepBar(
          title: view.run.name,
          onBack: () => context.pop(),
          onDiscard: view.saved && !view.busy
              ? () => unawaited(KochmodusActionFlow.discard(context, target))
              : null,
        ),
        KochmodusPlaceBar(
          places: kochmodusPlaces(view),
          here: here,
          locked:
              view.step == KochmodusStep.pots &&
              view.locked.isNotEmpty &&
              !kochmodusPickReady(view, shown),
          onSelect: _onGo,
        ),
        Expanded(
          child: switch (here.spot) {
            KochmodusSpot.utensils => KochmodusPotsStep(
              target: target,
              view: view,
              pick: shown,
              onPick: (change) => setState(
                () => _pick = change(kochmodusShownPick(widget.view, _pick)),
              ),
              onGo: _onGo,
            ),
            KochmodusSpot.ready => KochmodusPrepStep(
              target: target,
              view: view,
              onGo: _onGo,
            ),
            KochmodusSpot.cooking => KochmodusCookStep(
              target: target,
              view: view,
              onGo: _onGo,
            ),
            KochmodusSpot.portions => KochmodusPortionStep(
              target: target,
              view: view,
            ),
          },
        ),
      ],
    );
  }
}
