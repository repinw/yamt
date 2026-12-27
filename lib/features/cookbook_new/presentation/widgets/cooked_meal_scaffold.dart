import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_header.dart';

/// The frame of the "Gekocht" step: the header over [child].
class CookedMealScaffold extends StatelessWidget {
  /// Creates the frame.
  const new({
    required this.kicker,
    required this.onClose,
    required this.child,
    super.key,
  });

  /// Short name of the step.
  final String kicker;

  /// Closes the step, or `null` while it cannot close.
  final VoidCallback? onClose;

  /// The content under the header.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoodLabelColors.of(context).paper,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CookedMealHeader(kicker: kicker, onClose: onClose),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
