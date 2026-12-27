// B8 and B50 (Look) of lib/features/cookbook_new/CRITERIA.md (2026-12-24,
// "Süßkartoffelaufla/uf"): a word of a meal's name that is wider than its
// line breaks at a syllable with a hyphen, in "Läuft", in the recipe row and
// in the head of the recipe page. Words that fit stay whole, and a screen
// reader reads the plain name.
//
// Red for the right reason today: the paragraph breaks such a word between
// two letters, without a hyphen.
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_recipe_row.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_running_section.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';
import 'recipe_page_harness.dart' show openRecipePage, pageOriginal;

const _name = 'Süßkartoffelauflauf mit Chili';

final Map<String, Widget Function()> _places = {
  'the card in "Läuft"': () => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: CookbookRunningSection(
      runs: [
        CookbookRun(
          run: CookRun.fromJson({
            ...buildCookRun(startedAt: DateTime(2026, 11, 24, 9)).toJson(),
            'name': _name,
          }),
          startedByMe: true,
          nextTimer: null,
        ),
      ],
      openMeals: const [],
      onContinueMeal: (_) {},
    ),
  ),
  'the recipe row': () => CookbookRecipeRow(
    recipe: CookbookRecipe(meal: savedRecipe(name: _name)),
    horizontalPadding: AppSpacing.xl,
    pictureWidth: 68,
    onOpen: () {},
    onRemove: () {},
    onPlan: () {},
    onToggleFavorite: () {},
  ),
};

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
        home: Scaffold(body: SingleChildScrollView(child: body)),
      ),
    ),
  );
  await tester.pump();
}

// The name as it is shown: with a hyphen and a new line where a word breaks.
Finder get _shownName => paragraphWhere(
  (words) => words.replaceAll('-\n', '').replaceAll('\n', ' ') == _name,
  description: 'the name of the meal, also broken at syllables',
);

/// Fails if a line of [paragraph] ends inside a word without a hyphen.
void _expectWordsBreakWithHyphen(WidgetTester tester, Finder paragraph) {
  final render = tester.renderObject<RenderParagraph>(paragraph);
  final text = render.text.toPlainText();
  double top(int index) => render
      .getBoxesForSelection(
        TextSelection(baseOffset: index, extentOffset: index + 1),
      )
      .first
      .top;
  const breaks = [' ', '\n', '-'];
  for (var i = 1; i < text.length; i++) {
    if (breaks.contains(text[i - 1]) || text[i] == ' ' || text[i] == '\n') {
      continue;
    }
    expect(
      top(i),
      top(i - 1),
      reason: 'a word breaks without a hyphen before "${text.substring(i)}"',
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: place, value: build) in _places.entries) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('B8: $place breaks a long word only with a hyphen, at text '
          'scale $scale', (tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, build(), scale: scale);

        expectShownInFull(tester, _shownName);
        _expectWordsBreakWithHyphen(tester, _shownName);
        expect(
          find.bySemanticsLabel(RegExp(_name)),
          findsAtLeastNWidgets(1),
          reason: 'a screen reader reads the plain name',
        );
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('B8: the head of the recipe page breaks a long word of the '
        'name only with a hyphen, at text scale $scale', (tester) async {
      final semantics = tester.ensureSemantics();
      await openRecipePage(
        tester,
        recipes: [pageOriginal().copyWith(name: _name)],
        width: 320,
        textScale: scale,
      );

      expectShownInFull(tester, _shownName);
      _expectWordsBreakWithHyphen(tester, _shownName);
      expect(
        find.bySemanticsLabel(RegExp(_name)),
        findsAtLeastNWidgets(1),
        reason: 'a screen reader reads the plain name',
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('B50: beside the button the long word breaks with a hyphen', (
    tester,
  ) async {
    await _pump(tester, _places['the card in "Läuft"']!(), scale: 1);

    final shown = tester.widget<RichText>(_shownName).text.toPlainText();
    expect(shown, contains('-\n'));
    expect(shown, endsWith('Chili'));
  });

  testWidgets('B8: a name whose words fit keeps its plain text', (
    tester,
  ) async {
    await _pump(tester, _places['the recipe row']!(), scale: 1);

    expect(find.text(_name), findsOneWidget);
  });
}
