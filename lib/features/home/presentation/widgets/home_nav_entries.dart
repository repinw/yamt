import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_nav_entry.dart';
import 'package:yamt/core/widgets/home_nav_item.dart';
import 'package:yamt/core/widgets/home_shell_chrome.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Index of the inventory branch of the home shell.
const homeInventoryBranchIndex = 0;

/// Index of the diary branch of the home shell.
const homeDiaryBranchIndex = 1;

/// Index of the cookbook branch of the home shell.
const homeCookbookBranchIndex = 2;

/// Index of the progress branch of the home shell.
const homeProgressBranchIndex = 3;

/// The four tabs of the home bar, with [currentTab] selected; a tap calls
/// [onTabTapped] with the branch index of the tab.
List<HomeNavEntry> homeNavEntries(
  AppLocalizations l10n, {
  required HomeTabType currentTab,
  required ValueChanged<int> onTabTapped,
}) {
  return [
    HomeNavEntry(
      item: HomeNavItem(
        icon: Icons.menu_book_rounded,
        label: l10n.homeCalories,
      ),
      isSelected: currentTab == HomeTabType.diary,
      onTap: () => onTabTapped(homeDiaryBranchIndex),
    ),
    HomeNavEntry(
      item: HomeNavItem(
        icon: Icons.inventory_2_rounded,
        label: l10n.homeInventory,
      ),
      isSelected: currentTab == HomeTabType.inventory,
      onTap: () => onTabTapped(homeInventoryBranchIndex),
    ),
    HomeNavEntry(
      item: HomeNavItem(
        icon: Icons.auto_stories_rounded,
        label: l10n.homeCookbook,
      ),
      isSelected: currentTab == HomeTabType.cookbook,
      onTap: () => onTabTapped(homeCookbookBranchIndex),
    ),
    HomeNavEntry(
      item: HomeNavItem(icon: Icons.insights_rounded, label: l10n.homeProgress),
      isSelected: currentTab == HomeTabType.progress,
      onTap: () => onTabTapped(homeProgressBranchIndex),
    ),
  ];
}
