// M36 to M40 of lib/features/diary/CRITERIA.md (#1015 step 2): the view
// "Balken" needs the switch "Soll-Strich", which a new install has on; the
// update turns it on once; turning it off switches to "Liste"; choosing
// "Balken" turns it on; a meal time without target shows only the number.
//
// The state of a phone before the update is what the build before kept under
// the old key: nothing when the marker was off, the int 1 when it was on; a
// layout is stored with the old single view of "Essensliste" or not.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

final Finder _lunchRow = find.byKey(DiaryMealsSectionKeys.entryTile('l1'));

final List<CalorieEntry> _eaten = [
  food('l1', 'Nudeln', MealType.lunch, kcal: 300),
];

bool _barsShown() => showsBars();

bool _listShown() => _lunchRow.evaluate().isNotEmpty && !showsBars();

Future<DiaryAcceptanceHarness> _day({
  int? beforeUpdate,
  FoodListView? view,
  String? storedMode,
  bool pause = false,
  String shares = '20,50,20,10',
  List<CalorieEntry> eaten = const [],
  List<CalorieEntry> planned = const [],
}) => mealDay(
  eaten: eaten.isEmpty && !pause ? _eaten : eaten,
  planned: planned,
  view: view,
  storedMode: storedMode,
  markerBeforeUpdate: beforeUpdate,
  pauseToday: pause,
  shares: shares,
);

