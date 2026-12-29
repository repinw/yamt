// B34: tap and long press on a recipe card act as on its row.
//
// Red for the right reason today: the page has no cards.
import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_entry_ink_well.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';

Set<String> _actions(WidgetTester tester, Finder target) {
  final data = tester.getSemantics(target).getSemanticsData();
  // The long press hint is a custom action without a label: left out.
  return {
    for (final id in data.customSemanticsActionIds ?? const <int>[])
      if (CustomSemanticsAction.getAction(id)?.label case final label?)
        if (label.isNotEmpty) label,
  };
}

void main() {
  testWidgets('B34: a tap on a card opens the recipe page, as from its row', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(
      recipes: [listRecipe('sha', 'Shakshuka', kcal: 324)],
    );
    app.listOptions();
    await app.seedLastCooks(tester, [
      lastCookOf('sha', cookedAt: DateTime.utc(2026, 12, 22), kcal: 351),
    ]);
    await app.start(tester);

    await tester.tap(find.byKey(ListKeys.card('sha')));
    await app.settle(tester);

    expect(find.byType(RecipePage), findsOneWidget);
  });

  testWidgets('B34: a long press on a card in "Favoriten" offers "Planen" '
      'and "Entfernen"', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [listRecipe('sha', 'Shakshuka', kcal: 324, pinned: true)],
    );
    app.listOptions();
    await app.start(tester);
    await app.chooseRow(tester, CardRow.favourites);

    await tester.longPress(find.byKey(ListKeys.card('sha')));
    await app.settle(tester);

    expect(find.byKey(CookbookEntryInkWell.planKey), findsOneWidget);
    expect(find.byKey(CookbookEntryInkWell.removeKey), findsOneWidget);
    expect(find.text('Planen'), findsOneWidget);
    expect(find.text('Entfernen'), findsOneWidget);
  });

  testWidgets('B34: a long press on a card without values offers "Planen" '
      'that cannot be chosen', (tester) async {
    final handle = tester.ensureSemantics();
    final world = await PlanWorld.open(
      tester,
      recipes: [listRecipe('pandan', 'Pandan-Kuchen', pinned: true)],
    );
    // The AI has not answered: the recipe has no values.
    world.app.estimate.hold();
    await world.start(tester);
    await world.app.chooseRow(tester, CardRow.favourites);

    await tester.longPress(find.byKey(ListKeys.card('pandan')));
    await world.app.settle(tester);

    final entry = find.byKey(CookbookEntryInkWell.planKey);
    expect(entry, findsOneWidget, reason: '"Planen" is in the menu');
    expect(
      tester.getSemantics(entry).flagsCollection.isEnabled,
      isNot(Tristate.isTrue),
      reason: 'it cannot be chosen',
    );
    await tester.tap(entry, warnIfMissed: false);
    await world.app.settle(tester);
    expect(find.text('Für welche Tage?'), findsNothing);
    world.app.estimate.release();
    await world.app.settle(tester);
    handle.dispose();
  });

  testWidgets('B34: the screen reader offers "Planen" and "Entfernen" as '
      'actions of the card, as for a row', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await CookbookAcceptance.open(
      recipes: [listRecipe('sha', 'Shakshuka', kcal: 324, pinned: true)],
    );
    app.listOptions();
    await app.start(tester);
    await app.chooseRow(tester, CardRow.favourites);

    expect(
      _actions(tester, find.byKey(ListKeys.row('sha'))),
      containsAll(['Planen', 'Entfernen']),
      reason: 'the row (as before)',
    );
    expect(
      _actions(tester, find.byKey(ListKeys.card('sha'))),
      containsAll(['Planen', 'Entfernen']),
    );
    handle.dispose();
  });
}
