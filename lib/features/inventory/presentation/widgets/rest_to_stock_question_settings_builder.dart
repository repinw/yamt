import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/controllers/rest_to_stock_question_controller.dart';

/// Builds the control of the question "Soll der Rest in den Vorrat?" after
/// eating less than a package.
///
/// Public edge for surfaces owned by other features (the settings page):
/// they get the current value and the setter without reaching into the
/// controller.
class RestToStockQuestionSettingsBuilder extends ConsumerWidget {
  /// Creates the settings builder.
  const new({required this.builder, super.key});

  /// Builds the control from whether the question shows and its setter.
  final Widget Function(
    BuildContext context, {
    required bool enabled,
    required ValueChanged<bool> setEnabled,
  })
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => builder(
    context,
    enabled: ref.watch(restToStockQuestionControllerProvider),
    setEnabled: (enabled) => unawaited(
      ref
          .read(restToStockQuestionControllerProvider.notifier)
          .setEnabled(enabled: enabled),
    ),
  );
}
