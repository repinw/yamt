// B7 (Look) and B8 (Look) of lib/features/cookbook_new/CRITERIA.md (user
// 2026-12-17, "A: ganz zeigen"):
// - B7: a recipe card shows the whole name of the recipe, with no "...", and
//   the macro line under it and under a Vorlage card wraps only between its
//   groups. Since 2026-12-24 recipe names show whole on the rows of the list
//   and on the cards of the row (B27); the Vorlage name is cut after 3 lines
//   (B30, see b30_vorlagen_row_test.dart).
// - B8: a card in "Läuft" shows the whole name, its line "du · seit 24. Nov."
//   is cut by no "...", and its date never splits across two lines.
//
// The widgets stand as they do in the Kochbuch: the recipe row, the recipe
// card, the Vorlage card, at a phone width and at text scale 1.0, 1.3 and
// 2.0. No test asserts that a name fits one line.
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
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart'
    show CookbookRun;
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_running_section.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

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
  // Real glyph widths: with the test font every word of the name is wider
  // than its card, and the name would show broken at syllables.
  setUpAll(loadRealFonts);

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('B7: a recipe row shows the whole name at text scale $scale', (
      tester,
    ) async {
      final app = await CookbookAcceptance.open(
        recipes: [savedRecipe(name: _name)],
      );
      app.extraOverrides = [
        ...app.extraOverrides,
        clockProvider.overrideWithValue(() => acceptanceNow),
      ];
      app.appBuilder = (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      );
      await app.start(tester);

      expectShownInFull(tester, paragraphOf(_name));
    });

    testWidgets('B7: a recipe card in the row shows the whole name at text '
        'scale $scale', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('r', _name, kcal: 480)],
      );
      app.listOptions(textScale: scale);
      await app.seedLastCooks(tester, [
        lastCookOf('r', cookedAt: DateTime.utc(2026, 12, 22), kcal: 480),
      ]);
      await app.start(tester);
      tester.view.physicalSize = const Size(360, 3000);
      await tester.pump();

      expectShownInFull(
        tester,
        paragraphOf(_name, within: find.byKey(ListKeys.card('r'))),
      );
    });

    testWidgets('B7: the macro line of a Vorlage card wraps only between '
        'groups at text scale $scale', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listVorlage('v', 'Porridge')],
      );
      app.listOptions(textScale: scale);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.templates);
      tester.view.physicalSize = const Size(360, 3000);
      await tester.pump();

      final line = find.descendant(
        of: find.byKey(ListKeys.card('v')),
        matching: find.descendant(
          of: find.byType(AppMacroLine),
          matching: find.byType(RichText),
        ),
      );
      final words = plainWords(
        tester.widget<RichText>(line).text.toPlainText(),
      );
      expect(macroGroups(words), hasLength(greaterThanOrEqualTo(3)));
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
