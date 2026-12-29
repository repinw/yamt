// The rows of F2, F3, F5, F8, and F10 that depend on goals and weigh-ins,
// from the stored data to the screen.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/progress_tdee_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'tiles_harness.dart';

final Finder _weight = tileOf(AppRoutes.homeProgressWeight);
final Finder _tdee = tileOf(AppRoutes.homeProgressTdee);

/// The example weigh-ins up to [day] of December.
List<ManualHealthWeightEntry> _until(int day) => tilesWeighIns()
    .where((entry) => !entry.day.isAfter(DateTime(2026, 12, day)))
    .toList();

ManualHealthWeightEntry _weighIn(DateTime day, double kg) =>
    ManualHealthWeightEntry(day: day, weightKg: kg);

/// The kg per week on the tile "Gewicht", or `null` without a pace.
String? _pace(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: _weight,
        matching: find.textContaining('kg pro Woche'),
      ),
    )
    .firstOrNull
    ?.data;

Future<void> _pickEarlier(WidgetTester tester, int number) async {
  await tester.tap(find.byKey(ProgressScopeSwitch.goalMenuKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ProgressScopeSwitch.goalEntryKey(number)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F2: a goal of another year names the year', (tester) async {
    await pumpTiles(tester, settings: tilesSettings(earlierYear: 2025));

    await tester.tap(find.byKey(ProgressScopeSwitch.goalMenuKey));
    await tester.pumpAndSettle();

    expect(find.text('Aug. bis Sept. 2025'), findsOneWidget);
  });

  testWidgets('F3: an earlier goal shows its start and end weight and the '
      'average pace of its days', (tester) async {
    await pumpTiles(
      tester,
      weighIns: [
        _weighIn(DateTime(2026, 8, 3), 84),
        for (var i = 1; i <= 38; i++) _weighIn(DateTime(2026, 8, 3 + i), 82),
        ...tilesWeighIns(),
      ],
    );

    await _pickEarlier(tester, 2);

    expect(wordsIn(_weight, '84,0 → 82,0 kg'), findsOneWidget);
    // 2 kg over 38 days.
    expect(_pace(tester), '−0,4 kg pro Woche');
  });

  testWidgets('F3: this goal shows the pace of now, all goals the average', (
    tester,
  ) async {
    await pumpTiles(tester, weighIns: tilesWeighIns(bend: 1));

    expect(_pace(tester), startsWith('+'));

    await tester.tap(
      find.byKey(ProgressScopeSwitch.chipKey(ProgressScope.all)),
    );
    await tester.pumpAndSettle();
    expect(_pace(tester), startsWith('−'));
  });

  testWidgets('F5: fewer than 7 days with weights give no pace', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      weighIns: [
        for (var day = 27; day <= 29; day++)
          _weighIn(DateTime(2026, 12, day), 78),
      ],
    );

    expect(_pace(tester), isNull);
    expect(wordsIn(_weight, 'noch 4,0 kg bis 74'), findsOneWidget);
    expect(find.textContaining('um den'), findsNothing);
  });

  testWidgets('F5: 14 days without a weigh-in give no pace and no date', (
    tester,
  ) async {
    await pumpTiles(tester, weighIns: _until(15));

    expect(_pace(tester), isNull);
    expect(find.textContaining('um den'), findsNothing);
  });

  testWidgets('F8: after 7 days without a weigh-in the tile says so', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      weighIns: [..._until(21), _weighIn(DateTime(2026, 12, 22), 77.9)],
    );

    expect(wordsIn(_tdee, 'unsicher: 7 Tage nicht gewogen'), findsOneWidget);
  });

  testWidgets('F8: a weigh-in before the start of a new goal counts', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      settings: tilesSettings(start: DateTime(2026, 12, 26)),
      weighIns: [..._until(18), _weighIn(DateTime(2026, 12, 19), 77.9)],
    );

    expect(wordsIn(_tdee, 'unsicher: 10 Tage nicht gewogen'), findsOneWidget);
  });

  testWidgets('F10: the next Rückblick follows the weeks of the goal', (
    tester,
  ) async {
    await pumpTiles(tester);
    await openTile(tester, AppRoutes.homeProgressTdee);

    // 16 weeks after Friday, 11 September.
    expect(wordsIn(find.byType(ProgressTdeePage), '1. Jan.'), findsOneWidget);
  });
}
