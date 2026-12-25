import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_timer_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_estimate_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_line_assign_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_timer_names.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_change_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Runs the actions of the cooking page and says when one fails.
///
/// The flows read the controller from the page's container, never through
/// a `WidgetRef`, so an action and its undo may finish after the page
/// closed.
abstract final class KochmodusActionFlow {
  const new _();

  /// Key of the snack bar after "Verwerfen".
  static const discardedKey = ValueKey<String>('kochmodus-discarded');

  /// Key of the snack bar after a line was removed on "Portion".
  static const lineRemovedKey = ValueKey<String>('kochmodus-line-removed');

  /// Runs [action] on the controller of [target]. When it fails, an error
  /// snack bar says [failed], else that the cooking could not be saved;
  /// not when the run ended meanwhile, because the page says that. Returns
  /// whether it worked.
  static Future<bool> run(
    BuildContext context,
    KochmodusTarget target,
    Future<bool> Function(KochmodusController controller) action, {
    String? failed,
  }) async =>
      await result(
        context,
        target,
        (controller) async => await action(controller) ? true : null,
        failed: failed,
      ) ??
      false;

  /// Like [run] for an action that returns a value, `null` when it failed.
  static Future<T?> result<T extends Object>(
    BuildContext context,
    KochmodusTarget target,
    Future<T?> Function(KochmodusController controller) action, {
    String? failed,
  }) async {
    final message = failed ?? AppLocalizations.of(context)!.kochmodusSaveFailed;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final provider = kochmodusControllerProvider(target);
    final value = await action(container.read(provider.notifier));
    if (value != null || !messenger.mounted) return value;
    final ended =
        container.read(provider.exists) &&
        (container.read(provider).value?.ended ?? false);
    if (!ended) {
      messenger.showAppSnackBar(message, tone: AppSnackBarTone.error);
    }
    return null;
  }

  /// "Timer" of a step, of the cooking list and of "Zutaten": asks how long,
  /// then starts a free timer ([kochmodusFreeTimerName]).
  static Future<void> startFreeTimer(
    BuildContext context,
    KochmodusTarget target,
    KochmodusView view,
  ) => startTimer(
    context,
    target,
    name: kochmodusFreeTimerName(AppLocalizations.of(context)!, view),
    choices: kochmodusTimerChoices,
    otherTime: true,
  );

