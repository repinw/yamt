import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_save_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_keep_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Als Fassung merken?" on the end screen: what this cooking changed,
/// "Merken", which opens the save sheet, and "Nur dieses Mal". Once saved,
/// the line that says so stands in its place.
class KochmodusVersionCard extends ConsumerStatefulWidget {
  /// Creates the card [keep] of the cooking of [target].
  const new({required this.target, required this.keep, super.key});

  /// Key of the card.
  static const cardKey = ValueKey<String>('version-card');

  /// Key of "Merken".
  static const keepKey = ValueKey<String>('version-card-keep');

  /// Key of "Nur dieses Mal".
  static const skipKey = ValueKey<String>('version-card-skip');

  /// Key of the line in the card's place once saved.
  static const savedKey = ValueKey<String>('version-card-saved');

  /// The cooking; actions go to its keep controller.
  final KochmodusTarget target;

  /// What the card offers.
  final KochmodusKeep keep;

  @override
  ConsumerState<KochmodusVersionCard> createState() =>
      _KochmodusVersionCardState();
}

class _KochmodusVersionCardState extends ConsumerState<KochmodusVersionCard> {
  // The first tap holds while the sheet opens and is open.
  bool _isAnswering = false;

  KochmodusKeepController get _controller =>
      ref.read(kochmodusKeepControllerProvider(widget.target).notifier);

  Future<void> _merken() async {
    if (_isAnswering) return;
    _isAnswering = true;
    final controller = _controller;
    final names = await controller.names();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showAppSheet<RecipeSaveChoice>(
      context,
      builder: (context) => RecipeSaveSheet(
        difference: recipeDifferenceText(widget.keep.offer.difference, l10n),
        names: names,
        ownName: null,
        offerNew: true,
        onSave: (choice) => controller.save(choice.name),
      ),
    );
    _isAnswering = false;
  }

  void _skip() {
    if (_isAnswering) return;
    _isAnswering = true;
    _controller.skip();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(color: colors.muted);
    if (widget.keep.savedAs case final name?) {
      return SizedBox(
        key: KochmodusVersionCard.savedKey,
        width: double.infinity,
        child: Text(
          l10n.recipeVersionSaved(name),
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(color: colors.ink),
        ),
      );
    }
    final changes = RecipeDifference(
      portions: null,
      parts: widget.keep.offer.changes,
      stepsChanged: false,
    );
    // Side by side; with larger text one per row, so no word breaks.
    final isLarge = isLargeText(context);
    const size = Size(0, AppGraphit.buttonHeight);
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.xs);
    final buttons = [
      FilledButton(
        key: KochmodusVersionCard.keepKey,
        onPressed: _merken,
        style: FilledButton.styleFrom(minimumSize: size, padding: padding),
        child: Text(l10n.kochmodusKeepSaveAction, textAlign: TextAlign.center),
      ),
      OutlinedButton(
        key: KochmodusVersionCard.skipKey,
        onPressed: _skip,
        style: OutlinedButton.styleFrom(minimumSize: size, padding: padding),
        child: Text(
          l10n.kochmodusKeepOnlyThisTime,
          textAlign: TextAlign.center,
        ),
      ),
    ];
    return AppCard(
      key: KochmodusVersionCard.cardKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.kochmodusKeepVersionTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(color: colors.ink),
          ),
          Text(
            keepNumbersWithUnits(recipeDifferenceText(changes, l10n)),
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: colors.ink),
          ),
          Text(
            l10n.recipeVersionOriginalStays,
            textAlign: TextAlign.center,
            style: muted,
          ),
          if (isLarge)
            ...buttons
          else
            Row(
              spacing: AppSpacing.xs,
              children: [for (final button in buttons) Expanded(child: button)],
            ),
        ],
      ),
    );
  }
}
