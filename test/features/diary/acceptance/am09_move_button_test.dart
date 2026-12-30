import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/food_snack_bar_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../inventory/acceptance/eat_list_fixtures.dart' show chiliEntry;
import 'am_harness.dart';

// Source: AM9 in lib/features/diary/CRITERIA.md (user 2026-12-29, #1061
// solution 4, mock version F). Today is 12.12.2026.

CalorieEntry _banane({MealType meal = MealType.snack, DateTime? at}) =>
    haferflocken(name: 'Banane', amount: 120, at: at).copyWith(mealType: meal);

final Finder _move = find.byKey(EatWhenMenu.buttonKey);
final Finder _plan = find.byKey(const Key('eat_page_plan_button'));

/// The coloured pill of "Verschieben", inside its tap area.
final Finder _movePill = find
    .descendant(of: _move, matching: find.byType(DecoratedBox))
    .first;

final Finder _planPill = find
    .descendant(of: _plan, matching: find.byType(Material))
    .first;

Finder _meal(MealType meal) => find.byKey(EatWhenMenu.mealKey(meal));

Future<void> _open(
  WidgetTester tester,
  CalorieEntry entry, {
  double scale = 1,
}) => openDetailsPage(
  tester,
  scale,
  theme: AppTheme.light(),
  entryOverride: entry,
  moreOverrides: [
    ...EatMemory().provide,
    plannedEntryRepositoryProvider.overrideWithValue(
      FakePlannedEntryRepository(),
    ),
  ],
);

