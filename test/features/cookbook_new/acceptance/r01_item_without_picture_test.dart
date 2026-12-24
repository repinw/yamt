// R1 and core widgets G15 (changed 2026-12-24, kochmodus K55): a line with an
// own assignment whose Vorrat item has no photo and no icon shows the line's
// own drawn icon, else the letter.
//
// Phone test 2026-12-24: "1 TL Curry" showed the drawn spice jar while it was
// left out, and only a grey "T" once "Test Curry" was chosen.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

Finder _row(int index) =>
    find.byKey(ValueKey<String>('recipe-ingredient-$index'));

void main() {
  final recipe = savedRecipe(
    id: 'curry',
    name: 'Reis mit Curry',
    portions: 4,
    lines: const ['1 TL Curry'],
  );

  Future<CookbookAcceptance> open(
    WidgetTester tester, {
    required FakeItemIconServer server,
  }) async {
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('c', 'Test Curry')],
    );
    app.extraOverrides = [iconServerOverride(server)];
    await tester.runAsync(
      () => app.kitchen.start(
        buildCookRun(
          id: 'recipe-curry',
          recipeId: 'curry',
          lines: [
            textLine('line-0', '1 TL Curry', settlement: assigned({'c': 3})),
          ],
        ),
      ),
    );
    await app.start(tester);
    await app.openRecipe(tester, 'curry');
    await app.settle(tester);
    return app;
  }

  testWidgets('K55: the item has no photo and no icon: the row shows the '
      "line's own drawn icon, not the letter", (tester) async {
    final server = FakeItemIconServer(answers: {'Curry': 'gewuerz'});
    final app = await open(tester, server: server);

    final row = _row(0);
    expect(iconIn(row, 'gewuerz'), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.byType(AppImagePlaceholder)),
      findsNothing,
      reason: 'not the letter "T"',
    );
    expect(
      find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
      findsNothing,
    );
    await app.drainImageCache(tester);
  });

  testWidgets('K55: the item has no picture and the line has no icon either: '
      'the letter, as today', (tester) async {
    final server = FakeItemIconServer(answers: {'Curry': null});
    final app = await open(tester, server: server);

    final row = _row(0);
    expect(
      find.descendant(of: row, matching: find.byType(AppImagePlaceholder)),
      findsOneWidget,
    );
    expect(anyIconIn(row), findsNothing);
    await app.drainImageCache(tester);
  });
}
