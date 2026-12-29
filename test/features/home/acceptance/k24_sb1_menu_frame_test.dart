// K24 of lib/features/home/CRITERIA.md and SB1, SB2 of
// lib/core/widgets/CRITERIA.md (#1021): the menu's frame and the snack bar
// that nestles against it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_bottom_frame.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/core/widgets/home_shell_menu_button.dart';
import 'package:yamt/features/home/home_page.dart';

import 'acceptance_harness.dart';
import 'bar_geometry.dart';

final Finder _card = find.byType(AppSnackBarCard);

Future<void> _show(WidgetTester tester) async {
  ScaffoldMessenger.of(tester.element(find.byType(HomePage)))
      .showAppSnackBar('Banane eingetragen', onUndo: () async => true);
  await tester.pump();
  for (var i = 0; i < 6; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final tab in AcceptanceTab.values) {
    testWidgets('K24: ${tab.name}, the menu stands on a frame over the whole '
        'width down to the screen bottom', (tester) async {
      await pumpHomeShell(tester, tab: tab, bottomInset: 24);

      final frame = frameRect(tester);
      expect(frame.left, 0);
      expect(frame.right, 420);
      expect(frame.bottom, 900);
      expect(frame.top, lessThan(capsuleRect(tester).top));
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(AppBottomFrame),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = box.decoration as BoxDecoration;
      expect(decoration.boxShadow, isNotEmpty);
      expect(
        (decoration.borderRadius! as BorderRadius).topLeft.x,
        greaterThan(0),
      );
    });

    testWidgets('SB1: ${tab.name}, the card sits on the frame, narrower than '
        'it, without covering the menu', (tester) async {
      await pumpHomeShell(tester, tab: tab, bottomInset: 24);
      await _show(tester);

      final frame = frameRect(tester);
      final card = tester.getRect(_card);
      expect(tester.widget<AppSnackBarCard>(_card).isAttached, isTrue);
      expect(card.bottom, greaterThanOrEqualTo(frame.top), reason: 'no gap');
      expect(card.bottom, lessThan(capsuleRect(tester).top));
      expect(card.left, greaterThan(frame.left));
      expect(card.right, lessThan(frame.right));
      expect(find.byKey(HomeBottomNavBar.actionKey).hitTestable(), findsOne);
    });
  }

  testWidgets('SB1: card and frame have one colour, and no shadow lies on '
      'the seam between them', (tester) async {
    await pumpHomeShell(tester);
    await _show(tester);

    final frame = frameRect(tester);
    final pixels = await screenPixelsWithOverlays(tester);
    int at(double x, double y) =>
        pixels.getUint32((y.toInt() * 420 + x.toInt()) * 4);
    final ground = at(210, frame.top + 6);
    for (var y = frame.top - 6; y <= frame.top + 6; y += 1) {
      expect(at(210, y), ground, reason: 'the seam at $y');
    }
  });

  testWidgets('SB1: the card comes from behind the frame, never over the '
      'menu', (tester) async {
    await pumpHomeShell(tester);
    final before = await screenPixelsWithOverlays(tester);
    ScaffoldMessenger.of(tester.element(find.byType(HomePage)))
        .showAppSnackBar('Banane eingetragen');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    final during = await screenPixelsWithOverlays(tester);
    final capsule = capsuleRect(tester);
    for (var x = capsule.left.ceil(); x < capsule.right; x += 7) {
      for (var y = capsule.top.ceil(); y < capsule.bottom; y += 5) {
        final i = (y * 420 + x) * 4;
        expect(during.getUint32(i), before.getUint32(i), reason: '$x, $y');
      }
    }
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
  });

  testWidgets('SB8: the tabs work while the card shows', (tester) async {
    await pumpHomeShell(tester);
    await _show(tester);
    await switchToTab(tester, AcceptanceTab.vorrat);

    expect(find.text('Milch'), findsWidgets);
  });

  testWidgets('SB2: opening the side menu takes the card away', (tester) async {
    await pumpHomeShell(tester);
    await _show(tester);
    await tapAndSettle(tester, find.byKey(HomeShellMenuButton.buttonKey));

    expect(_card, findsNothing);
  });

  testWidgets('SB2: opening the actions of the lime button takes the card '
      'away', (tester) async {
    await pumpHomeShell(tester);
    await _show(tester);
    await tester.tap(find.byKey(HomeBottomNavBar.actionKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(_card, findsNothing);
    await settle(tester);
  });
}