  /// Starts the timer [name]: at once with the only one of [choices], else
  /// with the one the cook picks in the sheet, which with [otherTime] takes
  /// any time.
  static Future<void> startTimer(
    BuildContext context,
    KochmodusTarget target, {
    required String name,
    required List<Duration> choices,
    bool otherTime = false,
  }) async {
    final duration = choices.length == 1
        ? choices.single
        : await KochmodusTimerSheet.show(
            context,
            name: name,
            choices: choices,
            otherTime: otherTime,
          );
    if (duration == null || !context.mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    await run(
      context,
      target,
      (_) => container
          .read(kochmodusTimerControllerProvider(target).notifier)
          .startTimer(name, duration),
    );
  }

  /// "Wiegen" or "Ändern" of [line]: the sheet stores the grams, takes the
  /// line out of this cooking ("Weglassen") or stops counting it ("Nicht
  /// wiegen"). A left-out line comes back with "Doch dazugeben" or with grams,
  /// and grams make a "nicht gewogen" line an ordinary one.
  static Future<void> weigh(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final leftOut = line.settlement is LineIgnored && !line.notCounted;
    final answer = await KochmodusWeighSheet.showLine(
      context,
      title: line.text,
      sub: kochmodusWeighQuestion(l10n, line),
      line: (
        picture: KochmodusLinePicture(line: line),
        action: leftOut
            ? l10n.kochmodusWeighAddBackAction
            : l10n.kochmodusAssignIgnore,
        notWeighed: line.notCounted ? null : l10n.kochmodusWeighNotWeighAction,
      ),
    );
    if (answer == null || !context.mounted) return;
    final grams = answer.typed;
    if (answer.notWeighed || (grams == null && !leftOut)) {
      final said = _said(context, target);
      final app = Navigator.of(context, rootNavigator: true).context;
      final asked = KochmodusEstimateFlow.toEstimate(
        ProviderScope.containerOf(context, listen: false)
            .read(kochmodusControllerProvider(target).notifier)
            .viewWithoutRest(line.id),
        line.id,
      );
      final stored = await run(
        context,
        target,
        (controller) =>
            said.leaveOut(controller, line.id, notWeighed: answer.notWeighed),
      );
      if (stored && answer.notWeighed && asked != null && app.mounted) {
        unawaited(KochmodusEstimateFlow.estimate(app, target, asked));
      }
      return;
    }
    if (line.settlement is LineIgnored) {
      await addBack(context, target, line, weighed: grams);
    } else if (grams != null) {
      await run(
        context,
        target,
        (controller) => controller.weigh(line.id, grams),
      );
    }
  }

  /// "Doch dazugeben" of [line], or with the grams [weighed] typed on a line
  /// that counts no more: it is as it was before this page took it out, and
  /// weighs [weighed]. Where the page does not know that, or grams would have
  /// no food to count for, the cook picks one ("Welches nimmst du?"), which is
  /// stored together with the grams; closing the question changes nothing.
  /// The app never picks a food.
  static Future<void> addBack(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line, {
    int? weighed,
  }) async {
    final removed = _said(context, target).before(line.line);
    if (removed == null ||
        (weighed != null && removed.line.settlement is! LineAssigned)) {
      await KochmodusLineAssignFlow.store(
        context: context,
        target: target,
        line: line,
        answer: KochmodusChange.have,
        weighed: weighed,
      );
      return;
    }
    final restored = await run(
      context,
      target,
      (controller) => controller.undoRemove(removed),
    );
    if (!restored || weighed == null || !context.mounted) return;
    await run(
      context,
      target,
      (controller) => controller.weigh(line.id, weighed),
    );
  }

  // What this page can take back.
  static KochmodusSaidController _said(
    BuildContext context,
    KochmodusTarget target,
  ) => ProviderScope.containerOf(
    context,
    listen: false,
  ).read(kochmodusSaidControllerProvider(target).notifier);

  /// Removes [line] on "Portion" without asking and offers "Rückgängig",
  /// which brings it back as it was.
  static Future<void> removeLine(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line,
  ) async {
    final message = AppLocalizations.of(context)!
        .kochmodusLineRemoved(line.text);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final removed = await result(
      context,
      target,
      (controller) => controller.removeFromPortion(line.id),
    );
    if (removed == null || !messenger.mounted) return;
    messenger.showAppSnackBar(
      message,
      key: lineRemovedKey,
      onUndo: () => container
          .read(kochmodusControllerProvider(target).notifier)
          .undoRemove(removed),
    );
  }

  /// Asks whether to discard the run of [target] ("Verwerfen"), then discards
  /// it, closes the page of [context] and offers "Rückgängig", which stores
  /// the run again. What the run put into the Vorrat stays gone.
  static Future<void> discard(
    BuildContext context,
    KochmodusTarget target,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await askConfirmation(
      context,
      title: l10n.kochmodusDiscardQuestion,
      deed: l10n.cookingDiscardAction,
      consequence: l10n.kochmodusDiscardConsequence,
    );
    if (!confirmed || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final run = await result(
      context,
      target,
      (controller) => controller.discard(),
      failed: l10n.kochmodusDiscardFailed,
    );
    if (run == null) return;
    if (context.mounted) context.pop();
    if (!messenger.mounted) return;
    messenger.showAppSnackBar(
      l10n.kochmodusDiscarded,
      key: discardedKey,
      // Read again: the page's controller is gone by then.
      onUndo: () => container
          .read(kochmodusControllerProvider(target).notifier)
          .restore(run),
    );
  }
}
