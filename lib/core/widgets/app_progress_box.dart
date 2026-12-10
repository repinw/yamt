import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';

/// Blocks the page with a small box in the middle until [work] ends, and
/// shows [label] as the line of what runs.
///
/// The box closes by itself and returns the value of [work]. "Abbrechen" and
/// system back close the box and return null; a tap on the
/// scrim does nothing. When [work] throws, the box closes and the returned
/// future completes with the same error. A result or an error that comes after
/// a cancel is dropped. The box removes only its own route, so a window that
/// opened above it meanwhile stays. Use it only where the page must not be
/// used meanwhile; otherwise a busy `AppProgressButton` shows the progress.
Future<T?> showAppProgressBox<T>(
  BuildContext context, {
  required String label,
  required Future<T> work,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final result = Completer<T?>();
  unawaited(
    work.then(
      (value) {
        if (!result.isCompleted) {
          result.complete(value);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!result.isCompleted) {
          result.completeError(error, stackTrace);
        }
      },
    ),
  );
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AppProgressBox<T>(
      label: label,
      result: result,
    ),
  );
  navigator.push(route);
  try {
    return await result.future;
  } finally {
    if (route.isActive) {
      navigator.removeRoute(route);
    }
  }
}

/// The box of [showAppProgressBox]: a spinner, one line and "Abbrechen".
class AppProgressBox<T> extends StatelessWidget {
  /// Creates the box that completes [result] with null when the user cancels.
  const new({
    required this.label,
    required this.result,
    super.key,
  });

  /// Key of the "Abbrechen" button.
  static const cancelKey = Key('app_progress_box_cancel');

  /// The line of what runs.
  final String label;

  /// The outcome of the box; "Abbrechen" and system back complete it.
  final Completer<T?> result;

  void _cancel() {
    if (result.isCompleted) {
      return;
    }
    result.complete(null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _cancel();
        }
      },
      child: Dialog(
        child: Padding(
          padding: AppInsets.dialogPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xl,
            children: [
              const SizedBox.square(
                dimension: AppSizes.progressBoxSpinner,
                child: CircularProgressIndicator(),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              TextButton(
                key: cancelKey,
                onPressed: _cancel,
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
