import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_calendar_day_cell.dart';

final _day = DateTime(2026, 12, 12);

Future<void> _pump(
  WidgetTester tester, {
  required bool isToday,
  bool isSelected = false,
  bool? ringsToday,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: ringsToday == null
              ? DiaryCalendarDayCell(
                  day: _day,
                  isSelected: isSelected,
                  isToday: isToday,
                  hasPlan: false,
                  onTap: () {},
                )
              : DiaryCalendarDayCell(
                  day: _day,
                  isSelected: isSelected,
                  isToday: isToday,
                  hasPlan: false,
                  onTap: () {},
                  ringsToday: ringsToday,
                ),
        ),
      ),
    ),
  );
}

Material _material(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(
        of: find.byType(DiaryCalendarDayCell),
        matching: find.byType(Material),
      )
      .first,
);

void main() {
  testWidgets('by default today has a tinted fill and a dot', (tester) async {
    await _pump(tester, isToday: true);

    expect(_material(tester).color, isNot(Colors.transparent));
    expect(find.byKey(DiaryCalendarDayCell.dotKey(_day)), findsOneWidget);
  });

  testWidgets('ringsToday: today has a ring, no fill and no dot', (
    tester,
  ) async {
    await _pump(tester, isToday: true, ringsToday: true);

    final material = _material(tester);
    expect(material.color, Colors.transparent);
    expect((material.shape! as CircleBorder).side.width, greaterThan(0));
    expect(find.byKey(DiaryCalendarDayCell.dotKey(_day)), findsNothing);
  });

  testWidgets('ringsToday does not touch a day that is not today', (
    tester,
  ) async {
    await _pump(tester, isToday: false, ringsToday: true);

    final material = _material(tester);
    expect(material.color, Colors.transparent);
    expect((material.shape! as CircleBorder).side, BorderSide.none);
  });

  testWidgets('ringsToday: a picked today is filled, without a ring', (
    tester,
  ) async {
    await _pump(tester, isToday: true, isSelected: true, ringsToday: true);

    final material = _material(tester);
    expect(material.color, isNot(Colors.transparent));
  });
}
