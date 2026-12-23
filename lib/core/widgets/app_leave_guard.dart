import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sheet_constants.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks before a page or sheet closes while it holds input that is not saved.
///
/// While [isDirty] is true, every way out asks first with the question
/// [title] in a confirm dialog with a red button "Verwerfen" and the safe
/// button [keepLabel], "Weiter bearbeiten" without one: system back, a close
/// button that calls `Navigator.maybePop`, the X of an `AppSheet`, and for a
/// sheet also the scrim and a drag down. The deed button closes the page or
/// sheet without a result; any other way out of the question keeps it open.
/// While [isDirty] is false nothing changes.
///
/// [isDirty] is "differs from what the page showed when it opened"; the
/// caller computes it in its `build`, so it must rebuild when the input
/// changes. Saving pops the route directly, which never asks.
class AppLeaveGuard extends StatelessWidget {
  /// Creates the guard around [child].
  const new({
    required this.isDirty,
    required this.title,
    required this.consequence,
    required this.child,
    this.keepLabel,
    super.key,
  });

  /// Whether the input differs from the state the page opened with.
  final bool isDirty;

  /// The question, such as "Änderungen verwerfen?".
  final String title;

  /// One sentence of what is lost.
  final String consequence;

  /// The page or sheet that is guarded.
  final Widget child;

  /// The text of the safe button, such as "Weiter sammeln".
  final String? keepLabel;

  Future<void> _ask(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showAppConfirmDialog(
      context,
      title: title,
      deed: l10n.commonDiscardAction,
      consequence: consequence,
      safe: keepLabel ?? l10n.confirmKeepEditing,
    );
    if (discard && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final guarded = PopScope(
      canPop: !isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isDirty) unawaited(_ask(context));
      },
      child: child,
    );
    // A bottom sheet closes on a drag without asking the route, so a dirty
    // one takes the drag itself. The wrapper stays while the sheet is clean,
    // so the page below keeps its focus when the input turns dirty.
    if (ModalRoute.of(context) is ModalBottomSheetRoute) {
      return _SheetDragAsk(
        enabled: isDirty,
        onAsk: () => unawaited(_ask(context)),
        child: guarded,
      );
    }
    return guarded;
  }
}

/// Turns a drag down on a sheet into a question instead of closing it. While
/// not [enabled] it ignores drags.
class _SheetDragAsk extends StatefulWidget {
  const new({required this.enabled, required this.onAsk, required this.child});

  final bool enabled;
  final VoidCallback onAsk;
  final Widget child;

  @override
  State<_SheetDragAsk> createState() => _SheetDragAskState();
}

class _SheetDragAskState extends State<_SheetDragAsk> {
  double _dragged = 0;

  void _end(DragEndDetails details) {
    final height = context.size?.height ?? 0;
    final fast =
        (details.primaryVelocity ?? 0) > AppSheetTokens.dismissFlingVelocity;
    if (fast || _dragged > height * AppSheetTokens.dismissDragFraction) {
      widget.onAsk();
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: enabled ? (_) => _dragged = 0 : null,
      onVerticalDragUpdate: enabled
          ? (details) => _dragged += details.delta.dy
          : null,
      onVerticalDragEnd: enabled ? _end : null,
      child: widget.child,
    );
  }
}
