import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';

import '../acceptance/g01_reread_harness.dart';

void main() {
  testWidgets('a meal cooked elsewhere during a re-read closes the page with '
      'the done-elsewhere notice', (tester) async {
    final rig = G1Rig();
    await rig.open(tester);
    expect(find.byType(CookedMealPage), findsOneWidget);

    rig.meals
      ..slow = true
      ..meals = [g1Pot().copyWith(inPot: false)];
    rig.profile.add(rig.profileWith(displayName: 'Anna'));
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byType(CookedMealPage), findsOneWidget);
    expect(find.byType(AppLoadingView), findsNothing);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CookedMealPage), findsNothing);
    expect(find.text('start-page'), findsOneWidget);
    expect(find.byKey(CookedMealPage.doneElsewhereKey), findsOneWidget);
    expect(find.text('Mahlzeit nicht mehr im Vorrat'), findsNothing);
    await rig.close(tester);
  });
}
