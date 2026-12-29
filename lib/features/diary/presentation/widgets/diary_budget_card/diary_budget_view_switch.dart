import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_press_scale.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Übrig | Gegessen": whether the card's numbers show what is left or what
/// was eaten. Each segment's tap area is 48 high around the 36 high track.
/// Where it has less room than its names need, they get smaller.
class DiaryBudgetViewSwitch extends StatelessWidget {
  /// Creates the switch.
  const new({required this.showEaten, required this.onSelect, super.key});

  /// Whether "Gegessen" is selected.
  final bool showEaten;

  /// Called with true for "Gegessen", false for "Übrig".
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final scaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final names = _namesWidth(context, l10n);
        final room = constraints.maxWidth - _switchPadding - 1;
        final fitted = names <= room
            ? scaler
            : TextScaler.linear(_nameScale(context, scaler) * room / names);
        return Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical:
                      (AppSizes.minTapTarget - AppBudgetCard.viewSwitch) / 2,
                ),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.paper,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppBudgetCard.viewSwitchInset,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (eaten, label) in [
                    (false, l10n.diaryBudgetViewLeft),
                    (true, l10n.diaryBudgetViewEaten),
                  ])
                    Flexible(
                      // Each name gets room by its width.
                      flex: _segmentFlex(context, label, fitted),
                      child: _ViewSegment(
                        key: DiaryBudgetCardKeys.viewSegment(eaten: eaten),
                        label: label,
                        textScaler: fitted,
                        selected: showEaten == eaten,
                        onTap: () => onSelect(eaten),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Everything of the switch's width but its names.
const double _switchPadding =
    2 * AppBudgetCard.viewSwitchInset + 4 * AppSpacing.md;

TextStyle? _nameStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontFamily: AppFonts.geist);

/// Share of a segment in the switch, by the width it needs. A hundredth of a
/// pixel is close enough that no name loses its last letter to rounding.
int _segmentFlex(BuildContext context, String label, TextScaler scaler) {
  final name = measureTextWidth(
    context,
    label,
    _nameStyle(context),
    textScaler: scaler,
  );
  return ((name + 2 * AppSpacing.md) * 100).ceil();
}

/// How much [scaler] enlarges a name. Android scales small text more than
/// large text, so this holds only for the size of the names.
double _nameScale(BuildContext context, TextScaler scaler) {
  final size = _nameStyle(context)!.fontSize!;
  return scaler.scale(size) / size;
}

double _namesWidth(BuildContext context, AppLocalizations l10n) =>
    measureTextWidth(context, l10n.diaryBudgetViewLeft, _nameStyle(context)) +
    measureTextWidth(context, l10n.diaryBudgetViewEaten, _nameStyle(context));

/// Width that the [DiaryBudgetViewSwitch] takes with its names in full size.
double diaryBudgetViewSwitchWidth(BuildContext context) =>
    _switchPadding + _namesWidth(context, AppLocalizations.of(context)!);

class _ViewSegment extends StatelessWidget {
  const new({
    required this.label,
    required this.textScaler,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final TextScaler textScaler;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);

    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      child: DiaryBudgetPressScale(
        child: AppInkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Center(
              widthFactor: 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: selected ? colors.tile : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight:
                          AppBudgetCard.viewSwitch -
                          2 * AppBudgetCard.viewSwitchInset,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        label,
                        maxLines: 1,

                        textScaler: textScaler,
                        style: _nameStyle(context)?.copyWith(
                          color: selected ? colors.ink : colors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
