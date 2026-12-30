import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_bottom_frame.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/home_nav_action.dart';
import 'package:yamt/core/widgets/home_nav_entry.dart';
import 'package:yamt/core/widgets/home_nav_item.dart';
import 'package:yamt/core/widgets/home_nav_label_sizes.dart';

/// Bottom navigation bar used by the home shell pages.
///
/// The tabs sit in a floating capsule. Beside it stands the tab's [action]
/// as a lime button with a plus and the action's word, of one size for all.
/// Both stand on an [AppBottomFrame]. The box ends at the top edge of that
/// frame, so its height is the space a page has to leave free.
///
/// The four tab words share one size: the largest at which every word fits
/// its tab with [AppGraphit.navWordGap] on each side, never above the scaled
/// label size. The action word fits its button the same way and is never
/// larger than the tab words.
class HomeBottomNavBar extends StatelessWidget {
  /// The home bottom nav bar.
  const new({
    required this.entries,
    required this.action,
    required this.bottomMargin,
    super.key,
  });

  /// Key of the action button.
  static const actionKey = ValueKey<String>('home-nav-action');

  /// The entries.
  final List<HomeNavEntry> entries;

  /// The action of the current tab.
  final HomeNavAction action;

  /// Gap to the system navigation below the bar, see `homeBarBottomMargin`.
  final double bottomMargin;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => _build(
        context,
        homeNavLabelSizes(
          context,
          width:
              constraints.maxWidth - MediaQuery.paddingOf(context).horizontal,
          words: [for (final entry in entries) entry.item.label],
          actionWord: action.label,
        ),
      ),
    );
  }

  Widget _build(BuildContext context, HomeNavLabelSizes sizes) {
    final colors = FoodLabelColors.of(context);
    final capsule = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.rule, width: AppFoodLabel.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppGraphit.navCapsulePadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final entry in entries)
              Expanded(
                child: _HomeBottomNavItemButton(
                  item: entry.item,
                  sizes: sizes,
                  isSelected: entry.isSelected,
                  onTap: entry.onTap,
                ),
              ),
          ],
        ),
      ),
    );
    return AppBottomFrame(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: bottomMargin,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppGraphit.navBarHeight,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  Expanded(child: capsule),
                  _ActionButton(action: action, sizes: sizes),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ground of a bar at the bottom of a page: it paints the page's paper
/// colour solid behind [child], so nothing of the page shows
/// beside or around it, and fades the page softly into it above its top edge.
///
/// The fade is painted outside the box, so the box has the size of [child]
/// and that is the space a page has to leave free. The fade is to look at;
/// taps in it reach the page.
class HomeBarBackdrop extends StatelessWidget {
  /// Creates the ground of a bar around [child].
  const new({
    required this.child,
    this.fadeHeight = AppGraphit.navBarFade,
    this.fadesBelow = false,
    this.fadeKey,
    super.key,
  });

  /// The bar, usually a [SafeArea] with its margins.
  final Widget child;

  /// How far above the bar the page fades out.
  final double fadeHeight;

  /// Whether the fade lies below the box instead, for a page that scrolls
  /// away under an edge at its top.
  final bool fadesBelow;

  /// Key of the fade.
  final Key? fadeKey;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: ColoredBox(color: colors.paper)),
        Positioned(
          left: 0,
          right: 0,
          top: fadesBelow ? null : -fadeHeight,
          bottom: fadesBelow ? -fadeHeight : null,
          height: fadeHeight,
          child: IgnorePointer(
            child: DecoratedBox(
              key: fadeKey,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: fadesBelow
                      ? Alignment.topCenter
                      : Alignment.bottomCenter,
                  end: fadesBelow
                      ? Alignment.bottomCenter
                      : Alignment.topCenter,
                  colors: [colors.paper, colors.paper.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const new({required this.action, required this.sizes});

  final HomeNavAction action;
  final HomeNavLabelSizes sizes;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Semantics(
      button: true,
      label: action.label,
      excludeSemantics: true,
      child: SizedBox(
        width: AppGraphit.navActionWidth,
        child: Material(
          color: colors.accent,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: AppInkWell(
            key: HomeBottomNavBar.actionKey,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            onTap: () {
              AppHapticFeedback.mediumImpact();
              action.onPressed();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppGraphit.navWordGap,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.xxs,
                children: [
                  Icon(
                    Icons.add_rounded,
                    color: colors.onAccent,
                    size: AppSizes.homeBottomNavIcon,
                  ),
                  HomeNavWord(
                    label: action.label,
                    height: sizes.height,
                    style: homeNavLabelStyle(
                      context,
                      colors.onAccent,
                      weight: FontWeight.w600,
                      fontSize: sizes.action,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBottomNavItemButton extends StatelessWidget {
  const new({
    required this.item,
    required this.sizes,
    required this.isSelected,
    required this.onTap,
  });
  final HomeNavItem item;
  final HomeNavLabelSizes sizes;
  final bool isSelected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final radius = BorderRadius.circular(AppGraphit.navTabRadius);
    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: AnimatedContainer(
        duration: AppDurations.homeBottomNavIndicator,
        decoration: BoxDecoration(
          color: isSelected ? colors.track : Colors.transparent,
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: AppInkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.xxs,
              children: [
                Icon(
                  item.icon,
                  color: isSelected ? colors.accentText : colors.muted,
                  size: AppSizes.homeBottomNavIcon,
                ),
                HomeNavWord(
                  label: item.label,
                  height: sizes.height,
                  style: homeNavLabelStyle(
                    context,
                    isSelected ? colors.ink : colors.muted,
                    weight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: sizes.tab,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
