import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_place.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cook_list.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';

/// "Kochen": the guide ("Kochhelfer") when [KochmodusView.showGuide], else
/// the list of lines; both with timers, voice, "Zurück" and the way on.
class KochmodusCookStep extends StatelessWidget {
  /// Creates the step of [view] for the cooking of [target].
  const new({
    required this.target,
    required this.view,
    required this.onGo,
    super.key,
  });

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// Opens another place of the bar.
  final ValueChanged<KochmodusPlace> onGo;

  @override
  Widget build(BuildContext context) => view.showGuide
      ? KochmodusGuideStep(target: target, view: view, onGo: onGo)
      : KochmodusCookList(target: target, view: view, onGo: onGo);
}
