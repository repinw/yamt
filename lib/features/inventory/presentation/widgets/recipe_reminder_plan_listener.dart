import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/recipe_plan_linker.dart';

/// Keeps the plans of Kochbuch recipes in step with what the household
/// cooked, here or on another device. Wraps the app.
class RecipeReminderPlanListener extends ConsumerWidget {
  /// Creates the listener around [child].
  const new({required this.child, super.key});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The linker listens to the cookings while it is watched.
    ref.watch(recipePlanLinkerProvider);
    return child;
  }
}
