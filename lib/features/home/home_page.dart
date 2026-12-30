import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/exclusive_runner.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/content_visibility.dart';
import 'package:yamt/core/widgets/home_action_entry.dart';
import 'package:yamt/core/widgets/home_bar_bottom_margin.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/core/widgets/home_nav_action.dart';
import 'package:yamt/core/widgets/home_shell_chrome.dart';
import 'package:yamt/core/widgets/home_shell_menu_scope.dart';
import 'package:yamt/core/widgets/size_reporter.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_recipe_actions.dart';
import 'package:yamt/features/diary/presentation/diary_tab_change_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_bar_slot.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_quick_eat_actions.dart';
import 'package:yamt/features/home/domain/home_action_ranking.dart';
import 'package:yamt/features/home/presentation/controllers/home_action_usage_controller.dart';
import 'package:yamt/features/home/presentation/models/home_slide_panel.dart';
import 'package:yamt/features/home/presentation/widgets/home_action_panel.dart';
import 'package:yamt/features/home/presentation/widgets/home_menu_panel.dart';
import 'package:yamt/features/home/presentation/widgets/home_nav_entries.dart';
import 'package:yamt/features/home/presentation/widgets/home_slide_menu.dart';
import 'package:yamt/features/home/presentation/widgets/inventory_add_actions.dart';
import 'package:yamt/features/home/presentation/widgets/progress_actions.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Shell page that hosts the main app tabs and shared home chrome.
class HomePage extends ConsumerStatefulWidget {
  /// The home page.
  const new({required this.navigationShell, super.key});

  /// The navigation shell.
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with RouteAware {
  RouteObserver<ModalRoute<void>>? _routeObserver;

  /// Whether the side menu or the action panel is open.
  var _isMenuOpen = false;

  /// What the slide panel shows; it stays set while the panel closes, so the
  /// right content slides away.
  HomeSlidePanel _panel = const HomeSideMenuPanel();

  /// Whether a sheet, dialog, or page covers the shell.
  var _isCovered = false;

  /// Height of the home bar as it is laid out now, with the system
  /// navigation below it; it grows with the text size.
  var _barHeight = 0.0;

  /// Opens one weight entry at a time, also on a double tap (#703).
  final _weightEntry = ExclusiveRunner();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (_routeObserver == null && route != null) {
      final observer = ref.read(appRouteObserverProvider)
        ..subscribe(this, route);
      _routeObserver = observer;
    }
  }

  @override
  void didPushNext() => setState(() => _isCovered = true);

  @override
  void didPopNext() => setState(() => _isCovered = false);

