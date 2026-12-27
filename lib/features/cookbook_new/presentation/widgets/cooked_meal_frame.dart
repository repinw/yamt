import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_scaffold.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The frame of the "Gekocht" step around the meal in the pot: how the step
/// closes, and what shows while the meal loads or when it is not found.
class CookedMealFrame extends StatelessWidget {
  /// Creates the frame for [meal].
  const new({
    required this.meal,
    required this.waitedForMeal,
    required this.discardable,
    required this.onDiscard,
    required this.builder,
    super.key,
  });

  /// The meal in the pot as the stream has it.
  final AsyncValue<PreparedMeal?> meal;

  /// Whether a missing meal counts as not found instead of not arrived yet.
  final bool waitedForMeal;

  /// Whether closing may discard the meal now, if it is a combined one.
  final bool discardable;

  /// Discards a combined meal.
  final VoidCallback onDiscard;

  /// Builds the step for the arrived meal.
  final Widget Function(PreparedMeal meal) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A combined meal is not cooked yet: leaving it gives its foods back.
    final isCombined = meal.value?.isCombined ?? false;
    // A meal on its way may be a combined one, so the page waits for it,
    // unless it never arrives.
    final isWaiting = meal.value == null && !waitedForMeal && !meal.hasError;
    final mayClose = !isCombined && !isWaiting;
    final mayDiscard = isCombined && discardable;

    return PopScope(
      canPop: mayClose,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && mayDiscard) {
          onDiscard();
        }
      },
      child: CookedMealScaffold(
        kicker: isCombined ? l10n.cookedCombinedKicker : l10n.cookedKicker,
        onClose: mayClose
            ? context.pop
            : mayDiscard
            ? onDiscard
            : null,
        child: meal.when(
          data: (meal) => switch (meal) {
            final meal? => builder(meal),
            // A meal saved just now may still be on its way. A meal that was
            // here and is gone closes the page instead.
            null when waitedForMeal => Center(
              child: Text(l10n.cookedLoadFailed),
            ),
            null => const AppLoadingView(),
          },
          loading: () => const AppLoadingView(),
          error: (_, _) => Center(child: Text(l10n.cookedLoadFailed)),
        ),
      ),
    );
  }
}
