import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/household/application/household_access_lost_notice.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tells the user once, on whatever screen is open, that the server ended
/// their membership in the shared household and the app shows their own
/// household again. Wraps the app above its navigator.
class HouseholdAccessLostListener extends ConsumerStatefulWidget {
  /// Creates the listener around [child].
  const new({required this.child, super.key});

  /// The app.
  final Widget child;

  @override
  ConsumerState<HouseholdAccessLostListener> createState() =>
      _HouseholdAccessLostListenerState();
}

class _HouseholdAccessLostListenerState
    extends ConsumerState<HouseholdAccessLostListener> {
  /// Whether a dialog is open or waits for the navigator.
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    // A notice that is already raised when the app builds counts too.
    ref.listenManual(
      householdAccessLostNoticeProvider.select((notice) => notice.raised),
      (_, raised) {
        if (raised) {
          _show();
        }
      },
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _show() {
    if (_pending) {
      return;
    }
    _pending = true;
    _openWhenReady();
  }

  /// Opens the dialog on the router's navigator, which sits below this widget
  /// and may not exist yet: then it tries again after the next frame.
  void _openWhenReady() {
    if (!mounted) {
      _pending = false;
      return;
    }
    final navigator = ref
        .read(appRouterProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    if (navigator == null) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _openWhenReady())
        ..scheduleFrame();
      return;
    }
    unawaited(
      _showDialog(
        navigator,
        ref.read(householdAccessLostNoticeProvider.notifier),
      ),
    );
  }

  Future<void> _showDialog(
    BuildContext navigator,
    HouseholdAccessLostNotice notice,
  ) async {
    final l10n = AppLocalizations.of(navigator)!;
    await showDialog<void>(
      context: navigator,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.householdAccessLostTitle),
        content: Text(l10n.householdAccessLostBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
    _pending = false;
    notice.acknowledge();
  }
}
