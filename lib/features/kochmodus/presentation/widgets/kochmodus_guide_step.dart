import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_said_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_guide_index.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_place.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_content.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_lines.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_pager.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_view_switch.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The guide ("Kochhelfer"): "Schritt N von M" with the switch "Schritt |
/// Zutaten", then the step ([KochmodusStepContent], swiped left and right to
/// its neighbours) or every ingredient ([KochmodusStepLines]), then timers and
/// one row: microphone, "Zurück", "Nächster Schritt"; the last step ends with
/// "Fertig · Portionieren". "Zurück" on the first step shows the utensils.
class KochmodusGuideStep extends StatefulWidget {
  /// Creates the guide of [view] for the cooking of [target].
  const new({
    required this.target,
    required this.view,
    required this.onGo,
    super.key,
  });

  /// Key of the sentence of the step.
  static const sentenceKey = ValueKey<String>('kochmodus-guide-sentence');

  /// Key of "Zurück".
  static const backKey = ValueKey<String>('kochmodus-guide-back');

  /// Key of "Nächster Schritt".
  static const nextKey = ValueKey<String>('kochmodus-guide-next');

  /// Key of "Fertig · Portionieren" on the last step.
  static const portionKey = ValueKey<String>('kochmodus-guide-portion');

  /// Key of the hint that the amounts in the text are for the recipe's own
  /// portions.
  static const portionsHintKey = ValueKey<String>(
    'kochmodus-guide-portions-hint',
  );

  /// Key of the timer for a time the cook picks, on every step.
  static const freeTimerKey = ValueKey<String>('kochmodus-free-timer');

  /// Key of the timer button of the time at [index] in the instruction.
  static ValueKey<String> timerKey(int index) =>
      ValueKey<String>('kochmodus-guide-timer-$index');

  /// Key of "Entfernen" of the new line [lineId].
  static ValueKey<String> removeKey(String lineId) =>
      ValueKey<String>('kochmodus-guide-remove-$lineId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now; [KochmodusView.guide] is not empty.
  final KochmodusView view;

  /// Opens another place of the bar.
  final ValueChanged<KochmodusPlace> onGo;

  @override
  State<KochmodusGuideStep> createState() => _KochmodusGuideStepState();
}

class _KochmodusGuideStepState extends State<KochmodusGuideStep> {
  // Whether "Zutaten" shows instead of the step.
  bool _listOpen = false;

  @override
  void didUpdateWidget(KochmodusGuideStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Coming to another step shows that step.
    if (kochmodusGuideIndex(oldWidget.view) !=
        kochmodusGuideIndex(widget.view)) {
      _listOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final target = widget.target;
    final view = widget.view;
    final count = view.guide.length;
    final index = kochmodusGuideIndex(view);
    final last = index == count - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KochmodusViewSwitch(
          step: index + 1,
          steps: count,
          lines: view.lines.length,
          listOpen: _listOpen,
          onChanged: (listOpen) => setState(() => _listOpen = listOpen),
        ),
        Expanded(
          child: _listOpen
              ? KochmodusStepLines(
                  target: target,
                  view: view,
                  // With this context, not the list's: the list goes when
                  // another member moves the step while the cook types.
                  onAdd: () =>
                      unawaited(KochmodusSaidFlow.type(context, target, view)),
                )
              : KochmodusStepPager(
                  index: index,
                  count: count,
                  onSwiped: (step) => widget.onGo(kochmodusCookingPlace(step)),
                  builder: (step) => KochmodusStepContent(
                    // A new step starts at its top.
                    key: ValueKey<int>(step),
                    target: target,
                    view: view,
                    index: step,
                  ),
                ),
        ),
        KochmodusStepFoot(
          children: [
            if (view.timers.isNotEmpty)
              KochmodusTimerBar(target: target, timers: view.timers),
            KochmodusVoiceBar(
              target: target,
              view: view,
              row: (microphone) => KochmodusBackRow(
                leading: microphone,
                backKey: KochmodusGuideStep.backKey,
                onBack: () => widget.onGo(
                  index > 0
                      ? kochmodusCookingPlace(index - 1)
                      : kochmodusUtensilsPlace,
                ),
                main: FilledButton(
                  key: last
                      ? KochmodusGuideStep.portionKey
                      : KochmodusGuideStep.nextKey,
                  onPressed: last
                      ? () => unawaited(
                          KochmodusActionFlow.run(
                            context,
                            target,
                            (controller) => controller.toPortion(),
                          ),
                        )
                      : () => widget.onGo(kochmodusCookingPlace(index + 1)),
                  style: KochmodusStepFoot.mainButtonStyle(context),
                  child: Text(
                    last ? l10n.kochmodusToPortion : l10n.kochmodusGuideNext,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
