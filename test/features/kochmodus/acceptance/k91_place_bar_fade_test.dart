// K91 (Look): an edge of the bar of places beyond which places are hidden
// fades; the other one does not, and a tap goes through the fade.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_place_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  final start = find.byKey(const ValueKey('kochmodus-bar-fade-start'));
  final end = find.byKey(const ValueKey('kochmodus-bar-fade-end'));

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('K91: in the middle of the bar both edges fade', (tester) async {
    await openLook(tester, harness, at: 3);
    await harness.idle(tester);

    expect(start, findsOneWidget);
    expect(end, findsOneWidget);
    final bar = tester.getRect(find.byType(KochmodusPlaceBar));
    expect(tester.getRect(start).left, bar.left);
    expect(tester.getRect(end).right, bar.right);
    await close(tester);
  });

  testWidgets('K91: at the start of the bar only the far edge fades', (
    tester,
  ) async {
    await openLook(tester, harness, at: 3);
    await harness.idle(tester);
    // Back to the first place, by hand.
    await tester.drag(find.byType(KochmodusPlaceBar), const Offset(900, 0));
    await tester.pumpAndSettle();

    expect(start, findsNothing);
    expect(end, findsOneWidget);
    await close(tester);
  });

  testWidgets('K91: a bar that shows every place does not fade', (
    tester,
  ) async {
    await openLook(tester, harness, at: 3, width: 1600);
    await harness.idle(tester);

    expect(start, findsNothing);
    expect(end, findsNothing);
    await close(tester);
  });

  testWidgets('K91: a tap on a place under the fade still opens it', (
    tester,
  ) async {
    await openLook(tester, harness, at: 3);
    await harness.idle(tester);

    await tester.tapAt(tester.getCenter(start));
    await harness.idle(tester);

    final run = await harness.storedRun(tester, 'recipe-t1');
    expect((run.step, run.guideStep), isNot((CookRunStep.cook, 3)));
    await close(tester);
  });
}
