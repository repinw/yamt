import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/domain/ingredient_input_split.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_prepare_actions.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_estimate_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_line_assign_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_change_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the rows of "Vorbereiten" and "Alles bereit" open.
abstract final class KochmodusRowFlow {
  const new _();

  /// The sheet of the answered [line] with the second line [note] of its row,
  /// then what the cook picked in it. Returns that action once it ran.
  static Future<KochmodusRowAction?> open(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line, {
    required String? note,
  }) async {
    final action = await KochmodusRowSheet.show(
      context,
      line: line,
      note: note,
    );
    if (action == null || !context.mounted) return null;
    Future<bool> store(KochmodusChange answer) => KochmodusLineAssignFlow.store(
      context: context,
      target: target,
      line: line,
      answer: answer,
    );
    Future<bool> run(
      Future<bool> Function(KochmodusController controller) change,
    ) => KochmodusActionFlow.run(context, target, change);
    final done = await switch (action) {
      KochmodusRowAction.amount => editAmount(context, target, line),
      KochmodusRowAction.swap => store(KochmodusChange.swap),
      KochmodusRowAction.shop => store(KochmodusChange.shop),
      KochmodusRowAction.ignore => store(KochmodusChange.ignore),
      KochmodusRowAction.unpick => run(
        (controller) => controller.unpick(line.id),
      ),
      KochmodusRowAction.notWeigh => KochmodusEstimateFlow.notWeigh(
        context,
        target,
        line.id,
      ),
    };
    return done ? action : null;
  }

  /// "Menge für dieses Kochen" of [line], or "Wiegen" where only a weight
  /// says what it takes. Returns whether an amount was stored.
  static Future<bool> editAmount(
    BuildContext context,
    KochmodusTarget target,
    KochmodusLineView line,
  ) async {
    if (line.weighsInstead) {
      await KochmodusActionFlow.weigh(context, target, line);
      return false;
    }
    final view = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(kochmodusControllerProvider(target)).value;
    if (view == null) return false;
    final choice = await KochmodusAmountSheet.show(
      context,
      line: line,
      portions: view.run.portions,
    );
    if (choice == null || !context.mounted) return false;
    return await KochmodusActionFlow.run(
      context,
      target,
      (controller) => controller.setAmount(
        line.id,
        choice.own,
        unit: line.parsed == null ? line.amountUnit : null,
      ),
    );
  }

  /// "Zutat hinzufügen": asks what comes in and adds it as open lines of this
  /// cooking, split at commas and semicolons; after a split, "Als eine Zeile"
  /// takes it back. Returns whether something was added.
  static Future<bool> addLines(
    BuildContext context,
    KochmodusTarget target,
  ) async {
    final text = await KochmodusTypeSheet.show(context);
    if (text == null || !context.mounted) return false;
    final texts = splitIngredientInput(text);
    if (texts.isEmpty) return false;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    // The page may be gone when "Als eine Zeile" is tapped.
    Future<void> merge(List<String> ids) async {
      final merged = await container
          .read(kochmodusControllerProvider(target).notifier)
          .mergeLines(ids, text);
      if (merged || !messenger.mounted) return;
      messenger.showAppSnackBar(
        l10n.kochmodusSaveFailed,
        tone: AppSnackBarTone.error,
      );
    }

    final ids = await KochmodusActionFlow.result(
      context,
      target,
      (controller) => controller.addLines(texts),
    );
    if (ids == null) return false;
    if (ids.length > 1 && messenger.mounted) {
      messenger.showAppSnackBar(
        l10n.cookbookSplitNote(ids.length),
        action: (
          label: l10n.cookbookSplitMerge,
          onPressed: () => unawaited(merge(ids)),
        ),
      );
    }
    return true;
  }
}
