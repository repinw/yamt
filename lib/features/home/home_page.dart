import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/utils/exclusive_runner.dart';
import 'package:yamt/core/widgets/content_visibility.dart';
import 'package:yamt/core/widgets/home_action_entry.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/core/widgets/home_nav_action.dart';
import 'package:yamt/core/widgets/home_nav_entry.dart';
import 'package:yamt/core/widgets/home_nav_item.dart';
import 'package:yamt/core/widgets/home_shell_chrome.dart';
import 'package:yamt/core/widgets/home_shell_menu_scope.dart';
import 'package:yamt/core/widgets/size_reporter.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_recipe_actions.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/diary_tab_change_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_catalog.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_bar.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_quick_eat_actions.dart';
import 'package:yamt/features/home/domain/home_action_ranking.dart';
import 'package:yamt/features/home/presentation/controllers/home_action_usage_controller.dart';
import 'package:yamt/features/home/presentation/models/home_slide_panel.dart';
import 'package:yamt/features/home/presentation/widgets/home_action_panel.dart';
import 'package:yamt/features/home/presentation/widgets/home_menu_panel.dart';
import 'package:yamt/features/home/presentation/widgets/home_slide_menu.dart';
import 'package:yamt/features/home/presentation/widgets/inventory_add_actions.dart';
import 'package:yamt/features/home/presentation/widgets/progress_actions.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _inventoryBranchIndex = 0;
const _diaryBranchIndex = 1;
const _cookbookBranchIndex = 2;
const _progressBranchIndex = 3;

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
    if (oldWidget.navigationShell.currentIndex == _diaryBranchIndex &&
        widget.navigationShell.currentIndex != _diaryBranchIndex) {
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

  void _open(HomeSlidePanel panel) => setState(() {
    _panel = panel;
    _isMenuOpen = true;
  });

  void _closeMenu() => setState(() => _isMenuOpen = false);

  HomeTabType _currentTab() {
    return switch (widget.navigationShell.currentIndex) {
      _inventoryBranchIndex => HomeTabType.inventory,
      _diaryBranchIndex => HomeTabType.diary,
      _cookbookBranchIndex => HomeTabType.cookbook,
      _progressBranchIndex => HomeTabType.progress,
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

  /// The actions of [tab] for the action panel.
  List<HomeActionSection> _actions(HomeTabType tab) {
    return switch (tab) {
      HomeTabType.inventory => inventoryAddActions(context, ref),
      HomeTabType.diary => diaryQuickEatActions(context, ref),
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
  String? _usageId(HomeActionEntry entry) {
    return switch (entry.key) {
      ValueKey<String>(:final value) => value,
      _ => null,
    };
  }

  List<HomeNavEntry> _navEntries(BuildContext context, AppLocalizations l10n) {
    final currentTab = _currentTab();
    return [
      HomeNavEntry(
        item: HomeNavItem(
          icon: Icons.menu_book_rounded,
          label: l10n.homeCalories,
        ),
        isSelected: currentTab == HomeTabType.diary,
        onTap: () => _onTabTapped(_diaryBranchIndex),
      ),
      HomeNavEntry(
        item: HomeNavItem(
          icon: Icons.inventory_2_rounded,
          label: l10n.homeInventory,
        ),
        isSelected: currentTab == HomeTabType.inventory,
        onTap: () => _onTabTapped(_inventoryBranchIndex),
      ),
      HomeNavEntry(
        item: HomeNavItem(
          icon: Icons.auto_stories_rounded,
          label: l10n.homeCookbook,
        ),
        isSelected: currentTab == HomeTabType.cookbook,
        onTap: () => _onTabTapped(_cookbookBranchIndex),
      ),
      HomeNavEntry(
        item: HomeNavItem(
          icon: Icons.insights_rounded,
          label: l10n.homeProgress,
        ),
        isSelected: currentTab == HomeTabType.progress,
        onTap: () => _onTabTapped(_progressBranchIndex),
      ),
    ];
  }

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

  Widget _buildShell(AppLocalizations l10n, HomeTabType currentTab) {
    return Scaffold(
      extendBody: true,
      body: HomeShellMenuScope(
        openMenu: () => _open(const HomeSideMenuPanel()),
        openActions: _onActionPressed,
        child: Stack(
          children: [
            // The tab pages see the bar and its fade strip as bottom padding,
            // so their SafeArea, lists and homeShellPageBottomPadding clear
            // both.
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
              child: SizeReporter(
                onChanged: _onBarSize,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // While the diary's tiles are edited, their bar takes
                    // the place of the home bar.
                    if (currentTab == HomeTabType.diary &&
                        ref.watch(diaryDashboardEditControllerProvider))
                      const DiaryDashboardEditBar(tiles: diaryDashboardCatalog)
                    else
                      HomeBottomNavBar(
                        entries: _navEntries(context, l10n),
                        action: HomeNavAction(
                          label: _actionLabel(l10n, currentTab),
                          onPressed: _onActionPressed,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
      // An empty slot: floating snack bars sit above the floating action
      // button slot, so they clear the home bar.
      floatingActionButton: const SizedBox(
        height: AppGraphit.navBarHeight + AppGraphit.navBarBottomMargin,
      ),
    );
  }
}
