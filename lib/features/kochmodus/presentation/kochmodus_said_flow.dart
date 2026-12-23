import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';

/// One line the cook said or typed while cooking.
abstract final class KochmodusSaidFlow {
  const new _();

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
