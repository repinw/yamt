import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'thrown_away_meals_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Closes a Vorrat meal page when its meal is gone.
abstract final class PreparedMealGoneFlow {
  /// Closes the page of the meal [mealId] and says so when the meal leaves
  /// the Vorrat after the page saw it, for example when someone in the
  /// household ate it up or unbundled it. A meal that this device throws
  /// away whole closes the page without a message. Call it from the page's
  /// `build`.
  static void closeWhenGone(
    WidgetRef ref,
    BuildContext context,
    String mealId,
  ) {
    ref.listen(livePreparedMealProvider(mealId), (previous, next) {
      if (previous?.value != null && next.hasValue && next.value == null) {
        final thrownAway = ref
            .read(thrownAwayMealsControllerProvider)
            .contains(mealId);
        close(context, silently: thrownAway);
        if (thrownAway) {
          final marks = ref.read(thrownAwayMealsControllerProvider.notifier);
          // Later, so that every page of the meal has read the mark.
          scheduleMicrotask(() => marks.remove(mealId));
        }
      }
    });
  }

  /// Closes the page of the meal [mealId] at [context] with [message] when
  /// the meal leaves the pot while the page is open, for example because
  /// another device cooked it, but not while [unless] holds. The snack bar
  /// gets [key].
  static void closeWhenOutOfPot(
    WidgetRef ref,
    BuildContext context,
    String mealId, {
    required String message,
    required bool Function() unless,
    Key? key,
  }) {
    ref.listen(livePreparedMealProvider(mealId), (previous, next) {
      if ((previous?.value?.isInPot ?? false) &&
          next.value?.isInPot == false &&
          !unless()) {
        close(context, message: message, key: key);
      }
    });
  }

  /// Closes the page of a meal that is gone, together with every sheet or
  /// dialog open on top of it, and shows [message], by default "Mahlzeit
  /// nicht mehr im Vorrat", unless [silently]. Does nothing when the page is
  /// already closing, for example because a meal page below it closed it
  /// first.
  static void close(
    BuildContext context, {
    String? message,
    Key? key,
    bool silently = false,
  }) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) {
      return;
    }
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = message ?? AppLocalizations.of(context)!.preparedMealGone;
    navigator
      ..popUntil((top) => top == route)
      ..pop();
    if (!silently) {
      _showOutsideBuild(messenger, text, key: key);
    }
  }

  /// Shows [text] at once, or after the frame while one builds the widget
  /// tree: Riverpod can notify then, and no snack bar can be shown.
  static void _showOutsideBuild(
    ScaffoldMessengerState messenger,
    String text, {
    Key? key,
  }) {
    void show() {
      if (messenger.mounted) {
        messenger.showAppSnackBar(text, key: key);
      }
    }

    final binding = WidgetsBinding.instance;
    if (binding.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      show();
      return;
    }
    binding.addPostFrameCallback((_) => show());
  }
}
