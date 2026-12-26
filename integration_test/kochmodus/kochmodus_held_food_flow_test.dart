import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../test/features/kochmodus/acceptance/p13_pick_fixtures.dart'
    show BrandHit, PickSeams;
import '../../test/features/kochmodus/kochmodus_fixtures.dart';
import '../../test/features/kochmodus/pick_window_keys.dart';
import '../../test/features/kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_held_support.dart';
import '../../test/features/kochmodus/presentation/kochmodus_page_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_pick_support.dart';
import '../../test/features/recipes/cook_run_fixtures.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The dead end: the Vorrat has the food, but another cooking (or another
  // line) holds all of it. "Hab ich" opens the window, whose search finds a
  // new pack; the line takes from that, never from the empty pack.
  for (final holder in ['another cooking', 'another line']) {
    testWidgets('"Hab ich" enters a new pack when the only match is planned '
        'for $holder', (tester) async {
      final harness = await KochmodusCookingHarness.open();
      usePickSeams(
        harness,
        const PickSeams(brandHits: [BrandHit('fresh', 'Reis frisch')]),
      );
      final otherLine = holder == 'another line';
      await harness.stock(tester, [namedStock('rice', 'Reis', 800)]);
      if (!otherLine) {
        await harness.store(tester, otherRun({'rice': 800}));
      }
      await harness.store(
        tester,
        buildCookRun(
          pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
          steps: const [],
          lines: [
            textLine('a', '500 g Reis'),
            if (otherLine)
              textLine(
                'b',
                '800 g Reis',
                amount: 800,
                settlement: assigned({'rice': 800}),
              )
            else
              textLine('b', 'Milch'),
          ],
        ),
      );
      await openPage(
        tester,
        harness,
        const KochmodusAssignPage(recipeId: 't1'),
        locale: const Locale('de'),
        routes: [
          GoRoute(
            path: AppRoutes.homeCookRun,
            builder: (context, state) =>
                KochmodusPage.run(runId: state.pathParameters['runId']!),
          ),
        ],
      );
      expect(find.byKey(KochmodusAssignStep.cardKey), findsOneWidget);

      // "Hab ich": the window shows the planned rice, and the search of the
      // window finds the new pack.
      await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
      await harness.idle(tester);
      expect(find.byKey(pickRowKey('rice')), findsOneWidget);
      await pickBrandHit(tester, harness, 'Reis', 'fresh');

      // The search finds a 1 kg pack for the 500 g of the line: the cook is
      // asked how much he takes, as after a pick from the Vorrat.
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
      for (final answer in [
        KochmodusTakeAnswer.recipe,
        KochmodusTakeAnswer.all,
        KochmodusTakeAnswer.other,
      ]) {
        expect(
          find.byKey(KochmodusTakeSheet.answerKey(answer)),
          findsOneWidget,
        );
      }
      await tester.tap(
        find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe)),
      );
      await harness.idle(tester);

      // The line takes from the new pack.
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      final stored = await harness.storedRun(tester, 'recipe-t1');
      final takes =
          (stored.lines.singleWhere((line) => line.id == 'a').settlement
                  as LineAssigned)
              .takes;
      expect(takes, hasLength(1));
      expect(takes.single.itemId, isNot('rice'));
      expect(takes.single.amount, 500);
      expect(
        harness.cook.inventory.items.where((item) => item.id == 'rice'),
        hasLength(1),
      );
      expect(
        harness.cook.inventory.items.map((item) => item.name),
        contains('Reis frisch'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
