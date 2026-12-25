import 'package:material_ui/material_ui.dart';

/// How a docked eat page lets go of the keyboard: a tap beside the fields
/// closes it, and a keyboard that closed by itself leaves no field with the
/// focus. That the first system back only closes the keyboard is up to the
/// `KeyboardBackScope` of the app (K124, K138).
class EatPageKeyboard extends StatefulWidget {
  /// Creates the keyboard handling around the page [child].
  const new({required this.child, super.key});

  /// The page.
  final Widget child;

  @override
  State<EatPageKeyboard> createState() => _EatPageKeyboardState();
}

class _EatPageKeyboardState extends State<EatPageKeyboard> {
  var _inset = 0.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    // The keyboard closed by itself, such as with the Android back key,
    // which the app does not hear: the field of this page that had it is at
    // rest, so no dialog brings the keyboard back to it.
    final scope = FocusScope.of(context, createDependency: false);
    if (_inset > 0 && inset == 0 && scope.hasFocus) {
      scope.focusedChild?.unfocus();
    }
    _inset = inset;
  }

  // A tap beside the fields, buttons and rows, which take their own taps,
  // closes the keyboard; what was typed stays.
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: widget.child,
  );
}
