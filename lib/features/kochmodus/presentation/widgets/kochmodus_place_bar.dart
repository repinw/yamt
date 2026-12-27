import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_place.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_edge_fade.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bar of places of the cooking: "Bereitlegen", "Utensilien", the steps
/// (or "Kochen") and "Portionen". It scrolls sideways as one and brings the
/// place the cook is on to its middle. The places visited, those up to the
/// furthest one reached in the order of the cooking, are filled, those after
/// it only outlined.
class KochmodusPlaceBar extends StatelessWidget {
  /// Creates the bar of [places] with the cook on [here].
  const new({
    required this.places,
    required this.here,
    required this.reached,
    required this.locked,
    required this.onSelect,
    super.key,
  });

  /// The places, in the bar's order.
  final List<KochmodusPlace> places;

  /// The place the cook is on.
  final KochmodusPlace here;

  /// How far the cook got ([kochmodusPlaceOrder]), at least as far as [here].
  final int reached;

  /// Whether the steps and "Portionen" cannot open yet; they show faded and
  /// do nothing.
  final bool locked;

  /// Opens the place.
  final ValueChanged<KochmodusPlace> onSelect;

  bool _isLocked(KochmodusPlace place) =>
      locked &&
      (place.spot == KochmodusSpot.cooking ||
          place.spot == KochmodusSpot.portions);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KochmodusEdgeFade(
      padding: AppSpacing.xl,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Below, the touch areas of the places are gap enough.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xxs,
          AppSpacing.xl,
          0,
        ),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            for (final place in places)
              _Place(
                key: ValueKey<KochmodusPlace>(place),
                label: switch (place.spot) {
                  KochmodusSpot.utensils => l10n.kochmodusBarUtensils,
                  KochmodusSpot.ready => l10n.kochmodusBarGetReady,
                  KochmodusSpot.cooking => switch (place.guide) {
                    final guide? => '${guide + 1}',
                    null => l10n.cookStepCooking,
                  },
                  KochmodusSpot.portions => l10n.cookedPortions,
                },
                // A step shows its number alone and is read as "Schritt 4".
                spoken: switch (place.guide) {
                  final guide? => l10n.kochmodusLineSteps('${guide + 1}'),
                  null => null,
                },
                current: place == here,
                visited: kochmodusPlaceOrder(place) <= reached,
                onTap: _isLocked(place) ? null : () => onSelect(place),
              ),
          ],
        ),
      ),
    );
  }
}

// One place; it scrolls into view when the cook comes to it.
class _Place extends StatefulWidget {
  const new({
    required this.label,
    required this.spoken,
    required this.current,
    required this.visited,
    required this.onTap,
    super.key,
  });

  final String label;

  // What is read out instead of [label], `null` for [label] itself.
  final String? spoken;
  final bool current;
  final bool visited;

  // `null` while the place is locked.
  final VoidCallback? onTap;

  @override
  State<_Place> createState() => _PlaceState();
}

class _PlaceState extends State<_Place> {
  @override
  void initState() {
    super.initState();
    if (widget.current) _show();
  }

  @override
  void didUpdateWidget(_Place oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.current && !oldWidget.current) _show();
  }

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    Scrollable.ensureVisible(
      context,
      alignment: 0.5,
      duration: AppGraphit.stateChange,
    );
  });

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final (fill, ink, edge) = widget.current
        ? (colors.accent, colors.onAccent, colors.accent)
        : widget.visited
        ? (colors.card, colors.ink, colors.card)
        : (colors.paper, colors.muted, colors.rule);
    final faded = widget.onTap == null;
    final label = Theme.of(context).textTheme.labelMedium;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: widget.current,
        enabled: !faded,
        // The place looks lower than its touch area: a tap just above or
        // below it counts too.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: AppHapticFeedback.wrap(widget.onTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical:
                  (kMinInteractiveDimension - AppGraphit.compactHeight) / 2,
            ),
            child: Material(
              color: fill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: edge),
              ),
              clipBehavior: Clip.antiAlias,
              child: AppInkWell(
                onTap: widget.onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppGraphit.buttonHeight,
                    minHeight: AppGraphit.compactHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.tight,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        widget.label,
                        semanticsLabel: widget.spoken,
                        style: label?.copyWith(
                          color: faded
                              ? ink.withValues(
                                  alpha: AppOpacities.disabledContent,
                                )
                              : ink,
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
