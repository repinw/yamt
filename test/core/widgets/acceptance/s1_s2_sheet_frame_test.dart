import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance_harness.dart';

void main() {
  late Outcome<String> outcome;

  Future<void> openShort(WidgetTester tester) async {
    setScreen(tester);
    outcome = Outcome<String>();
    await pumpOpener(
      tester,
      onOpen: (context) => outcome.track(
        showAppSheet<String>(
          context,
          builder: (_) => AppSheet(
            title: 'Sortieren',
            child: Column(children: rows(4)),
          ),
        ),
      ),
    );
    await tapOpen(tester);
  }

  testWidgets('S1: a handle stands at the top centre', (tester) async {
    await openShort(tester);

    final handle = tester.getRect(find.byKey(AppSheet.handleKey));
    final sheet = tester.getRect(find.byType(AppSheet));
    expect(handle.center.dx, closeTo(sheet.center.dx, 1));
    expect(handle.top - sheet.top, lessThan(24));
  });

  testWidgets('S1: the X stands top right in the title row', (tester) async {
    await openShort(tester);

    final title = tester.getRect(find.text('Sortieren'));
    final close = tester.getRect(find.byKey(AppSheet.closeKey));
    final sheet = tester.getRect(find.byType(AppSheet));
    // A title text fills the width left of the X, so compare starts.
    expect(close.left, greaterThan(title.left));
    expect(close.right, greaterThan(sheet.right - 32));
    expect(close.center.dy, closeTo(title.center.dy, 12));
  });

  testWidgets('S1: the X is a rounded close icon', (tester) async {
    await openShort(tester);

    final icon = find.descendant(
      of: find.byKey(AppSheet.closeKey),
      matching: find.byType(Icon),
      matchRoot: true,
    );
    expect(tester.widget<Icon>(icon).icon, Icons.close_rounded);
  });

  testWidgets('S1: the X has a tap area of at least 48 x 48', (tester) async {
    await openShort(tester);

    final size = tester.getSize(find.byKey(AppSheet.closeKey));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('S1: the X reads "Schließen" to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await openShort(tester);

    expect(closeButtonBySemantics(tester), findsOneWidget);
    semantics.dispose();
  });

  for (final way in WayOut.values) {
    testWidgets('S2: ${way.name} closes the sheet and returns no result', (
      tester,
    ) async {
      await openShort(tester);
      expect(find.byKey(AppSheet.handleKey), findsOneWidget);

      await leaveBy(
        tester,
        way,
        closeKey: AppSheet.closeKey,
        handleKey: AppSheet.handleKey,
      );

      expect(find.byKey(AppSheet.handleKey), findsNothing);
      expect(outcome.done, isTrue);
      expect(outcome.value, isNull);
    });
  }
}
