// M28 and M29 of lib/features/diary/CRITERIA.md (#1015 step 2): back on the
// meal page with the side add menu open, and a wrong meal time in the
// address of the page. M29 runs through the real home shell route.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';
import 'package:yamt/features/home/presentation/widgets/home_action_panel.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

Finder get _page => find.byKey(MealPageKeys.page);

Future<void> _back(WidgetTester tester, {required bool arrow}) async {
  if (arrow) {
    await tester.tap(find.byTooltip('Zurück'));
  } else {
    await tester.binding.handlePopRoute();
  }
  await settle(tester);
}

void main() {
  group('M28', () {
    // While the menu is open the page stands pushed to the left, and its
    // back arrow lies beyond the screen edge: the first back is the system
    // back. The second one, with the menu closed, can be the arrow too.
    for (final arrow in [true, false]) {
      final how = arrow ? 'the back arrow' : 'system back';
      testWidgets('M28: with the side menu open, system back closes only the '
          'menu; food added afterwards lands in this meal time; then $how '
          'closes the page', (tester) async {
        final harness = await mealDay(view: FoodListView.bars);
        harness.now = DateTime(2026, 11, 19, 19);
        await harness.pumpHome(tester, signedIn: true);
        await tester.ensureVisible(
          find.byKey(MealBarKeys.heading('breakfast')),
        );
        await settle(tester);
        await tester.tap(find.byKey(MealBarKeys.heading('breakfast')));
        await settle(tester);
        final left = tester.getRect(_page).left;
        await tester.tap(find.byKey(MealPageKeys.addButton));
        await settle(tester);
        expect(find.byType(HomeActionPanel), findsOneWidget, reason: 'setup');

        await _back(tester, arrow: false);

        expect(_page, findsOneWidget, reason: 'the page stays');
        expect(
          tester.getRect(_page).left,
          closeTo(left, 0.5),
          reason: 'the page is back in place: the menu is closed',
        );
        expect(find.byType(HomeActionPanel).hitTestable(), findsNothing);

        await tester.tap(find.byKey(MealPageKeys.addButton));
        await settle(tester);
        await addSkyrByQuickEntry(tester);

        final skyr = harness.log.entries.singleWhere((e) => e.name == 'Skyr');
        expect(skyr.mealType.name, 'breakfast');
        expect(skyr.loggedAt.day, 19, reason: 'Thursday');
        expect(_page, findsOneWidget, reason: 'the page shows again');

        // The success message covers the back arrow while it shows.
        for (var i = 0; i < 10; i += 1) {
          if (find.byType(AppSnackBarView).evaluate().isEmpty) break;
          await tester.pump(const Duration(seconds: 1));
        }
        await _back(tester, arrow: arrow);

        expect(_page, findsNothing, reason: 'the second back closes the page');
        expect(find.byKey(MealBarKeys.heading('breakfast')), findsOneWidget);
        expect(find.byKey(DiaryDayNavigatorKeys.previous), findsOneWidget);
        expect(find.byKey(HomeBottomNavBar.actionKey), findsOneWidget);
      });
    }
  });

  group('M29', () {
    for (final name in ['brunch', 'Lunch', 'frühstück', 'x']) {
      testWidgets('M29: the address with the meal time "$name" shows the '
          'diary, no error, no crash', (tester) async {
        final harness = await mealDay(view: FoodListView.bars);
        await harness.pumpHome(
          tester,
          location: AppRoutes.homeDiaryMealPath(name),
        );

        expect(tester.takeException(), isNull);
        expect(_page, findsNothing);
        expect(find.byKey(MealBarKeys.heading('lunch')), findsOneWidget);
        expect(find.byKey(HomeBottomNavBar.actionKey), findsOneWidget);
      });
    }
  });
}
