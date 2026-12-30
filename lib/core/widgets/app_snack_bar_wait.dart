import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';

/// Waits until the bottom of the screen is still, so a snack bar comes only
/// where it can stay.
class AppSnackBarWait {
  /// What a waiting card would stand on, and since when that is still.
  ({AppSnackBarGround ground, Duration since})? _next;

  /// Since when the card waits.
  Duration? _start;

  /// Begins the wait anew.
  void restart() {
    _next = null;
    _start = null;
  }

  /// The ground below [overlay] once it is still in the frame at [now], else
  /// null. [isFirst] is true for a card that never showed: it does not wait
  /// when nothing moves.
  AppSnackBarGround? ground(
    OverlayState overlay,
    Duration now, {
    required bool isFirst,
  }) {
    final measured = appSnackBarGround(overlay);
    final start = _start ??= now;
    final isKeyboardClosing =
        MediaQuery.viewInsetsOf(overlay.context).bottom > 0 &&
        focusedFieldOnTopPage() == null &&
        now - start < AppDurations.snackBarKeyboardWait;
    if (isFirst && _next == null && !isKeyboardClosing) {
      return measured;
    }
    final next = _next;
    if (next == null || next.ground != measured || isKeyboardClosing) {
      _next = (ground: measured, since: now);
      return null;
    }
    return now - next.since < AppDurations.snackBarRest ? null : measured;
  }
}

/// The text field of the page on top that has the focus, so an open keyboard
/// belongs to it, or null. The keyboard of a page that closed is on its way
/// out.
FocusNode? focusedFieldOnTopPage() {
  final node = FocusManager.instance.primaryFocus;
  final focused = node?.context;
  return focused != null &&
          focused.mounted &&
          focused.findAncestorWidgetOfExactType<EditableText>() != null &&
          (ModalRoute.of(focused)?.isCurrent ?? true)
      ? node
      : null;
}
