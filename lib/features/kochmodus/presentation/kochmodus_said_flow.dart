import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/features/kochmodus/domain/cook_voice_command.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_heard_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_timer_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_guide_index.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_timer_names.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook says or types while cooking.
abstract final class KochmodusSaidFlow {
  const new _();

  /// What was said or typed last on the place of [view] of [target].
  static KochmodusHeardControllerProvider heard(
    KochmodusTarget target,
    KochmodusView view,
  ) => kochmodusHeardControllerProvider(
    target,
    view.guide.isEmpty ? null : kochmodusGuideIndex(view),
  );

  /// Stops listening, asks what goes into the pot
  /// ([KochmodusTypeSheet]), keeps it for "Geschrieben: …" and acts on it
  /// ([act]).
  static Future<void> type(
    BuildContext context,
    KochmodusTarget target,
    KochmodusView view,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final voice = container.read(voiceSearchServiceProvider);
    if (voice.isListening) await voice.stopListening();
    if (!context.mounted) return;
    final text = await KochmodusTypeSheet.show(context);
    if (text == null || !context.mounted) return;
    // Another member may have moved the cooking while the cook typed.
    final now = container.read(kochmodusControllerProvider(target)).value;
    container.read(heard(target, now ?? view).notifier).hear(text, typed: true);
    await act(context, target, now ?? view, text);
  }

  /// Acts on what was [said] or typed on [view]: new lines or weights
  /// ([take]), "nein", and on a step "weiter", "zurück" and "Timer 5 Minuten".
  static Future<void> act(
    BuildContext context,
    KochmodusTarget target,
    KochmodusView view,
    String said,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final shown = heard(target, view);
    final guide = view.showGuide;
    final index = view.guide.isEmpty ? 0 : kochmodusGuideIndex(view);
    final stepLineIds = {
      if (guide && view.guide.isNotEmpty)
        for (final line in view.guide[index].uses) line.line.id,
    };
    Future<void> run(
      Future<bool> Function(KochmodusController controller) action,
    ) async {
      if (!context.mounted) return;
      await KochmodusActionFlow.run(context, target, action);
    }

    switch (parseCookVoiceCommand(said)) {
      case CookVoiceAddLines(:final lines):
        for (final line in lines) {
          if (!context.mounted) return;
          final landed = await take(
            context,
            target,
            // The lines before may have changed the cooking.
            container.read(kochmodusControllerProvider(target)).value ?? view,
            line,
            stepLineIds: stepLineIds,
          );
          if (landed == null || !context.mounted) continue;
          container.read(shown.notifier).weighed(landed);
        }
      case CookVoiceUndo():
        await run(
          container
              .read(kochmodusSaidControllerProvider(target).notifier)
              .undoLast,
        );
      case CookVoiceNext() when guide && index < view.guide.length - 1:
        await run((controller) => controller.guideTo(index + 1));
      case CookVoiceBack() when guide && index > 0:
        await run((controller) => controller.guideTo(index - 1));
      case CookVoiceTimer(:final duration) when guide:
        // Its own name, beside those of the step's time buttons.
        final label = kochmodusFreeTimerName(
          AppLocalizations.of(context)!,
          view,
        );
        await run(
          (_) => container
              .read(kochmodusTimerControllerProvider(target).notifier)
              .startTimer(label, duration),
        );
      case CookVoiceNext() || CookVoiceBack() || CookVoiceTimer() || null:
        // Heard, but nothing to do here; "Gehört" shows it.
        return;
    }
  }

  /// Takes [said] into the cooking [view] of [target], [stepLineIds] being the
  /// lines of the current step (`KochmodusActions.takeSaid`). Where it names a
  /// line that counts no more (`KochmodusSaid.askGrams`), its grams go the way
  /// of grams typed in "Wiegen" (`KochmodusActionFlow.addBack`): the item the
  /// page knows, else "Welches nimmst du?", and closed without a pick nothing
  /// happens. "nein" takes either back. Returns the line a said amount landed
  /// on, `null` for a new line or when nothing was stored.
  static Future<String?> take(
    BuildContext context,
    KochmodusTarget target,
    KochmodusView view,
    String said, {
    required Set<String> stepLineIds,
  }) async {
    final localeCode = Localizations.localeOf(context).languageCode;
    final container = ProviderScope.containerOf(context, listen: false);
    final heard = container.read(
      kochmodusSaidControllerProvider(target).notifier,
    );
    final taken = await KochmodusActionFlow.result(
      context,
      target,
      (controller) => heard.take(
        controller,
        said,
        items: view.items,
        localeCode: localeCode,
        stepLineIds: stepLineIds,
      ),
    );
    final before = taken?.before;
    if (taken == null || before == null) return null;
    final grams = taken.askGrams;
    if (grams == null) return taken.lineId;
    if (!context.mounted) return null;
    // [view] may be older than the run the line was found in.
    final line = container
        .read(kochmodusControllerProvider(target))
        .value
        ?.lines
        .firstWhereOrNull((line) => line.id == taken.lineId);
    if (line == null) return null;
    await KochmodusActionFlow.addBack(context, target, line, weighed: grams);
    // The page, and what it can take back, may be gone by now.
    if (!context.mounted) return null;
    final stored = await heard.keepWeighed(
      before,
      notWeighed: taken.notWeighed,
    );
    return stored ? taken.lineId : null;
  }
}
