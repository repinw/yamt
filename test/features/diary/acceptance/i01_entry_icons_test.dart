// I1 (diary, #967): an entry takes the icon of what it came from.
//
// Only the row of I1 that can be driven through the contract names without a
// diary page harness is written here: a product picked in the search without
// a picture and eaten straight into the diary (the product lies in the Vorrat
// as used up). What the test sees is what is stored: the Vorrat item that
// asks, and the diary entry that takes its icon (contract field
// `CalorieEntry.icon`). The other rows (eat from the Vorrat, plan, copy,
// combined meal, Vorrat picker of the diary) are listed as not written in
// the report of the tester.
//
// Left out on purpose (user has not answered Q1 of #967): I2, entries typed
// by hand, and the titles of meals and recipes.
//
// Red for the right reason: nothing asks the server today and the entry has
// no icon. This file does not compile until the builder adds
// `itemIconHttpClientProvider` and `CalorieEntry.icon`.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/direct_diary_eat_harness.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';

void main() {
  testWidgets('I1: eating "Banane" from the Vorrat (icon `banane`) gives the '
      'entry `banane`; nothing is sent', (tester) async {
    final server = FakeItemIconServer(answers: {'Banane': 'butter'});
    final banana = withStoredIcon(foundFood('Banane'), 'banane');
    final app = await pumpDirectDiaryEat(
      tester,
      items: [banana],
      extraOverrides: [iconServerOverride(server)],
    );

    await eatStraightIntoDiary(tester, eatNowResult(banana, 100));
    await settleDirectEat(tester);

    final entries = await tester.runAsync(
      () => app.diary.readEntriesForDay(DateTime.now()),
    );
    expect(entries, hasLength(1));
    expect(entries!.single.icon?.name, 'banane');
    expect(server.askedNames, isEmpty);
  });

  testWidgets(
    'I1: a product "Bananen" without picture, eaten straight into the diary, '
    'asks as a Vorrat item and the entry takes `banane`',
    (tester) async {
      final server = FakeItemIconServer(answers: {'Bananen': 'banane'});
      final app = await pumpDirectDiaryEat(
        tester,
        extraOverrides: [iconServerOverride(server)],
      );

      await eatStraightIntoDiary(
        tester,
        eatNowResult(foundFood('Bananen'), 200),
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settleDirectEat(tester);

      expect(server.askedNames, [
        'Bananen',
      ], reason: 'The used-up Vorrat item asks with its name, once.');
      expectOnlyNamesGoOut(server);
      final entries = await tester.runAsync(
        () => app.diary.readEntriesForDay(DateTime.now()),
      );
      expect(entries, hasLength(1));
      expect(
        entries!.single.icon?.name,
        'banane',
        reason: 'The entry takes the icon of the Vorrat item.',
      );
      expect(
        app.vorrat.items.single.productSnapshot.icon?.name,
        'banane',
        reason: 'The Vorrat item holds the icon the server gave.',
      );
    },
  );
}
