import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_week_card/diary_week_card_keys.dart';

import 'acceptance_harness.dart';
import 'bar_geometry.dart';

Future<void> _pump(
  WidgetTester tester,
  AcceptanceTab tab, {
  double textScale = 1,
  double bottomInset = 0,
}) {
  return pumpHomeShell(
    tester,
    tab: tab,
    size: phoneSize,
    vorratFoods: 30,
    recipes: 30,
    calorieEntries: diaryEntries(24),
    textScale: textScale,
    bottomInset: bottomInset,
  );
}

void main() {
  for (final tab in AcceptanceTab.values) {
    testWidgets('K16: ${tab.name}, scrolled to the end, the last element '
        'stands above the bar', (tester) async {
      await _pump(tester, tab);
      await scrollToEnd(tester);

      expectLastAboveBar(tester);
    });

    testWidgets('K16: ${tab.name}, scrolled to the end, no fade of the bar '
        'lies over the last element', (tester) async {
      await _pump(tester, tab);
      await scrollToEnd(tester);

      expectLastAboveFade(tester);
    });

    for (final scale in textScales.where((scale) => scale > 1)) {
      testWidgets('K17: ${tab.name} at system font $scale, the last element '
          'stands above the bar', (tester) async {
        await _pump(tester, tab, textScale: scale);
        await scrollToEnd(tester);

        expectLastAboveBar(tester);
      });
    }

    for (final inset in bottomInsets.where((inset) => inset > 0)) {
      testWidgets('K18: ${tab.name} with $inset px system navigation, the '
          'last element stands above the bar', (tester) async {
        await _pump(tester, tab, bottomInset: inset);
        await scrollToEnd(tester);

        expectLastAboveBar(tester);
      });
    }
  }

  testWidgets('K17: Tagebuch at system font 2.0, "Heute" is fully visible '
      'above the bar', (tester) async {
    await pumpHomeShell(
      tester,
      size: phoneSize,
      calorieEntries: diaryEntries(24),
      textScale: 2,
    );
    await scrollToEnd(tester);

    // The week card's label; the day navigator on top has a "Heute" too.
    final heute = find.byKey(DiaryWeekCardKeys.dayName(2));
    expect(heute, findsOneWidget);
    expect(tester.widget<Text>(heute).data, 'Heute');
    // At the end of the page the week card lies above the screen; bring it
    // back by dragging the page down until its label is on screen.
    for (var i = 0; i < 100 && tester.getRect(heute).top < 0; i += 1) {
      await scrollBy(tester, -150);
    }
    final rect = tester.getRect(heute);
    final top = barTop(tester);
    expect(rect.top, greaterThanOrEqualTo(0), reason: 'label $rect');
    expect(
      rect.bottom,
      lessThanOrEqualTo(top),
      reason: 'label bottom ${rect.bottom}, bar top $top',
    );
  });

  for (final inset in [0.0, 48.0]) {
    testWidgets('K16: Vorrat history with $inset px system navigation, '
        'scrolled to the end, the last event stands above the bar', (
      tester,
    ) async {
      await pumpHomeShell(
        tester,
        tab: AcceptanceTab.vorrat,
        size: phoneSize,
        activityEvents: activityEventsOf(40),
        bottomInset: inset,
      );
      await tapAndSettle(tester, headerTool('Verlauf'));
      expect(find.textContaining('Ding 0'), findsWidgets);
      await scrollToEnd(tester);

      expect(find.textContaining('Ding 39'), findsWidgets);
      expectLastAboveBar(tester);
      expectLastAboveFade(tester);
    });
  }

  for (final scale in [1.0, 2.0]) {
    for (final inset in [24.0, 48.0]) {
      testWidgets('K16: Tagebuch in tile edit mode at system font $scale and '
          '$inset px system navigation, scrolled to the end, the "+" tile '
          'stands above the edit bar', (tester) async {
        final shell = await pumpHomeShell(
          tester,
          size: phoneSize,
          calorieEntries: diaryEntries(24),
          textScale: scale,
          bottomInset: inset,
        );
        shell.container
            .read(diaryDashboardEditControllerProvider.notifier)
            .start();
        await settle(tester);
        await scrollToEnd(tester);

        final bar = find.byKey(DiaryTileEditKeys.editBar);
        expect(bar, findsOneWidget);
        // In edit mode the "+" tile follows the last tile.
        final last = find.byKey(DiaryTileEditKeys.plusTile);
        expect(last, findsOneWidget);
        final tileBottom = tester.getRect(last).bottom;
        final barTop = tester.getRect(bar).top;
        expect(
          tileBottom,
          lessThan(barTop),
          reason: 'last tile bottom $tileBottom, edit bar top $barTop',
        );
      });
    }
  }

  for (final inset in [24.0, 48.0]) {
    testWidgets('K18/D6: Tagebuch with $inset px system navigation, the edit '
        'bar stands where the home bar stood', (tester) async {
      final shell = await pumpHomeShell(
        tester,
        size: phoneSize,
        calorieEntries: diaryEntries(24),
        bottomInset: inset,
      );
      final homeBottom = capsuleRect(tester).bottom;

      shell.container
          .read(diaryDashboardEditControllerProvider.notifier)
          .start();
      await settle(tester);

      final card = tester.getRect(find.byKey(DiaryTileEditKeys.editBar));
      expect(
        card.bottom,
        homeBottom,
        reason:
            'edit bar card bottom ${card.bottom}, home capsule bottom '
            '$homeBottom',
      );
    });
  }

  testWidgets('K16: Tagebuch, the page keeps as much room at its bottom as '
      'the bar and its fade take, in edit mode and after "Fertig"', (
    tester,
  ) async {
    final shell = await pumpHomeShell(
      tester,
      size: phoneSize,
      calorieEntries: diaryEntries(24),
      bottomInset: 24,
    );
    double pagePadding(Finder inside) =>
        MediaQuery.paddingOf(tester.element(inside)).bottom;
    final entries = find.byKey(DiaryDashboardKeys.tile(DiaryTileIds.entries));
    final fade = tester
        .getRect(
          find.descendant(
            of: find.byType(HomeBottomNavBar),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).gradient != null,
            ),
          ),
        )
        .height;
    final homeHeight = tester.getRect(find.byType(HomeBottomNavBar)).height;
    expect(pagePadding(entries), homeHeight + fade);

    shell.container.read(diaryDashboardEditControllerProvider.notifier).start();
    await settle(tester);
    final editHeight = tester
        .getRect(find.byKey(DiaryDashboardKeys.editBar))
        .height;
    expect(
      pagePadding(find.byKey(DiaryTileEditKeys.plusTile)),
      editHeight + fade,
      reason: 'edit bar box height $editHeight, fade $fade',
    );

    shell.container
        .read(diaryDashboardEditControllerProvider.notifier)
        .finish();
    await settle(tester);
    final homeAgain = tester.getRect(find.byType(HomeBottomNavBar)).height;
    expect(pagePadding(entries), homeAgain + fade);
  });
}
