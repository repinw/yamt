// Stacks of the dashboard and tiles with nothing to show (#1061): outside edit
// mode a page without content is left out, in edit mode every page shows.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

import 'diary_dashboard_harness.dart';

const String _kcal = DiaryTileIds.kcal;
const String _weight = DiaryTileIds.weight;
const String _tdee = DiaryTileIds.tdee;

Finder get _dots => find.byKey(DiaryTileEditKeys.stackDots);

int _dotCount(WidgetTester tester, String id) => [
  for (var i = 0; i < 6; i++)
    if (find
        .descendant(
          of: slotOf(id),
          matching: find.byKey(DiaryTileEditKeys.stackDot(i)),
        )
        .evaluate()
        .isNotEmpty)
      i,
].length;

int? _markedDot(String id) {
  for (var i = 0; i < 6; i++) {
    final dot = find.descendant(
      of: slotOf(id),
      matching: find.byKey(DiaryTileEditKeys.stackDot(i)),
    );
    if (find
        .descendant(
          of: dot,
          matching: find.byKey(DiaryTileEditKeys.stackDotMarked),
        )
        .evaluate()
        .isNotEmpty) {
      return i;
    }
  }
  return null;
}

Future<void> _swipeLeft(WidgetTester tester, String id) async {
  await tester.drag(slotOf(id), const Offset(-120, 0));
  await tester.pumpAndSettle();
}

void main() {
  final stack = layoutOf([
    stackOf(_kcal, [_weight, _tdee]),
  ]);

  testWidgets('a stack whose bottom tile has nothing to show shows only the '
      'other pages', (tester) async {
    tilesWithContent = {_weight, _tdee};
    await pumpDashboard(tester, stack);

    expect(inSlot(_kcal, '${bodyOf(_weight)} number s2x1'), findsOneWidget);
    expect(find.textContaining(bodyOf(_kcal)), findsNothing);
    expect(_dotCount(tester, _kcal), 2);

    await _swipeLeft(tester, _kcal);

    expect(inSlot(_kcal, '${bodyOf(_tdee)} number s2x1'), findsOneWidget);
    expect(find.textContaining(bodyOf(_kcal)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the dots count the pages with content', (tester) async {
    tilesWithContent = {_kcal, _tdee};
    await pumpDashboard(tester, stack);

    expect(_dotCount(tester, _kcal), 2);
    expect(find.textContaining(bodyOf(_weight)), findsNothing);
  });

  testWidgets('a stack with one page left shows no dots', (tester) async {
    tilesWithContent = {_tdee};
    await pumpDashboard(tester, stack);

    expect(_dots, findsNothing);
    expect(find.textContaining(bodyOf(_tdee)), findsOneWidget);
  });

  testWidgets('a stack with no content leaves no gap', (tester) async {
    tilesWithContent = {DiaryTileIds.budget};
    await pumpDashboard(
      tester,
      layoutOf([
        stackOf(_kcal, [_weight]),
        DiaryTilePlacement.of(
          diaryDashboardTileSpecs.firstWhere(
            (s) => s.id == DiaryTileIds.budget,
          ),
        ),
      ]),
    );

    expect(slotOf(_kcal), findsNothing);
    final board = tester.getRect(find.byKey(DiaryDashboardKeys.dashboard));
    expect(
      tester.getRect(slotOf(DiaryTileIds.budget)).top,
      closeTo(board.top, 0.5),
      reason: 'the budget tile starts at the top of the dashboard',
    );
  });

  testWidgets('a tile with nothing to show has no name outside edit mode '
      'and shows its name in edit mode', (tester) async {
    tilesWithContent = {_kcal};
    final container = await pumpDashboard(
      tester,
      layoutOf([stackOf(_kcal, const []), stackOf(_tdee, const [])]),
    );

    expect(find.text(nameOf(_tdee)), findsNothing);
    expect(find.textContaining(bodyOf(_tdee)), findsNothing);

    await holdTile(tester, _kcal);
    expect(find.text(nameOf(_tdee)), findsOneWidget);

    container.read(diaryDashboardEditControllerProvider.notifier).finish();
    await tester.pumpAndSettle();
    expect(find.text(nameOf(_tdee)), findsNothing);
  });

  testWidgets('the front page of a stack survives entering and leaving '
      'edit mode', (tester) async {
    tilesWithContent = null;
    final container = await pumpDashboard(tester, stack);
    await _swipeLeft(tester, _kcal);
    expect(find.textContaining(bodyOf(_weight)), findsOneWidget);

    final hold = await tester.startGesture(tester.getCenter(slotOf(_kcal)));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await hold.up();
    await tester.pumpAndSettle();
    expect(container.read(diaryDashboardEditControllerProvider), isTrue);
    expect(_markedDot(_kcal), 1, reason: 'still on the second page');

    container.read(diaryDashboardEditControllerProvider.notifier).finish();
    await tester.pumpAndSettle();
    expect(container.read(diaryDashboardEditControllerProvider), isFalse);
    expect(_markedDot(_kcal), 1, reason: 'still on the second page');
    expect(find.textContaining(bodyOf(_weight)), findsOneWidget);
  });

  testWidgets('a tile hidden without a stack and added again by "+" does not '
      'come back selected with an open menu', (tester) async {
    tilesWithContent = null;
    await pumpDashboard(
      tester,
      layoutOf([stackOf(_kcal, const []), stackOf(_weight, const [])]),
    );
    await holdTile(tester, _weight);
    expect(find.byKey(DiaryTileEditKeys.menu), findsOneWidget);

    await tapInMenu(tester, DiaryTileEditKeys.menuHide);
    expect(slotOf(_weight), findsNothing);

    await tester.tap(find.byKey(DiaryTileEditKeys.plusTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DiaryDashboardKeys.addTile(_weight)));
    await tester.pumpAndSettle();

    expect(slotOf(_weight), findsOneWidget);
    expect(find.byKey(DiaryTileEditKeys.menu), findsNothing);
    expect(
      find.descendant(
        of: slotOf(_weight),
        matching: find.byKey(DiaryTileEditKeys.frame),
      ),
      findsNothing,
    );
  });
}
