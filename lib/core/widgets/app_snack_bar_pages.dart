import 'package:material_ui/material_ui.dart';

/// What opened, in order, as far as it may still be open.
final _opened = <({Route<Object?> route, int number})>[];
var _count = 0;

/// How many pages, sheets and dialogs have opened so far. Keep it, and ask
/// [appPageOpenedSince] later.
int appPagesOpened() => _count;

/// The last page, sheet or dialog that opened after [count] was read and is
/// still open, in any tab; null when there is none. What only came to light
/// because something above it closed does not count.
Route<Object?>? appPageOpenedSince(int count) => _opened
    .where((opened) => opened.number > count && opened.route.isActive)
    .lastOrNull
    ?.route;

/// Whether [route] is a dialog or a menu, not a page or a bottom sheet.
bool isDialogOrMenu(Route<Object?> route) =>
    route is PopupRoute<Object?> && route is! ModalBottomSheetRoute<Object?>;

/// Tells the snack bar what opens. The router of the app has it as an
/// observer, and passes on what opens inside the tabs.
class AppSnackBarPages extends NavigatorObserver {
  @override
  void didPush(Route<Object?> route, Route<Object?>? previousRoute) {
    // The first page of a navigator is there from the start: a tab that shows
    // for the first time opens nothing.
    if (previousRoute != null) {
      _add(route);
    }
  }

  @override
  void didReplace({Route<Object?>? newRoute, Route<Object?>? oldRoute}) {
    if (newRoute != null) {
      _add(newRoute);
    }
  }

  @override
  void didPop(Route<Object?> route, Route<Object?>? previousRoute) =>
      _forgetClosed();

  @override
  void didRemove(Route<Object?> route, Route<Object?>? previousRoute) =>
      _forgetClosed();

  void _add(Route<Object?> route) {
    _forgetClosed();
    _count += 1;
    _opened.add((route: route, number: _count));
  }

  static void _forgetClosed() =>
      _opened.removeWhere((opened) => !opened.route.isActive);
}
