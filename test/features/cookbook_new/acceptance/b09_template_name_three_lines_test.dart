// B9 (Look) of lib/features/cookbook_new/CRITERIA.md (user 2026-12-19, "Max.
// 3 Zeilen"; phone test 2026-12-19: one long Vorlage name made the whole row
// "Ohne Rezept" very tall): the name of a Vorlage tile wraps over at most 3
// lines; a longer name ends with "…" on the third line. A name that fits 1 to
// 3 lines shows whole, with no "…".
//
// The tile stands at its strip width at a phone width, at text scale 1.0,
// 1.3 and 2.0.
//
// Red for the right reason today: the name has no line limit, so the long
// name shows over every line it needs (more than 3) and is not cut by "…".
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_template_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

const _long =
    'Haferflocken mit Skyr, Blaubeeren, Walnüssen und einem Löffel Honig';

Future<void> _pump(
  WidgetTester tester, {
  required String name,
  required double scale,
}) async {
  tester.view
    ..physicalSize = const Size(360, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final template = savedRecipe(name: name).copyWith(
    totalPortions: 1,
    totalKcal: 480,
    totalProtein: 20,
    totalCarbs: 52,
    totalFat: 18,
  );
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
          body: Align(
            alignment: Alignment.topLeft,
            child: CookbookTemplateTile(
              entry: CookbookEntry(meal: template, inStock: const []),
              onOpen: () {},
              onRemove: () {},
              onPlan: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// How many lines of [paragraph] show.
int _lines(WidgetTester tester, Finder paragraph) {
  final render = tester.renderObject<RenderParagraph>(paragraph);
  final length = render.text.toPlainText().length;
  return render
      .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: length))
      .map((box) => box.top.round())
      .toSet()
      .length;
}

void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('B9: a long Vorlage name ends after 3 lines with "…" at text '
        'scale $scale', (tester) async {
      await _pump(tester, name: _long, scale: scale);

      final name = paragraphOf(_long);
      expect(name, findsOneWidget);
      final render = tester.renderObject<RenderParagraph>(name);
      expect(
        render.didExceedMaxLines,
        isTrue,
        reason: 'the long name is cut by "…" after its last allowed line',
      );
      expect(_lines(tester, name), 3, reason: 'it shows 3 lines, not more');
    });
  }

  for (final name in ['Skyr', 'Skyr mit Honig', 'Haferflocken mit Skyr']) {
    testWidgets('B9: a short Vorlage name "$name" shows whole, no "…" '
        '(text scale 1.0)', (tester) async {
      await _pump(tester, name: name, scale: 1);

      final paragraph = paragraphOf(name);
      expect(paragraph, findsOneWidget);
      expectShownInFull(tester, paragraph);
      expect(_lines(tester, paragraph), lessThanOrEqualTo(3));
    });
  }
}
