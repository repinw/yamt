import 'package:yamt/features/kochmodus/presentation/models/kochmodus_guide_index.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The name of the timer [number] of the guide's step [step], which names
/// [times] times of its own: "Schritt 4", or "Schritt 4 · 2". The first
/// [times] numbers are those of the step's own time buttons.
String kochmodusStepTimerName(
  AppLocalizations l10n, {
  required int step,
  required int number,
  required int times,
}) => number == 1 && times <= 1
    ? l10n.kochmodusGuideTimerLabel(step)
    : l10n.kochmodusGuideTimerLabelNumbered(step, number);

/// The name of a new free or spoken timer, which none of [view]'s timers is
/// called: in the guide the next one of the step the bar marks, after the
/// names of its own time buttons, else "Timer N".
String kochmodusFreeTimerName(AppLocalizations l10n, KochmodusView view) {
  final names = {for (final timer in view.timers) timer.label};
  final index = view.showGuide ? kochmodusGuideIndex(view) : null;
  final times = index == null ? 0 : view.guide[index].timerSteps.length;
  var number = times + 1;
  String name() => index == null
      ? l10n.kochmodusTimerName(number)
      : kochmodusStepTimerName(
          l10n,
          step: index + 1,
          number: number,
          times: times,
        );
  while (names.contains(name())) {
    number++;
  }
  return name();
}