/// The words of the top row show whole, and the row stays on the screen.
void _expectTopRowWhole(WidgetTester tester, List<String> words) {
  for (final word in words) {
    final inText = paragraphOf(word, within: whenText);
    final shown = inText.evaluate().isNotEmpty
        ? inText
        : find.descendant(
            of: find.byKey(const Key('eat_head_top_row')),
            matching: paragraphOf(word),
          );
    expectShownInFull(tester, shown);
    expectNotClipped(tester, shown, word);
    expectPartsOnOneLine(tester, shown, [word]);
  }
  final screen = tester.view.physicalSize.width;
  for (final part in [closeButton, whenText, _move, _plan]) {
    final rect = tester.getRect(part);
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(screen));
  }
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('AM9: X, "Heute" above "Snack", then "Verschieben" grey and '
      '"Planen" green beside each other; the main button reads "Nochmal '
      'eintragen"', (tester) async {
    await _open(tester, _banane());

    expect(textsUnder(tester, whenText), ['Heute', 'Snack']);
    expect(textsUnder(tester, _move), ['Verschieben']);
    expect(textsUnder(tester, _plan), ['Planen']);
    expect(mainText(tester), 'Nochmal eintragen');

    final text = tester.getRect(whenText);
    final move = tester.getRect(_movePill);
    final plan = tester.getRect(_planPill);
    expect(tester.getRect(closeButton).right, lessThan(text.left));
    expect(text.right, lessThan(move.left));
    expect(move.right, lessThan(plan.left));
    expect(move.top, closeTo(plan.top, 0.5));
    expect(move.height, closeTo(plan.height, 0.5));
    expect(tester.getSize(_move).height, greaterThanOrEqualTo(48));

    final context = tester.element(_move);
    final moveBox = tester.widget<DecoratedBox>(_movePill).decoration;
    expect(
      (moveBox as BoxDecoration).color,
      Theme.of(context).colorScheme.secondaryContainer,
    );
    expect(
      tester.widget<Material>(_planPill).color,
      FoodLabelColors.of(context).accent,
    );
    expect(
      tester
          .widget<Text>(
            find.descendant(of: whenText, matching: find.text('Heute')),
          )
          .style
          ?.color,
      FoodLabelColors.of(context).muted,
    );
    // Neither an arrow nor a pill.
    for (final type in [Icon, DecoratedBox]) {
      expect(
        find.descendant(of: whenText, matching: find.byType(type)),
        findsNothing,
      );
    }
  });

  testWidgets('AM9: a tap on the day or the meal does nothing', (tester) async {
    await _open(tester, _banane());
    for (final word in ['Heute', 'Snack']) {
      await tester.tap(
        find.descendant(of: whenText, matching: find.text(word)),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(_meal(MealType.snack), findsNothing);
    }
    expect(textsUnder(tester, whenText), ['Heute', 'Snack']);
  });

  testWidgets('AM9: "Verschieben" opens the meals with a check at "Snack"; '
      '"Frühstück" saves at once, offers "Rückgängig", and shows at the top', (
    tester,
  ) async {
    await _open(tester, _banane());
    await tester.tap(_move);
    await tester.pumpAndSettle();
    for (final meal in MealType.sectionOrder) {
      expect(
        tester.widget<CheckedPopupMenuItem<Object>>(_meal(meal)).checked,
        meal == MealType.snack,
      );
    }
    expect(find.text('Anderer Tag…'), findsOneWidget);
    // The choice covers neither the day and the meal nor the button.
    final choice = tester.getRect(_meal(MealType.sectionOrder.first));
    expect(choice.top, greaterThanOrEqualTo(tester.getRect(whenText).bottom));
    expect(choice.top, greaterThanOrEqualTo(tester.getRect(_movePill).bottom));

    await tester.tap(_meal(MealType.breakfast));
    await tester.pumpAndSettle();
    expect(textsUnder(tester, whenText), ['Heute', 'Frühstück']);
    expectFoodSnackBar(tester, 'Banane zum Frühstück verschoben', 'Banane');
    expect(find.text('Rückgängig'), findsWidgets);
  });

  testWidgets('AM9: "Anderer Tag…", 10 December: "10. Dez." above "Snack"', (
    tester,
  ) async {
    await _open(tester, _banane());
    await tester.tap(_move);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await tester.pumpAndSettle();
    expect(find.text('Verschieben auf'), findsOneWidget);
    await tester.tap(find.text('10'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textsUnder(tester, whenText).map(plainWords), ['10. Dez.', 'Snack']);
    expectFoodSnackBar(tester, 'Banane auf den 10. Dez. verschoben', 'Banane');

    // On this short screen the message lies over the calendar's "OK".
    await tester.pump(AppDurations.snackBar);
    await tester.pumpAndSettle();
    await tester.tap(_move);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textsUnder(tester, whenText), ['Heute', 'Snack']);
    expectFoodSnackBar(tester, 'Banane auf heute verschoben', 'Banane');
  });

  testWidgets('AM9: the calendar of "Planen" is titled "Planen für"', (
    tester,
  ) async {
    await _open(tester, _banane());
    await tester.tap(_plan);
    await tester.pumpAndSettle();
    expect(find.text('Planen für'), findsOneWidget);
  });

  testWidgets(
    'AM9, GP3: the message after "Planen" names the food and the day',
    (tester) async {
      await _open(tester, _banane());
      await tester.tap(_plan);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expectFoodSnackBar(tester, 'Banane für morgen geplant', 'Banane');
    },
  );

  testWidgets('AM9: the message after a changed amount shows the food', (
    tester,
  ) async {
    await _open(tester, _banane());
    await dockEnterAmount(tester, '150');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expectFoodSnackBar(tester, 'Eintrag aktualisiert', 'Banane');
  });

  testWidgets('AM9: a changed amount hides "Planen"; "Verschieben" stays '
      'where it was and still works', (tester) async {
    await _open(tester, _banane());
    final before = tester.getRect(_move);
    await dockEnterAmount(tester, '150');
    await tester.pumpAndSettle();

    expect(mainText(tester), 'Speichern');
    expect(find.text('Planen'), findsNothing);
    expect(tester.getRect(_move), before);
    await tester.tap(_move);
    await tester.pumpAndSettle();
    await tester.tap(_meal(MealType.lunch));
    await tester.pumpAndSettle();
    expect(textsUnder(tester, whenText), ['Heute', 'Mittagessen']);
  });

  testWidgets('AM9: portions of a cooked meal have no "Planen"; '
      '"Verschieben" stands alone at the right end', (tester) async {
    await _open(tester, chiliEntry(at: DateTime(2026, 12, 12, 12)));
    expect(find.text('Planen'), findsNothing);
    final row = tester.getRect(find.byKey(const Key('eat_head_top_row')));
    final move = tester.getRect(_movePill);
    // The room right of it is the page margin, too small for a button.
    expect(row.right - move.right, lessThan(48));
  });

  for (final (day, date, meal, word) in [
    ('Heute', DateTime(2026, 12, 12, 12), MealType.lunch, 'Mittagessen'),
    ('10. Dez.', DateTime(2026, 12, 10, 8), MealType.breakfast, 'Frühstück'),
  ]) {
    testWidgets('AM9: text size 1.0, 360 wide, "$day" above "$word": one row', (
      tester,
    ) async {
      await _open(tester, _banane(meal: meal, at: date));
      _expectTopRowWhole(tester, [day, word, 'Verschieben', 'Planen']);
      final x = tester.getCenter(closeButton).dy;
      for (final part in [whenText, _move, _plan]) {
        expect(tester.getCenter(part).dy, closeTo(x, 1));
      }
    });
  }

  for (final scale in [1.6, 2.0]) {
    testWidgets('AM9: text size $scale: both buttons together in a second row '
        'at the right end', (tester) async {
      await _open(tester, _banane(meal: MealType.breakfast), scale: scale);
      _expectTopRowWhole(tester, [
        'Heute',
        'Frühstück',
        'Verschieben',
        'Planen',
      ]);
      expect(
        tester.getCenter(closeButton).dy,
        closeTo(tester.getCenter(whenText).dy, 1),
      );
      final move = tester.getRect(_movePill);
      final plan = tester.getRect(_planPill);
      expect(
        move.top,
        greaterThanOrEqualTo(tester.getRect(whenText).bottom - 0.5),
      );
      expect(move.center.dy, closeTo(plan.center.dy, 0.5));
      expect(move.height, closeTo(plan.height, 0.5));
      // Colour stays above and below each word.
      for (final (word, button, pill) in [
        ('Verschieben', _move, move),
        ('Planen', _plan, plan),
      ]) {
        final text = tester.getRect(paragraphOf(word, within: button));
        expect(text.top - pill.top, greaterThanOrEqualTo(4 - 0.01));
        expect(pill.bottom - text.bottom, greaterThanOrEqualTo(4 - 0.01));
      }
      expect(move.right, lessThan(plan.left));
      expect(tester.view.physicalSize.width - plan.right, lessThan(48));
    });
  }

  testWidgets('AM9: a screen reader reads the day and the meal as one text '
      'and "Verschieben" as a button', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, _banane());
    expect(
      tester.getSemantics(whenText),
      matchesSemantics(label: 'Heute\nSnack'),
    );
    expect(
      tester.getSemantics(_move),
      isSemantics(label: 'Verschieben', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
