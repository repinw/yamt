import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/direct_diary_eat_harness.dart';

void main() {
  testWidgets('Kombinieren with an item the Vorrat list lacks fails with one '
      'message, saves nothing and takes the found food out again', (
    tester,
  ) async {
    final app = await pumpDirectDiaryEat(
      tester,
      items: [foundFood('Magerquark')],
    );
    final ghost = foundFood('Skyr').copyWith(id: 'not-in-the-list');

    await eatCombinedWithMissingItem(tester, ghost, foundFood('Ketchup'));

    expect(
      find.text('Mahlzeit konnte nicht eingetragen werden.'),
      findsOneWidget,
    );
    expect(await app.diary.readEntriesForDay(directEatLoggedAt), isEmpty);
    final names = [for (final item in await app.vorrat.readAll()) item.name];
    expect(names, ['Magerquark']);
  });
}
