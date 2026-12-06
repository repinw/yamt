import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/presentation/widgets/calorie_goal_training_days_card.dart';

import '../../../../core/theme/acceptance/acceptance_harness.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    List<int> weekdays = const [1, 3, 5],
    double offset = 250,
  }) => pumpGerman(
    tester,
    SingleChildScrollView(
      child: CalorieGoalTrainingDaysCard(
        baseGoalKcal: 2000,
        trainingWeekdays: weekdays,
        trainingDayKcalOffset: offset,
        onTrainingWeekdaysChanged: (_) {},
        onOffsetChanged: (_) {},
      ),
    ),
  );

  testWidgets('the card texts come from the German ARB, without emoji', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Trainingstage und Kalorienverteilung'), findsOneWidget);
    expect(
      find.text(
        'Jede Einheit zählt zum Verbrauch und landet auf ihrem Trainingstag.',
      ),
      findsOneWidget,
    );
    expect(find.text('Trainingstage wählen'), findsOneWidget);
    expect(find.text('Kalorien pro Einheit'), findsOneWidget);
    expect(find.text('Nicht mitzählen'), findsOneWidget);
    expect(find.text('250 kcal'), findsOneWidget);
    expect(find.text('Training (3 Tage)'), findsOneWidget);
    expect(find.text('Ruhetag (4 Tage)'), findsOneWidget);

    final allText = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .join();
    expect(allText, isNot(contains('\u{1F3CB}')));
    expect(allText, isNot(contains('\u{1F6CB}')));
  });

  testWidgets('one training day reads in the singular', (tester) async {
    await pump(tester, weekdays: const [2]);

    expect(find.text('Training (1 Tag)'), findsOneWidget);
    expect(find.text('Ruhetag (6 Tage)'), findsOneWidget);
  });

  testWidgets('the weekday chips and the card use no heavy weight', (
    tester,
  ) async {
    await pump(tester);

    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.style?.fontWeight, isNot(FontWeight.w900));
    }
  });
}
