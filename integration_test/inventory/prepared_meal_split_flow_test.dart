import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../../test/features/inventory/acceptance/split_harness.dart';

// "Anders teilen" on the meal's page (K82 to K85): open the meal, split 4
// into 3, eat one portion, delete the entry. The data layer is the fake one
// of the acceptance tests; the page, the sheet and the services are the
// app's.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('splits 4 portions into 3, eats one, and gives it back when the '
      'entry is deleted', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: 'all 4 portions are there',
    );

    await splitInto(tester, 3);

    expect(world.meal().totalPortions, 3);
    expect(world.meal().remainingPortions, 3);
    expect(world.meal().remainingNetWeight, 1892);

    await eatOnPage(tester);
    await openMealPage(tester);

    expect(world.diary.entries, hasLength(1));
    expect(world.meal().remainingPortions, 2);
    await expectSplitRow(tester, shown: false, reason: 'a portion is gone');

    await deleteEntry(tester, world, world.diary.entries.single);

    expect(world.diary.entries, isEmpty);
    expect(world.meal().remainingPortions, 3);
    expect(world.meal().totalPortions, 3);
    expect(world.meal().remainingNetWeight, 1892);
    await expectSplitRow(tester, shown: true, reason: 'all 3 are there again');
  });
}
