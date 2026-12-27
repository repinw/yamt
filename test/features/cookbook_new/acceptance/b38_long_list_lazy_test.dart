// B38 (performance): with many recipes the list under "Alle Rezepte" builds
// only the rows near the screen, and the last row is reached by scrolling.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart';

const _count = 200;

/// The rows of the list that exist in the widget tree, seen or not.
Finder _builtRows() => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> &&
      key.value.startsWith('cookbook-recipe-') &&
      !key.value.startsWith('cookbook-recipe-picture-') &&
      !key.value.startsWith('cookbook-recipe-heart-');
}, skipOffstage: false);

void main() {
  testWidgets('B38: 200 recipes build only the rows near the screen, the last '
      'row is reachable by scrolling', (tester) async {
    // Never cooked recipes stand newest first: r0 is the oldest, so the last.
    final app = await CookbookAcceptance.open(
      recipes: [
        for (var i = 0; i < _count; i++)
          listRecipe(
            'r$i',
            'Rezept $i',
            added: DateTime.utc(2026).add(Duration(days: i)),
          ),
      ],
    );
    app.listOptions();
    await app.start(tester);

    final built = _builtRows().evaluate().length;
    expect(built, greaterThan(0), reason: 'the first rows are there');
    expect(
      built,
      lessThan(_count ~/ 2),
      reason: 'only the rows near the screen are built, not all $_count',
    );
    expect(find.byKey(ListKeys.row('r199')), findsOneWidget);
    expect(
      find.byKey(ListKeys.row('r0'), skipOffstage: false),
      findsNothing,
      reason: 'the last row is not built before the list is scrolled there',
    );

    await tester.dragUntilVisible(
      find.byKey(ListKeys.row('r0')),
      find.byType(CustomScrollView).first,
      const Offset(0, -600),
    );

    expect(find.byKey(ListKeys.row('r0')), findsOneWidget);
    expect(
      _builtRows().evaluate().length,
      lessThan(_count ~/ 2),
      reason: 'also at the end only the rows near the screen are built',
    );
  });
}
