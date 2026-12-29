import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_shake_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Builds the control of the shake switch for the settings page: the current
/// value and the setter, without reaching into the controller.
class FeedbackShakeSettingsBuilder extends ConsumerWidget {
  /// Creates the settings builder.
  const new({required this.builder, super.key});

  /// Builds the control from whether shaking is on and its setter.
  final Widget Function(
    BuildContext context, {
    required bool enabled,
    required ValueChanged<bool> setEnabled,
  })
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => builder(
    context,
    enabled: ref.watch(feedbackShakeControllerProvider),
    setEnabled: (enabled) => unawaited(_save(context, ref, enabled: enabled)),
  );

  Future<void> _save(
    BuildContext context,
    WidgetRef ref, {
    required bool enabled,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context)!.feedbackShakeSaveFailed;
    final saved = await ref
        .read(feedbackShakeControllerProvider.notifier)
        .setEnabled(enabled: enabled);
    if (!saved) messenger.showAppSnackBar(failed, tone: AppSnackBarTone.error);
  }
}