void main() {
  group('M36', () {
    testWidgets('M36: a new install shows "Balken" with "Soll-Strich" on', (
      tester,
    ) async {
      final harness = await _day();
      await harness.pumpHome(tester);

      expect(_barsShown(), isTrue);
      expect(await readSollStrich(tester), isTrue);
    });

    testWidgets('M36: a new install has the meal targets that "Soll-Strich" '
        'gives: the bar reads "eaten / target"', (tester) async {
      final harness = await _day();
      await harness.pumpHome(tester);

      expect(
        tester
            .widget<Text>(find.byKey(MealBarKeys.barNumber('lunch')))
            .data!
            .replaceAll(' kcal', ''),
        '300 / 730',
      );
    });

    testWidgets('M36: with "Soll-Strich" off only "Liste" shows, never '
        '"Balken"', (tester) async {
      final harness = await _day(view: FoodListView.bars);
      await harness.pumpHome(tester);
      expect(_barsShown(), isTrue, reason: 'setup');

      await setSollStrich(tester, on: false);

      expect(_listShown(), isTrue);
      expect(_barsShown(), isFalse);
    });
  });

  group('M37', () {
    for (final (name, before, mode) in [
      ('off, no layout stored', null, null),
      ('off, a layout with the old single view stored', null, 'card'),
      ('on, no layout stored', 1, null),
      ('on, a layout with the old single view stored', 1, 'card'),
    ]) {
      testWidgets('M37: before the update "Soll-Strich" was $name: now it is '
          'on and "Essensliste" shows "Balken"', (tester) async {
        final harness = await _day(beforeUpdate: before, storedMode: mode);
        await harness.pumpHome(tester);

        expect(_barsShown(), isTrue);
        expect(await readSollStrich(tester), isTrue);
      });
    }

    testWidgets('M37: turned off after the update, "Soll-Strich" stays off '
        'after a restart; the update does not turn it on again', (
      tester,
    ) async {
      final harness = await _day(storedMode: 'card');
      await harness.pumpHome(tester);
      await setSollStrich(tester, on: false);

      await harness.restartHome(tester);

      expect(await readSollStrich(tester), isFalse);
      expect(_listShown(), isTrue);
    });
  });

  group('M38', () {
    testWidgets('M38: turning "Soll-Strich" off shows "Liste" at once, and '
        'still after a restart', (tester) async {
      final harness = await _day(view: FoodListView.bars);
      await harness.pumpHome(tester);
      expect(_barsShown(), isTrue, reason: 'setup');

      await setSollStrich(tester, on: false);

      expect(_listShown(), isTrue);

      await harness.restartHome(tester);

      expect(_listShown(), isTrue);
    });

    testWidgets('M38: turning "Soll-Strich" on again does not bring "Balken" '
        'back', (tester) async {
      final harness = await _day(view: FoodListView.bars);
      await harness.pumpHome(tester);
      await setSollStrich(tester, on: false);

      await setSollStrich(tester, on: true);

      expect(_listShown(), isTrue);
      expect(_barsShown(), isFalse);

      await harness.restartHome(tester);

      expect(_listShown(), isTrue);
    });
  });

  group('M39', () {
    Future<DiaryAcceptanceHarness> offDay(WidgetTester tester) async {
      final harness = await _day(view: FoodListView.bars);
      await harness.pumpHome(tester);
      await setSollStrich(tester, on: false);
      return harness;
    }

    testWidgets('M39: "Balken" is not greyed out in "Ansicht" while '
        '"Soll-Strich" is off', (tester) async {
      await offDay(tester);

      final sheet = await openViewChoice(tester);

      final choice = find.byKey(DiaryDashboardKeys.mode(FoodListView.bars.id));
      expect(choice, findsOneWidget);
      for (final faded in tester.widgetList<Opacity>(
        find.ancestor(of: choice, matching: find.byType(Opacity)),
      )) {
        expect(faded.opacity, 1, reason: '"Balken" is not greyed out');
      }
      expect(
        find.ancestor(
          of: choice,
          matching: find.byWidgetPredicate(
            (widget) =>
                (widget is IgnorePointer && widget.ignoring) ||
                (widget is AbsorbPointer && widget.absorbing),
          ),
        ),
        findsNothing,
        reason: 'it can be tapped',
      );
      await tapView(tester, sheet, FoodListView.bars.label);
    });

    testWidgets('M39: choosing "Balken" shows "Balken" and turns '
        '"Soll-Strich" on', (tester) async {
      await offDay(tester);
      final sheet = await openViewChoice(tester);
      await tapView(tester, sheet, FoodListView.bars.label);
      await tapViewDone(tester, sheet);
      await tapDone(tester);

      expect(_barsShown(), isTrue);
      expect(await readSollStrich(tester), isTrue);
    });

    testWidgets('M39: choosing "Balken" brings the meal targets: the bar '
        'reads "eaten / target"', (tester) async {
      await offDay(tester);
      final sheet = await openViewChoice(tester);
      await tapView(tester, sheet, FoodListView.bars.label);
      await tapViewDone(tester, sheet);
      await tapDone(tester);

      expect(
        tester
            .widget<Text>(find.byKey(MealBarKeys.barNumber('lunch')))
            .data!
            .replaceAll(' kcal', ''),
        contains(' / 730'),
      );
    });
  });

  group('M26', () {
    testWidgets('M26: "Zurücksetzen" also turns "Soll-Strich" on', (
      tester,
    ) async {
      final harness = await _day(view: FoodListView.bars);
      await harness.pumpHome(tester);
      await setSollStrich(tester, on: false);
      await holdTile(tester, DiaryTileIds.budget);

      await tapReset(tester);
      await confirmReset(tester);
      await tapDone(tester);

      expect(_barsShown(), isTrue);
      expect(await readSollStrich(tester), isTrue);
    });
  });

  group('M40', () {
    Rect? part(WidgetTester tester, Key key) {
      final rect = rectOf(tester, key);
      return rect == null || rect.width < 0.5 ? null : rect;
    }

    void expectOnlyNumber(WidgetTester tester, String number) {
      final text = tester
          .widget<Text>(find.byKey(MealBarKeys.barNumber('lunch')))
          .data!
          .replaceAll(' kcal', '');
      expect(text, number, reason: 'the number alone, no "/ ..."');
      expect(part(tester, MealBarKeys.barEaten('lunch')), isNull);
      expect(part(tester, MealBarKeys.barPlanned('lunch')), isNull);
      expect(part(tester, MealBarKeys.barOver('lunch')), isNull);
      expect(
        find.byKey(MealBarKeys.barPlannedLabel('lunch')),
        findsNothing,
        reason: 'no "+N"',
      );
      final bar = tester.getRect(find.byKey(MealBarKeys.bar('lunch')));
      final box = tester.getRect(find.byKey(MealBarKeys.barNumber('lunch')));
      expect(
        box.left >= bar.left - 0.5 && box.right <= bar.right + 0.5,
        isTrue,
        reason: 'the number stands in the bar',
      );
    }

    testWidgets('M40: pause day, 400 eaten, 200 planned: "400", no filled '
        'part, no "+N"', (tester) async {
      final harness = await _day(
        pause: true,
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: 400)],
        planned: [food('p1', 'Geplant', MealType.lunch, kcal: 200)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      expectOnlyNumber(tester, '400');
    });

    testWidgets('M40: share 0 %, 150 eaten: "150", no filled part, no '
        '"+N"', (tester) async {
      final harness = await _day(
        shares: '30,0,30,40',
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: 150)],
        planned: [food('p1', 'Geplant', MealType.lunch, kcal: 200)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      expectOnlyNumber(tester, '150');
    });

    testWidgets('M40: share 0 %, nothing eaten: "0", no "/ ..."', (
      tester,
    ) async {
      final harness = await _day(
        shares: '30,0,30,40',
        eaten: [food('e1', 'Essen', MealType.dinner, kcal: 100)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      // An empty meal time is one line since M54: "0" on its right, no
      // bar, no "/ ...".
      expect(find.byKey(MealBarKeys.emptyLine('lunch')), findsOneWidget);
      expect(find.byKey(MealBarKeys.bar('lunch')), findsNothing);
      final text = tester
          .widget<Text>(find.byKey(MealBarKeys.barNumber('lunch')))
          .data!
          .replaceAll(' kcal', '');
      expect(text, '0', reason: 'the number alone, no "/ ..."');
      expect(
        find.byKey(MealBarKeys.barPlannedLabel('lunch')),
        findsNothing,
        reason: 'no "+N"',
      );
    });
  });
}
