// B7 (Look) and B8 (Look) of lib/features/cookbook_new/CRITERIA.md (user
// 2026-12-17, "A: ganz zeigen"):
// - B7: a recipe card and a Vorlage tile show the whole name of the recipe,
//   with no "...", and their macro line wraps only between its groups.
// - B8: a card in "Läuft" shows the whole name, its line "du · seit 24. Nov."
//   is cut by no "...", and its date never splits across two lines.
//
// The widgets stand as they do in the Kochbuch: the recipe grid in two
// columns and the Vorlage tile at its strip width, at a phone width and at
// text scale 1.0, 1.3 and 2.0. No test asserts that a name fits one line.
//
// Red for the right reason today: the names have maxLines 1 or 2 with an
// ellipsis (didExceedMaxLines), the "seit" line has maxLines 1, and the macro
// line breaks inside its groups.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_recipe_grid.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_running_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_template_tile.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

const _name = 'Spaghetti Bolognese mit frischen Tomaten und Parmesan';

Future<void> _pump(
  WidgetTester tester,
  Widget body, {
  required double scale,
}) async {
  tester.view
    ..physicalSize = const Size(360, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [clockProvider.overrideWithValue(() => acceptanceNow)],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: body,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpTemplate(WidgetTester tester, {required double scale}) {
  final template = savedRecipe(name: _name).copyWith(
    totalPortions: 1,
    totalKcal: 480,
    totalProtein: 20,
    totalCarbs: 52,
    totalFat: 18,
  );
  return _pump(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: CookbookTemplateTile(
        entry: CookbookEntry(meal: template, inStock: const []),
        onOpen: () {},
        onRemove: () {},
        onPlan: () {},
      ),
    ),
    scale: scale,
  );
}

Future<void> _pumpRun(WidgetTester tester, {required double scale}) {
  final run = CookRun.fromJson({
    ...buildCookRun(startedAt: DateTime(2026, 11, 24, 9)).toJson(),
    'name': _name,
  });
  return _pump(
    tester,
    CookbookRunningSection(
      runs: [CookbookRun(run: run, startedByMe: true, nextTimer: null)],
      openMeals: const [],
      onContinueMeal: (_) {},
    ),
    scale: scale,
  );
}

// The line "du · seit 24. Nov." of the card.
Finder get _since => paragraphWhere(
  (words) => words.contains('seit '),
  description: 'the line "du · seit <date>"',
);

void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('B7: a recipe card shows the whole name at text scale $scale', (
      tester,
    ) async {
      await _pump(
        tester,
        CookbookRecipeGrid(
          recipes: [
            CookbookEntry(
              meal: savedRecipe(name: _name),
              inStock: const [],
            ),
          ],
          onAdd: () {},
          onOpen: (_) {},
          onRemove: (_) {},
          onPlan: (_) {},
        ),
        scale: scale,
      );

      expectShownInFull(tester, paragraphOf(_name));
    });

    testWidgets('B7: a Vorlage tile shows the whole name at text scale '
        '$scale', (tester) async {
      await _pumpTemplate(tester, scale: scale);

      expectShownInFull(tester, paragraphOf(_name));
    });

    testWidgets('B7: the macro line of a Vorlage tile wraps only between '
        'groups at text scale $scale', (tester) async {
      await _pumpTemplate(tester, scale: scale);

      final line = find.descendant(
        of: find.byType(AppMacroLine),
        matching: find.byType(RichText),
      );
      final words = plainWords(
        tester.widget<RichText>(line).text.toPlainText(),
      );
      expect(macroGroups(words), hasLength(4));
      final checked = expectPartsOnOneLine(tester, line, macroGroups(words));
      expect(checked, greaterThan(0), reason: 'a group fits and was checked');
    });

    testWidgets('B8: a card in "Läuft" shows the whole name at text scale '
        '$scale', (tester) async {
      await _pumpRun(tester, scale: scale);

      expectShownInFull(tester, paragraphOf(_name));
    });

    testWidgets('B8: the line "seit <date>" is not cut at text scale $scale', (
      tester,
    ) async {
      await _pumpRun(tester, scale: scale);

      expectShownInFull(tester, _since);
    });

    testWidgets('B8: the date of the line "seit <date>" never splits at text '
        'scale $scale', (tester) async {
      await _pumpRun(tester, scale: scale);

      final words = plainWords(
        tester.widget<RichText>(_since).text.toPlainText(),
      );
      final checked = expectPartsOnOneLine(tester, _since, [
        words.substring(words.indexOf('seit ') + 'seit '.length),
      ]);
      // From text scale 1.3 the card leaves the line 75 px or less (16 px at
      // 2.0), so the date does not fit it even on a line of its own and there
      // is nothing to keep whole.
      if (scale < 1.3) {
        expect(checked, 1, reason: 'the date fits the line and was checked');
      }
    });
  }
}
