import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The stepper of the portions to cook, "− 4 Portionen +". Without
/// [onChanged] only the count shows.
class RecipePortionsRow extends StatelessWidget {
  /// Creates the stepper for [portions].
  const new({
    required this.portions,
    required this.onChanged,
    required this.countKey,
    required this.moreKey,
    super.key,
  });

  /// The portions to cook.
  final int portions;

  /// Called with the new portions; `null` leaves the buttons out.
  final ValueChanged<int>? onChanged;

  /// Key of the count.
  final Key countKey;

  /// Key of the button that adds a portion.
  final Key moreKey;

  /// The width the stepper takes with its buttons.
  double widthIn(BuildContext context) =>
      kMinInteractiveDimension * 2 +
      measureTextWidth(context, _label(context), _style(context));

  String _label(BuildContext context) =>
      AppLocalizations.of(context)!.cookPortionsLabel(portions);

  TextStyle? _style(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: FoodLabelColors.of(context).ink);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onChanged = this.onChanged;
    final colors = FoodLabelColors.of(context);
    return Material(
      color: colors.tile,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.rule),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onChanged != null)
              IconButton(
                tooltip: l10n.cookedPortionsLess,
                onPressed: portions > 1 ? () => onChanged(portions - 1) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
            Flexible(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: onChanged == null ? AppSpacing.md : 0,
                ),
                child: Text(
                  _label(context),
                  key: countKey,
                  style: _style(context),
                ),
              ),
            ),
            if (onChanged != null)
              IconButton(
                key: moreKey,
                tooltip: l10n.cookedPortionsMore,
                onPressed: () => onChanged(portions + 1),
                icon: const Icon(Icons.add_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
