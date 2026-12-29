import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_suggestion_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/app_font_test_utils.dart';

void main() {
  setUpAll(loadAppFonts);

  const plain = ProductCandidate(id: 'p1', name: 'Bananen lose');
  const withNutrition = ProductCandidate(
    id: 'p2',
    name: 'Bananen lose',
    brand: 'Chiquita',
    nutrition: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 89,
      per100Protein: 1.1,
      per100Carbs: 20,
      per100Fat: 0.3,
    ),
  );
  const kcalOnly = ProductCandidate(
    id: 'p3',
    name: 'Bananen lose',
    nutrition: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 89,
    ),
  );

  Future<void> pumpTile(
    WidgetTester tester, {
    ProductCandidate suggestion = plain,
    VoidCallback? onAccept,
    double? width,
    double textScale = 1,
  }) {
    return tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
          home: Scaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: width,
                  child: ReceiptItemSuggestionTile(
                    suggestion: suggestion,
                    onAccept: onAccept,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows only the name when the product has no brand', (
    tester,
  ) async {
    await pumpTile(tester, onAccept: () {});

    expect(find.text('Bananen lose'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('line 1 is the product name alone, brand is on line 2', (
    tester,
  ) async {
    await pumpTile(tester, suggestion: withNutrition, onAccept: () {});

    expect(find.text('Bananen lose'), findsOneWidget);
    expect(find.text('Chiquita'), findsOneWidget);
    expect(find.textContaining('Bananen lose ·'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Chiquita')).dy,
      greaterThan(tester.getTopLeft(find.text('Bananen lose')).dy),
    );
  });

  testWidgets('shows kcal and the macro line when all macros are known', (
    tester,
  ) async {
    await pumpTile(tester, suggestion: withNutrition, onAccept: () {});

    expect(find.text('89 kcal'), findsOneWidget);
    expect(find.byType(MacroGrams), findsOneWidget);
  });

  testWidgets('hides kcal and macros without nutrition', (tester) async {
    await pumpTile(tester, onAccept: () {});

    expect(find.textContaining('kcal'), findsNothing);
    expect(find.byType(MacroGrams), findsNothing);
  });

  testWidgets('shows kcal but no macro line when a macro is missing', (
    tester,
  ) async {
    await pumpTile(tester, suggestion: kcalOnly, onAccept: () {});

    expect(find.text('89 kcal'), findsOneWidget);
    expect(find.byType(MacroGrams), findsNothing);
  });

  testWidgets('shows the accept text and no check icon', (tester) async {
    await pumpTile(tester, onAccept: () {});

    expect(find.text('Übernehmen'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('tapping the tile calls onAccept once', (tester) async {
    var accepted = 0;
    await pumpTile(tester, onAccept: () => accepted++);

    await tester.tap(find.text('Bananen lose'));

    expect(accepted, 1);
  });

  testWidgets('tapping the accept text calls onAccept once', (tester) async {
    var accepted = 0;
    await pumpTile(tester, onAccept: () => accepted++);

    await tester.tap(find.text('Übernehmen'));

    expect(accepted, 1);
  });

  testWidgets('describes the action for screen readers', (tester) async {
    await pumpTile(tester, onAccept: () {});

    expect(find.byTooltip('Vorschlag übernehmen'), findsOneWidget);
  });

  testWidgets('is at least 48 logical pixels high', (tester) async {
    await pumpTile(tester, onAccept: () {});

    final size = tester.getSize(find.byType(ReceiptItemSuggestionTile));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('a tap at the lower edge of the tile accepts', (tester) async {
    var accepted = 0;
    await pumpTile(tester, onAccept: () => accepted++);

    final rect = tester.getRect(find.byType(ReceiptItemSuggestionTile));
    await tester.tapAt(Offset(rect.left + 20, rect.bottom - 2));

    expect(accepted, 1);
  });

  group('lines 2 and 3', () {
    ProductCandidate product({
      String? brand,
      String? packageSize,
      double? kcal,
      bool macros = false,
    }) => ProductCandidate(
      id: 'q',
      name: 'Bananen lose',
      brand: brand,
      packageSize: packageSize,
      nutrition: kcal == null
          ? null
          : GlobalFoodNutrition(
              qualityStatus: GlobalFoodNutritionQualityStatus.verified,
              per100Kcal: kcal,
              per100Protein: macros ? 1.1 : null,
              per100Carbs: macros ? 20 : null,
              per100Fat: macros ? 0.3 : null,
            ),
    );

    testWidgets('line 2 joins brand and package size with " · "', (
      tester,
    ) async {
      await pumpTile(
        tester,
        suggestion: product(brand: 'Chiquita', packageSize: '500 g'),
      );

      expect(find.text('Chiquita · 500 g'), findsOneWidget);
    });

    testWidgets('line 2 shows a brand alone', (tester) async {
      await pumpTile(tester, suggestion: product(brand: 'Chiquita'));

      expect(find.text('Chiquita'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
    });

    for (final brand in <String?>[null, '']) {
      testWidgets('line 2 shows a package size alone, brand "$brand"', (
        tester,
      ) async {
        await pumpTile(
          tester,
          suggestion: product(brand: brand, packageSize: '500 g'),
        );

        expect(find.text('500 g'), findsOneWidget);
        expect(find.textContaining('·'), findsNothing);
      });
    }

    testWidgets('line 2 is omitted without brand and package size', (
      tester,
    ) async {
      await pumpTile(tester, suggestion: product(packageSize: '  '));

      // The letter of the picture is a Text too; the lines are the others.
      final lines = find.descendant(
        of: find.byType(ReceiptItemSuggestionTile),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              find
                  .ancestor(
                    of: find.byWidget(widget),
                    matching: find.byType(AppImagePlaceholder),
                  )
                  .evaluate()
                  .isEmpty,
        ),
      );
      // Only the name and the accept text remain.
      expect(lines, findsNWidgets(2));
    });

    for (final size in <String?>[null, '', '   ']) {
      testWidgets('kcal is just "256 kcal", package size "$size"', (
        tester,
      ) async {
        await pumpTile(
          tester,
          suggestion: product(packageSize: size, kcal: 256),
        );

        expect(find.text('256 kcal'), findsOneWidget);
        expect(find.textContaining('·'), findsNothing);
      });
    }

    testWidgets('kcal never carries the package size', (tester) async {
      await pumpTile(
        tester,
        suggestion: product(packageSize: '500 g', kcal: 256, macros: true),
      );

      expect(find.text('256 kcal'), findsOneWidget);
      expect(find.text('500 g'), findsOneWidget);
      expect(find.byType(MacroGrams), findsOneWidget);
    });

    testWidgets('line 3 is omitted without nutrition', (tester) async {
      await pumpTile(tester, suggestion: product(packageSize: '500 g'));

      expect(
        find.descendant(
          of: find.byType(ReceiptItemSuggestionTile),
          matching: find.byType(Wrap),
        ),
        findsNothing,
      );
      expect(find.textContaining('kcal'), findsNothing);
    });

    testWidgets('at 360 dp F, KH and E are all visible in full', (
      tester,
    ) async {
      await pumpTile(
        tester,
        width: 360,
        suggestion: product(packageSize: '500 g', kcal: 256, macros: true),
      );

      final text = _macroText(tester);
      expect(text, matches(RegExp(r'F\s0 · KH\s20 · E\s1')));
      expect(_macroParagraph(tester).didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });

    // A 360 dp phone leaves the tile 296 dp inside the card of its line.
    for (final (scale, below) in [(1.0, false), (1.3, true), (2.0, true)]) {
      testWidgets('B17: on a 360 dp phone at text size $scale nothing is cut, '
          '"Übernehmen" stands ${below ? 'below' : 'beside'} the name', (
        tester,
      ) async {
        await pumpTile(
          tester,
          width: 296,
          textScale: scale,
          suggestion: product(packageSize: '500 g', kcal: 256, macros: true),
        );

        final name = find.text('Bananen lose');
        final accept = find.text('Übernehmen');
        expect(
          tester.renderObject<RenderParagraph>(name).didExceedMaxLines,
          isFalse,
        );
        if (below) {
          expect(
            tester.getTopLeft(accept).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(name).dy),
          );
        } else {
          expect(
            tester.getTopLeft(accept).dx,
            greaterThanOrEqualTo(tester.getTopRight(name).dx),
          );
        }
        expect(_macroParagraph(tester).didExceedMaxLines, isFalse);
        final macros = tester.getRect(find.byType(MacroGrams));
        expect(macros.right, lessThanOrEqualTo(296));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('at a narrow width the macro line shrinks, never ellipsized', (
      tester,
    ) async {
      await pumpTile(
        tester,
        width: 240,
        suggestion: product(packageSize: '500 g', kcal: 256, macros: true),
      );

      expect(_macroParagraph(tester).didExceedMaxLines, isFalse);
      final factsTop = tester.getTopLeft(find.text('256 kcal')).dy;
      final macroTop = tester.getTopLeft(find.byType(MacroGrams)).dy;
      expect(macroTop, greaterThan(factsTop));
      expect(tester.takeException(), isNull);
    });
  });
}

Finder get _macroFinder => find.descendant(
  of: find.byType(MacroGrams),
  matching: find.byType(RichText),
);

String _macroText(WidgetTester tester) =>
    tester.widget<RichText>(_macroFinder.first).text.toPlainText();

RenderParagraph _macroParagraph(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(_macroFinder.first);