  @override
  void didUpdateWidget(HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Leaving the diary resets its day (#753).
    if (oldWidget.navigationShell.currentIndex == homeDiaryBranchIndex &&
        widget.navigationShell.currentIndex != homeDiaryBranchIndex) {
      diaryTabLeft(ref);
    }
  }

  @override
  void dispose() {
    _routeObserver?.unsubscribe(this);
    super.dispose();
  }

  void _onTabTapped(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _onBarSize(Size size) {
    if (mounted && size.height != _barHeight) {
      setState(() => _barHeight = size.height);
    }
  }

  void _open(HomeSlidePanel panel) {
    // The panel fills the screen down to its lowest entry (core SB2).
    ScaffoldMessenger.of(context).hideAppSnackBar();
    setState(() {
      _panel = panel;
      _isMenuOpen = true;
    });
  }

  void _closeMenu() => setState(() => _isMenuOpen = false);

  HomeTabType _currentTab() {
    return switch (widget.navigationShell.currentIndex) {
      homeInventoryBranchIndex => HomeTabType.inventory,
      homeDiaryBranchIndex => HomeTabType.diary,
      homeCookbookBranchIndex => HomeTabType.cookbook,
      homeProgressBranchIndex => HomeTabType.progress,
      _ => HomeTabType.inventory, // coverage:ignore-line
    };
  }

  /// Word of the action button of [tab].
  String _actionLabel(AppLocalizations l10n, HomeTabType tab) {
    return switch (tab) {
      HomeTabType.inventory => l10n.inventoryDockAddAction,
      HomeTabType.diary => l10n.homeActionEat,
      HomeTabType.cookbook => l10n.cookbookNewRecipeFab,
      HomeTabType.progress => l10n.homeActionProgress,
    };
  }

  /// What the action button does: it opens the actions of the tab.
  void _onActionPressed() => _open(const HomeTabActionsPanel());

  /// The meal time whose page the diary shows, or null. That page has no
  /// bottom bar, and what is added from it lands at its meal time.
  MealType? get _mealPage {
    final name = widget
        .navigationShell
        .shellRouteContext
        .routerState
        .pathParameters[AppRoutes.homeDiaryMealParam];
    return MealType.values.asNameMap()[name];
  }

  /// The actions of [tab] for the action panel.
  List<HomeActionSection> _actions(HomeTabType tab) {
    return switch (tab) {
      HomeTabType.inventory => inventoryAddActions(context, ref),
      HomeTabType.diary => diaryQuickEatActions(
        context,
        ref,
        mealType: _mealPage,
      ),
      HomeTabType.cookbook => cookbookRecipeActions(context, ref),
      HomeTabType.progress => progressActions(
        context,
        weightEntry: _weightEntry,
      ),
    };
  }

  /// The action panel of [tab]; its most used action is drawn in lime.
  Widget _buildActionPanel(HomeTabType tab) {
    final sections = _actions(tab);
    final counts = ref.watch(homeActionUsageControllerProvider);
    final mostUsed = mostUsedAction(counts, [
      for (final section in sections)
        for (final entry in section.entries) ?_usageId(entry),
    ]);
    return HomeActionPanel(
      sections: sections,
      onClose: _closeMenu,
      highlightedKey: mostUsed == null ? null : ValueKey<String>(mostUsed),
      onUsed: (entry) {
        if (_usageId(entry) case final id?) {
          unawaited(
            ref.read(homeActionUsageControllerProvider.notifier).record(id),
          );
        }
      },
    );
  }

  /// Id under which taps on [entry] are counted: its string key.
  String? _usageId(HomeActionEntry entry) => switch (entry.key) {
    ValueKey<String>(:final value) => value,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentTab = _currentTab();
    return HomeSlideMenu(
      isOpen: _isMenuOpen,
      onClose: _closeMenu,
      fromEnd: _panel is! HomeSideMenuPanel,
      menu: switch (_panel) {
        HomeSideMenuPanel() => HomeMenuPanel(onClose: _closeMenu),
        HomeTabActionsPanel() => _buildActionPanel(currentTab),
      },
      child: _buildShell(l10n, currentTab),
    );
  }

  Widget _bottomNav(AppLocalizations l10n, HomeTabType currentTab) =>
      AppSnackBarFloor(
        surface: FoodLabelColors.of(context).tile,
        enabled: _mealPage == null && !_isMenuOpen,
        child: HomeBottomNavBar(
          bottomMargin: homeBarBottomMargin(context),
          entries: homeNavEntries(
            l10n,
            currentTab: currentTab,
            onTabTapped: _onTabTapped,
          ),
          action: HomeNavAction(
            label: _actionLabel(l10n, currentTab),
            onPressed: _onActionPressed,
          ),
        ),
      );

  Widget _buildShell(AppLocalizations l10n, HomeTabType currentTab) {
    return Scaffold(
      extendBody: true,
      body: HomeShellMenuScope(
        openMenu: () => _open(const HomeSideMenuPanel()),
        openActions: _onActionPressed,
        isMenuOpen: _isMenuOpen,
        closeMenu: _closeMenu,
        child: Stack(
          children: [
            // The tab pages see the bar and a gap above it as bottom padding,
            // so their SafeArea and lists clear both.
            Builder(
              builder: (context) {
                final media = MediaQuery.of(context);
                return MediaQuery(
                  data: media.copyWith(
                    padding: media.padding.copyWith(
                      bottom: _barHeight + AppGraphit.navBarFade,
                    ),
                  ),
                  child: ContentVisibility(
                    isVisible: !_isCovered,
                    child: widget.navigationShell,
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              // The page of a meal time covers the bar. The bar stays laid out,
              // so its height, which the pages keep clear, does not change.
              child: Offstage(
                offstage: _mealPage != null,
                child: SizeReporter(
                  onChanged: _onBarSize,
                  // While the diary's tiles are edited, their bar takes the
                  // place of the home bar.
                  child: currentTab == HomeTabType.diary
                      ? DiaryDashboardBarSlot(
                          bottomMargin: homeBarBottomMargin(context),
                          child: _bottomNav(l10n, currentTab),
                        )
                      : _bottomNav(l10n, currentTab),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
      // An empty slot, above which floating snack bars clear the home bar.
      floatingActionButton: SizedBox(
        height: AppGraphit.navBarHeight + homeBarBottomMargin(context),
      ),
    );
  }
}
