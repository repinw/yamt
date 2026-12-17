import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_day_type_section.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_goal_card.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tdee_section.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_week_section.dart';

import '../../../helpers/fake_progress_photo_repository.dart';
import '../../../helpers/progress_photo_harness.dart';
import '../../../helpers/progress_source_overrides.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget section, {
  bool twoGoals = false,
}) async {
  await pumpProgressPhotoHarness(
    tester,
    home: SingleChildScrollView(child: section),
    photos: FakeProgressPhotoRepository(),
    goalSettings: twoGoals ? progressTwoGoalSettings() : null,
  );
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('K10: the run kicker reads "Abschnitt 3 · Tag 4 von 7"', (
    tester,
  ) async {
    await _pump(tester, const ProgressWeekSection());

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^Abschnitt \d+ · Tag \d+ von \d+$')
                .hasMatch(widget.data ?? ''),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Run'), findsNothing);
  });

  testWidgets('K11: the daily-consumption section says "Berechneter '
      'Verbrauch", not TDEE', (tester) async {
    await _pump(tester, const ProgressTdeeSection(scope: ProgressScope.goal));

    expect(find.textContaining('Berechneter Verbrauch'), findsWidgets);
    expect(find.textContaining('TDEE'), findsNothing);
    expect(find.textContaining('Check-in'), findsNothing);
    expect(find.textContaining('Rückblick'), findsOneWidget);
  });

  testWidgets('K12: the day-type title reads "Training und normaler Tag" '
      'and the kicker "Durchschnitt seit Zielstart"', (tester) async {
    await _pump(
      tester,
      const ProgressDayTypeSection(scope: ProgressScope.goal),
    );

    expect(find.text('Training und normaler Tag'), findsOneWidget);
    expect(find.text('Durchschnitt seit Zielstart'), findsOneWidget);
    expect(find.textContaining('vs.'), findsNothing);
  });

  testWidgets('K12: the kicker of a past goal reads "Durchschnitt Ziel 1"', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProgressDayTypeSection(scope: ProgressPastGoalScope(1)),
      twoGoals: true,
    );

    expect(find.text('Durchschnitt Ziel 1'), findsOneWidget);
  });

  testWidgets('K12: the kicker of all goals reads "Durchschnitt aller '
      'Ziele"', (tester) async {
    await _pump(
      tester,
      const ProgressDayTypeSection(scope: ProgressScope.all),
      twoGoals: true,
    );

    expect(find.text('Durchschnitt aller Ziele'), findsOneWidget);
  });

  testWidgets('K13: the goal card reads "Im Schnitt 1.980 kcal am Tag", '
      'without Ø', (tester) async {
    await _pump(tester, const ProgressGoalCard(scope: ProgressScope.goal));

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^Im Schnitt [\d.]+ kcal am Tag$')
                .hasMatch(widget.data ?? ''),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Ø'), findsNothing);
  });
}
