import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_draggable_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_meal_drop_zone.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag_copy.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag_scope.dart';
import 'package:yamt/l10n/app_localizations.dart';

const DiaryMovableRow _apple = (
  ids: ['apple'],
  isPlan: false,
  meal: MealType.dinner,
);

/// A scrolling list of the four meals, 200 high each, that hides its empty
/// ones without a drag, inside an area that has a hold of its own.
class _Page extends StatefulWidget {
  const new({
    required this.moves,
    required this.holds,
    this.hidesEmpty = false,
  });

  final List<(DiaryMovableRow, MealType)> moves;
  final List<int> holds;
  final bool hidesEmpty;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  var _hasApple = true;

  void removeApple() => setState(() => _hasApple = false);

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: GestureDetector(
          onLongPress: () => widget.holds.add(1),
          child: DiaryRowDragScope(
            onMove: (row, meal) => widget.moves.add((row, meal)),
            builder: (context, {required isDragging}) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 100, child: Text('oben')),
                for (final meal in MealType.sectionOrder)
                  if (!widget.hidesEmpty ||
                      isDragging ||
                      meal == MealType.dinner)
                    DiaryMealDropZone(
                      key: ValueKey(meal),
                      meal: meal,
                      child: SizedBox(
                        height: 200,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(meal.name),
                            if (meal == MealType.dinner && _hasApple)
                              const DiaryDraggableRow(
                                row: _apple,
                                child: SizedBox(
                                  height: 50,
                                  child: Text('Apfel'),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 900),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  late List<(DiaryMovableRow, MealType)> moves;
  late List<int> holds;

  setUp(() {
    moves = [];
    holds = [];
  });

  Future<void> pump(WidgetTester tester, {bool hidesEmpty = false}) async {
    tester.view
      ..physicalSize = const Size(400, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _Page(moves: moves, holds: holds, hidesEmpty: hidesEmpty),
    );
    await tester.pumpAndSettle();
  }

  Future<TestGesture> hold(WidgetTester tester) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Apfel')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pump();
    return gesture;
  }

  testWidgets('a held row lifts, says what letting go does, and lands', (
    tester,
  ) async {
    await pump(tester);
    final gesture = await hold(tester);
    expect(find.byKey(DiaryRowDragCopy.key), findsOneWidget);
    expect(find.byKey(DiaryDraggableRow.placeKey('apple')), findsOneWidget);

    await gesture.moveTo(tester.getCenter(find.text('lunch')));
    await tester.pump();
    expect(
      find.byKey(DiaryMealDropZone.frameKey(MealType.lunch)),
      findsOneWidget,
    );
    expect(find.text('Loslassen: Zum Mittagessen verschieben'), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, [(_apple, MealType.lunch)]);
    expect(find.byKey(DiaryRowDragCopy.key), findsNothing);
    expect(find.byKey(DiaryDraggableRow.placeKey('apple')), findsNothing);
    expect(holds, isEmpty, reason: 'the hold around the list stays quiet');
  });

  testWidgets('over its own meal or beside every meal nothing happens', (
    tester,
  ) async {
    await pump(tester);
    var gesture = await hold(tester);
    await gesture.moveTo(tester.getCenter(find.text('dinner')));
    await tester.pump();
    expect(
      find.byKey(DiaryMealDropZone.frameKey(MealType.dinner)),
      findsNothing,
    );
    await gesture.up();
    await tester.pumpAndSettle();

    gesture = await hold(tester);
    await gesture.moveTo(tester.getCenter(find.text('lunch')));
    await tester.pump();
    await gesture.moveTo(tester.getCenter(find.text('oben')));
    await tester.pump();
    expect(
      find.byKey(DiaryMealDropZone.frameKey(MealType.lunch)),
      findsNothing,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, isEmpty);
  });

  testWidgets('a hold beside the row belongs to what is around the list', (
    tester,
  ) async {
    await pump(tester);
    await tester.longPress(find.text('lunch'));
    await tester.pumpAndSettle();
    expect(holds, [1]);
    expect(moves, isEmpty);
  });

  testWidgets('empty meals that show for the drag leave the row in place', (
    tester,
  ) async {
    await pump(tester, hidesEmpty: true);
    final before = tester.getTopLeft(find.text('Apfel'));
    final gesture = await hold(tester);
    await tester.pump();
    expect(find.text('breakfast'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(DiaryDraggableRow.placeKey('apple'))),
      before,
    );
    // A finger that only trembles moves nothing.
    await gesture.moveBy(const Offset(0, 5));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, isEmpty);
    expect(find.text('breakfast'), findsNothing);
    expect(tester.getTopLeft(find.text('Apfel')), before);
  });

  testWidgets('the meal under a resting finger counts, also after a scroll', (
    tester,
  ) async {
    await pump(tester);
    final gesture = await hold(tester);
    await gesture.moveTo(const Offset(200, 995));
    // The page scrolls while the finger rests at its lower edge.
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    expect(position.pixels, greaterThan(0));
    await gesture.up();
    await tester.pumpAndSettle();
    // The snack stood under the finger at first and scrolled away.
    expect(moves, isEmpty);
  });

  testWidgets('a row that goes away ends its drag', (tester) async {
    await pump(tester);
    final gesture = await hold(tester);
    await gesture.moveTo(tester.getCenter(find.text('lunch')));
    await tester.pump();
    tester.state<_PageState>(find.byType(_Page)).removeApple();
    await tester.pumpAndSettle();
    expect(find.byKey(DiaryRowDragCopy.key), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, isEmpty);
  });

  testWidgets('a cancelled touch changes nothing', (tester) async {
    await pump(tester);
    final gesture = await hold(tester);
    await gesture.moveTo(tester.getCenter(find.text('lunch')));
    await tester.pump();
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(find.byKey(DiaryRowDragCopy.key), findsNothing);
    expect(moves, isEmpty);
  });
}
