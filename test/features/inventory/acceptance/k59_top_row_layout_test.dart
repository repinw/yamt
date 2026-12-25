import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_pot_weighing_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_top_row_layout.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart' show openMealEatPage, pack, pumpVorrat, settle;
import 'eat_dock_handles.dart';
import 'k58_k59_support.dart';
import 'k59_when_pill_whole_test.dart' show expectPillWhole;
import 'plan_days_support.dart';

// Source: K59 in lib/features/inventory/CRITERIA.md (#1062). Review findings
// of the wrapped top row: "Planen" goes right-aligned under the pill when it
// does not fit (decided).

void main() {
  // Real glyph widths (Geist) instead of Ahem, for the phone-size tests at
  // text size 1.0.
  setUpAll(loadAppFonts);

  testWidgets('K59: the first amount change does not move the content below '
      'the top row (Plan is hidden, its row stays)', (tester) async {
    await openDetailsPage(tester, 2);
    expect(planPart, findsOneWidget, reason: 'Plan shows before a change');
    expect(
      tester.getTopLeft(planPart).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(whenPill).dy - 0.5),
      reason: 'precondition: Plan wrapped under the pill',
    );
    // The name stands under the top row: it must not jump when Plan hides.
    final name = find.text(k57Name).first;
    final before = tester.getTopLeft(name).dy;

    await dockEnterAmount(tester, '150');
    await settle(tester);

    expect(planPart, findsNothing, reason: 'a change hides Plan');
    expect(
      tester.getTopLeft(name).dy,
      closeTo(before, 0.5),
      reason: 'the name under the top row keeps its y position',
    );
  });

  testWidgets('K59: a pot weight too light locks Plan (it stays, K142) and the '
      'content under the top row keeps its y position (cooked meal page)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final meal = preparedMealTestData(name: 'Linsencurry')
        .copyWith(finalNetWeight: 800, potTareWeight: 1180);
    await pumpVorrat(
      tester,
      items: [pack('long-1', 500, name: k57Name)],
      openItemId: 'long-1',
      now: k57Now,
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);
    expect(planPart, findsOneWidget, reason: 'Plan shows before a change');
    expect(
      tester.getTopLeft(planPart).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(whenPill).dy - 0.5),
      reason: 'precondition: Plan wrapped under the pill',
    );
    final gross = find.byKey(EatPotWeighingSection.grossKey);
    await tester.ensureVisible(gross);
    await settle(tester);
    // Measured after the scroll to the field, so only a jump of the head
    // moves the name.
    final name = find.text('Linsencurry').first;
    final before = tester.getTopLeft(name).dy;
    // The empty pot weighs 1180 g, so 1000 g on the scale is too light.
    await tester.enterText(gross, '1000');
    await settle(tester);

    // K142: "Planen" never vanishes while I type; it stays, locked.
    expect(planPart, findsOneWidget, reason: 'Plan stays (K142)');
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('eat_page_plan_button')))
          .onPressed,
      isNull,
      reason: 'a too light pot locks Plan',
    );
    expect(
      tester.getTopLeft(name).dy,
      closeTo(before, 0.5),
      reason: 'the name under the top row keeps its y position',
    );
  });

  testWidgets('K59: text size 1.0: the first amount change keeps the top row '
      'one row, no blank band', (tester) async {
    await openDetailsPage(tester, 1, theme: AppTheme.light());
    expect(planPart, findsOneWidget, reason: 'Plan shows before a change');
    final name = find.text(k57Name).first;
    final before = tester.getTopLeft(name).dy;
    final row = find.byType(EatTopRowLayout);

    await dockEnterAmount(tester, '150');
    await settle(tester);

    expect(planPart, findsNothing, reason: 'a change hides Plan');
    expect(
      tester.getSize(row).height,
      lessThanOrEqualTo(48.5),
      reason: 'the top row is still one row (the close button is 48 high)',
    );
    expect(
      tester.getTopLeft(name).dy,
      closeTo(before, 0.5),
      reason: 'the name under the top row keeps its y position',
    );
  });

  testWidgets('K59: the close X lines up with the pill row, not the middle '
      'of the two rows', (tester) async {
    await openDetailsPage(tester, 2);
    expect(
      tester.getTopLeft(planPart).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(whenPill).dy - 0.5),
      reason: 'precondition: Plan wrapped under the pill',
    );

    expect(
      tester.getCenter(closeButton).dy,
      closeTo(tester.getCenter(whenPill).dy, 1),
      reason: 'the X sits in the pill row',
    );
  });

  for (final width in [411.0, 360.0]) {
    testWidgets('K59: text size 1.0 on $width dp: "Heute · Mittagessen" and '
        'Plan share one row', (tester) async {
      await openDetailsPage(tester, 1, width: width, theme: AppTheme.light());

      final pill = tester.getRect(whenPill);
      final plan = tester.getRect(planPart);
      expect(
        plan.top,
        lessThan(pill.bottom - 0.5),
        reason: 'Plan is not under the pill (pill $pill, plan $plan)',
      );
      expectPillWhole(tester, 'Heute · Mittagessen', ['Heute']);
    });
  }

  testWidgets('K59: English "Dec 15 · Breakfast" never splits between '
      '"Dec" and "15"', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              // Too narrow for the whole text on one line.
              width: 110,
              child: EatWhenMenu(
                loggedAt: DateTime(2026, 12, 15, 8),
                today: DateTime(2026, 12, 20),
                mealType: MealType.breakfast,
                onMealTypeChanged: (_) {},
                onDayPicked: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // A date never splits (K59). With the date first, greedy line breaking
    // keeps it whole while it fits a line, so the join itself is checked:
    // the month and the day are not separated by a plain, breakable space.
    final pill = paragraphOf('Dec 15 · Breakfast', within: whenPill);
    expect(pill, findsOneWidget);
    final raw = tester.widget<RichText>(pill).text.toPlainText();
    expect(raw, startsWith('Dec'));
    expect(
      raw.substring(0, raw.indexOf('15')).endsWith('Dec '),
      isFalse,
      reason: '"Dec" and "15" are joined by a plain space: "$raw"',
    );
    expect(tester.takeException(), isNull);
  });
}
