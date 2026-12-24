import 'package:material_ui/material_ui.dart';

/// How a docked eat page lets go of the keyboard: a tap beside the fields, or
/// system back, leaves [number] at rest before it does anything else (K124,
/// K138).
class EatPageKeyboard extends StatefulWidget {
  /// Creates the keyboard handling around the page of [builder].
  const new({required this.number, required this.builder, super.key});

  /// The focus of the amount number, or null on a page without one.
  final FocusNode? number;

  /// Builds the page; its close button calls `close`.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  @override
  State<EatPageKeyboard> createState() => _EatPageKeyboardState();
}

class _EatPageKeyboardState extends State<EatPageKeyboard> {
  var _inset = 0.0;
  var _isClosing = false;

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

  @override
  Widget build(BuildContext context) {
    // A tap beside the fields, buttons and rows, which take their own taps,
    // closes the keyboard; what was typed stays.
    final page = GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: widget.builder(context, _close),
    );
    final number = widget.number;
    return ListenableBuilder(
      listenable: Listenable.merge([number]),
      child: page,
      builder: (context, child) => PopScope(
        canPop: _isClosing || !(number?.hasFocus ?? false),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) number?.unfocus();
        },
        child: child!,
      ),
    );
  }

  /// The close button leaves the page at once, also while the number has the
  /// focus. The number keeps it, so a question that keeps the page open
  /// leaves the keyboard as it was (K144).
  Future<void> _close() async {
    setState(() => _isClosing = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    // maybePop lets a PopScope of the page, such as one that holds the page
    // while it saves, keep it open.
    await Navigator.of(context).maybePop();
    if (mounted) setState(() => _isClosing = false);
  }
}
