import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/application/cook_line_named.dart';
import 'package:yamt/features/kochmodus/application/cook_said_weight.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

/// One line the cook said or typed while cooking.
abstract final class KochmodusSaidFlow {
  const new _();

  /// Takes [said] into the cooking [view] of [target], [stepLineIds] being the
  /// lines of the current step. Grams for the one line of that name
  /// (`cookLineNamed`) that counts no more go the way of grams typed in
  /// "Wiegen" (`KochmodusActionFlow.addBack`): the item the page knows, else
  /// "Welches nimmst du?", and closed without a pick nothing happens. Anything
  /// else is taken as said (`KochmodusActions.takeSaid`). "nein" takes either
  /// back. Returns the line a said amount landed on, `null` for a new line or
  /// when nothing was stored.
  static Future<String?> take(
    BuildContext context,
    KochmodusTarget target,
    KochmodusView view,
    String said, {
    required Set<String> stepLineIds,
  }) async {
    final localeCode = Localizations.localeOf(context).languageCode;
    final heard = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(kochmodusSaidControllerProvider(target).notifier);
    final weight = parseCookSaidWeight(said);
    final named = weight == null
        ? null
        : cookLineNamed(weight.name, view.run.lines);
    if (weight != null && named != null && named.settlement is LineIgnored) {
      final line = view.lines.firstWhere((line) => line.id == named.id);
      await KochmodusActionFlow.addBack(
        context,
        target,
        line,
        weighed: weight.grams,
      );
      // The page, and what it can take back, may be gone by now.
      if (!context.mounted) return null;
      final stored = await heard.keepWeighed(
        named,
        notWeighed: line.notWeighed,
      );
      return stored ? named.id : null;
    }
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
    return taken?.before == null ? null : taken!.lineId;
  }
}
