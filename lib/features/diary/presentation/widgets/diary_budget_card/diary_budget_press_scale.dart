import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/app_spring_curve.dart';

/// Gives [child] a little while a finger rests on it, as the buttons of the
/// budget card do: it gives at once and springs back when the finger lifts.
/// It does not take the tap. Off when the system asks for less motion.
class DiaryBudgetPressScale extends StatefulWidget {
  /// Creates the press effect.
  const new({required this.child, super.key});

  /// The button.
  final Widget child;

  @override
  State<DiaryBudgetPressScale> createState() => _DiaryBudgetPressScaleState();
}

class _DiaryBudgetPressScaleState extends State<DiaryBudgetPressScale> {
  bool _pressed = false;

  void _press({required bool pressed}) {
    if (!mounted) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _press(pressed: true),
      onPointerUp: (_) => _press(pressed: false),
      onPointerCancel: (_) => _press(pressed: false),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? AppBudgetCard.pressScale : 1,
        // The button gives at once and springs back when let go.
        duration: reduceMotion || _pressed
            ? Duration.zero
            : AppDurations.spring,
        curve: const AppSpringCurve(),
        child: widget.child,
      ),
    );
  }
}
