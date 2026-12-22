// G1 of lib/features/cookbook_new/CRITERIA.md, "Gone after the re-read": a
// meal the "Gekocht" page has shown and that is no longer in the Vorrat
// closes the page with "Mahlzeit nicht mehr im Vorrat", whether it vanished
// from the live list or is found missing by a background re-read.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_summary.dart';

import 'g01_reread_harness.dart';

const _goneText = 'Mahlzeit nicht mehr im Vorrat';
const _loadFailedText = 'Die Mahlzeit konnte nicht geladen werden.';

void _expectClosedWithNotice(WidgetTester tester, {required String when}) {
  expect(find.byType(CookedMealPage), findsNothing, reason: 'closed $when');
  expect(find.text('start-page'), findsOneWidget, reason: 'back $when');
  expect(find.text(_goneText), findsOneWidget, reason: 'notice $when');
  expect(find.byType(AppLoadingView), findsNothing, reason: 'no loading $when');
  expect(find.text(_loadFailedText), findsNothing, reason: 'no error $when');
}

void main() {
  testWidgets('G1: the meal vanishes from the live list, the page closes and '
      'says "Mahlzeit nicht mehr im Vorrat"', (tester) async {
    final rig = G1Rig();
    await rig.open(tester);
    expect(find.byKey(CookedMealSummary.nameKey), findsOneWidget);

    // A live list change reaches the page's listener during a build, and a
    // debug build refuses the first snack bar of an app there, so an earlier
    // snack bar warms it up. The notice replaces this one.
    ScaffoldMessenger.of(tester.element(find.byType(CookedMealPage)))
        .showAppSnackBar('warm-up');
    await tester.pump();

    rig.meals.push(const []);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    _expectClosedWithNotice(tester, when: 'after the meal vanished');
    await rig.close(tester);
  });

  testWidgets('G1: the meal is missing after a slow re-read, the page closes '
      'and says "Mahlzeit nicht mehr im Vorrat"', (tester) async {
    final rig = G1Rig();
    await rig.open(tester);
    expect(find.byKey(CookedMealSummary.nameKey), findsOneWidget);

    rig.meals
      ..slow = true
      ..meals = const [];
    final readsBefore = rig.meals.watches;
    rig.profile.add(rig.profileWith(displayName: 'Anna'));
    // Until the new list is there, the page still shows the meal.
    await tester.pump();
    expect(rig.meals.watches, greaterThan(readsBefore), reason: 're-read ran');
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byType(CookedMealPage), findsOneWidget);
    expect(find.byKey(CookedMealSummary.nameKey), findsOneWidget);
    expect(find.byType(AppLoadingView), findsNothing);
    expect(find.text(_loadFailedText), findsNothing);

    // The new list arrives without the meal.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    _expectClosedWithNotice(tester, when: 'after the re-read');

    // Nothing comes late: no loading view, no failure text.
    await tester.pump(const Duration(seconds: 6));
    expect(find.byType(AppLoadingView), findsNothing);
    expect(find.text(_loadFailedText), findsNothing);
    await rig.close(tester);
  });
}
