import 'package:material_ui/material_ui.dart';

/// Gives home tab pages access to the shell's side menu and to the actions
/// of the current tab.
class HomeShellMenuScope extends InheritedWidget {
  /// Creates the menu scope.
  const new({
    required this.openMenu,
    required super.child,
    this.openActions,
    this.isMenuOpen = false,
    this.closeMenu,
    super.key,
  });

  /// Opens the side menu.
  final VoidCallback openMenu;

  /// Opens the actions of the current tab, as the lime button does.
  final VoidCallback? openActions;

  /// Whether a side panel, the menu or the actions, is open.
  final bool isMenuOpen;

  /// Closes the side panel; null outside the home shell.
  final VoidCallback? closeMenu;

  /// The nearest scope, or `null` outside the home shell.
  static HomeShellMenuScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<HomeShellMenuScope>();
  }

  @override
  bool updateShouldNotify(HomeShellMenuScope oldWidget) {
    return openMenu != oldWidget.openMenu ||
        openActions != oldWidget.openActions ||
        isMenuOpen != oldWidget.isMenuOpen ||
        closeMenu != oldWidget.closeMenu;
  }
}
