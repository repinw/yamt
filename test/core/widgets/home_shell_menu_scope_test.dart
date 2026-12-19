import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_shell_menu_scope.dart';

Widget _app({required bool open, VoidCallback? close, VoidCallback? onBuild}) {
  return HomeShellMenuScope(
    openMenu: () {},
    isMenuOpen: open,
    closeMenu: close,
    child: Builder(
      builder: (context) {
        final scope = HomeShellMenuScope.maybeOf(context)!;
        onBuild?.call();
        return Text('${scope.isMenuOpen}', textDirection: TextDirection.ltr);
      },
    ),
  );
}

void main() {
  testWidgets('a page reads whether a side panel is open and can close it', (
    tester,
  ) async {
    var closed = 0;
    await tester.pumpWidget(_app(open: true, close: () => closed += 1));

    final scope = HomeShellMenuScope.maybeOf(
      tester.element(find.byType(Text)),
    )!;
    expect(scope.isMenuOpen, isTrue);
    scope.closeMenu!();
    expect(closed, 1);
  });

  testWidgets('without a flag the menu is closed and cannot be closed', (
    tester,
  ) async {
    await tester.pumpWidget(
      HomeShellMenuScope(
        openMenu: () {},
        child: Builder(
          builder: (context) {
            final scope = HomeShellMenuScope.maybeOf(context)!;
            expect(scope.isMenuOpen, isFalse);
            expect(scope.closeMenu, isNull);
            return const SizedBox();
          },
        ),
      ),
    );
  });

  testWidgets('a change of the flag rebuilds the pages that depend on it', (
    tester,
  ) async {
    var builds = 0;
    await tester.pumpWidget(_app(open: false, onBuild: () => builds += 1));
    expect(find.text('false'), findsOneWidget);

    await tester.pumpWidget(_app(open: true, onBuild: () => builds += 1));

    expect(find.text('true'), findsOneWidget);
    expect(builds, greaterThan(1));
  });
}
