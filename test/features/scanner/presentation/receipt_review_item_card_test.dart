import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_review_item_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/kcal_bar_handles.dart';

Future<void> pumpCard(
  WidgetTester tester,
  ReceiptLineItem item, {
  VoidCallback? onConfirmSuggestion,
}) {
  return tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReceiptReviewItemCard(
            item: item,
            currencyCode: 'EUR',
            onTap: () {},
            onConfirmSuggestion: onConfirmSuggestion,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('ReceiptReviewItemCard', () {
    const matchedProduct = ProductCandidate(
      id: 'p1',
      name: 'Vollmilch 3.8%',
      brand: 'Ja!',
    );

    testWidgets(
      'renders confirmed item with product name and rawName subtitle',
      (tester) async {
        const item = ReceiptLineItem(
          id: 'i1',
          rawName: 'JA! VOLLM. 1L',
          totalPrice: 1.49,
          status: ReceiptItemStatus.confirmed,
          matchedProduct: matchedProduct,
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: const Locale('de'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: ReceiptReviewItemCard(
                  item: item,
                  currencyCode: 'EUR',
                  onTap: () {},
                ),
              ),
            ),
          ),
        );

        expect(find.text('Vollmilch 3.8%'), findsOneWidget);
        expect(find.text('Bon: JA! VOLLM. 1L'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
        expect(find.text('1x'), findsOneWidget);
      },
    );

    testWidgets('shows the suggestion as a tile that accepts on tap', (
      tester,
    ) async {
      const item = ReceiptLineItem(
        id: 'i2',
        rawName: 'BIO BANANEN',
        totalPrice: 2.29,
        status: ReceiptItemStatus.suggested,
        candidates: [
          ProductCandidate(id: 'p2', name: 'Bio Bananen 1kg'),
          ProductCandidate(id: 'p3', name: 'Bananenchips'),
        ],
      );

      var confirmed = 0;
      await pumpCard(tester, item, onConfirmSuggestion: () => confirmed++);

      final tile = find.byKey(const Key('receipt_suggestion_i2'));
      expect(tile, findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.text('Bio Bananen 1kg')),
        findsOneWidget,
      );
      expect(find.text('Bananenchips'), findsNothing);
      expect(find.byKey(const Key('confirm_item_i2')), findsNothing);

      await tester.tap(tile);
      expect(confirmed, 1);
    });

    testWidgets('shows no suggestion tile once a product is selected', (
      tester,
    ) async {
      const item = ReceiptLineItem(
        id: 'i6',
        rawName: 'BIO BANANEN',
        totalPrice: 2.29,
        status: ReceiptItemStatus.confirmed,
        matchedProduct: ProductCandidate(id: 'p2', name: 'Bio Bananen 1kg'),
        candidates: [ProductCandidate(id: 'p2', name: 'Bio Bananen 1kg')],
      );

      await pumpCard(tester, item);

      expect(find.byKey(const Key('receipt_suggestion_i6')), findsNothing);
    });

    testWidgets('shows no suggestion tile for open lines without candidates', (
      tester,
    ) async {
      const item = ReceiptLineItem(id: 'i7', rawName: 'XYZ', totalPrice: 1);

      await pumpCard(tester, item);

      expect(find.byKey(const Key('receipt_suggestion_i7')), findsNothing);
    });

    testWidgets('renders discount tag when discount is present', (
      tester,
    ) async {
      const item = ReceiptLineItem(
        id: 'i3',
        rawName: 'GOUDA',
        totalPrice: 2.49,
        discount: 0.50,
        status: ReceiptItemStatus.confirmed,
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ReceiptReviewItemCard(
                item: item,
                currencyCode: 'EUR',
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('-0.50 €'), findsOneWidget);
    });

    testWidgets('renders Pfand badge when isDeposit is true', (tester) async {
      const item = ReceiptLineItem(
        id: 'i4',
        rawName: 'EINWEGPFAND 0,25',
        totalPrice: 0.25,
        isDeposit: true,
        status: ReceiptItemStatus.confirmed,
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ReceiptReviewItemCard(
                item: item,
                currencyCode: 'EUR',
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Pfand'), findsOneWidget);
    });

    testWidgets('renders macro overview string when product has nutrition', (
      tester,
    ) async {
      const item = ReceiptLineItem(
        id: 'i5',
        rawName: 'BIO HAFERDRINK',
        totalPrice: 1.39,
        status: ReceiptItemStatus.confirmed,
        matchedProduct: ProductCandidate(
          id: 'p5',
          name: 'Haferdrink',
          packageSize: '1 l',
          nutrition: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 46,
            per100Protein: 0.8,
            per100Carbs: 6.8,
            per100Fat: 1.4,
          ),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ReceiptReviewItemCard(
                item: item,
                currencyCode: 'EUR',
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Nährwerte je 100 g/ml'), findsOneWidget);
      expect(find.text('Packung: 1 l'), findsOneWidget);
      expect(find.text('46 kcal'), findsOneWidget);
      expect(find.text('Fett'), findsOneWidget);
      expect(find.text('1.4 g'), findsOneWidget);
      expect(find.text('KH'), findsOneWidget);
      expect(find.text('6.8 g'), findsOneWidget);
      expect(find.text('Eiweiß'), findsOneWidget);
      expect(find.text('0.8 g'), findsOneWidget);

      final fatX = tester.getTopLeft(find.text('Fett')).dx;
      final carbsX = tester.getTopLeft(find.text('KH')).dx;
      final proteinX = tester.getTopLeft(find.text('Eiweiß')).dx;
      expect(fatX, lessThan(carbsX));
      expect(carbsX, lessThan(proteinX));
    });

    testWidgets('names what the matched product lacks', (tester) async {
      const item = ReceiptLineItem(
        id: 'i9',
        rawName: 'EIER 10ST',
        totalPrice: 2.99,
        status: ReceiptItemStatus.confirmed,
        packageWeight: '10 Stück',
        matchedProduct: ProductCandidate(
          id: 'p9',
          name: 'Eier',
          nutrition: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 137,
            per100Fat: 9.3,
            per100SaturatedFat: 2.7,
            per100Carbs: 0.7,
            per100Sugar: 0.7,
            per100Protein: 12.6,
          ),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ReceiptReviewItemCard(
                item: item,
                currencyCode: 'EUR',
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('receipt_item_missing_values_i9')),
        findsOneWidget,
      );
      expect(find.text('Noch offen: Salz'), findsOneWidget);
    });
  });

  group('the comparison bar', () {
    ProductCandidate product(double? kcal, {String size = '500 g'}) =>
        ProductCandidate(
          id: 'skyr',
          name: 'Skyr Natur',
          packageSize: size,
          nutrition: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: kcal,
            per100Fat: 0.2,
            per100Carbs: 4,
            per100Protein: 11,
          ),
        );

    for (final (what, candidate, bar) in [
      ('a food', product(62), ['62 kcal', 'je 100 g']),
      ('a drink', product(21, size: '1 l'), ['21 kcal', 'je 100 ml']),
      ('a product without kcal', product(null), <String>[]),
    ]) {
      testWidgets('B16: the picture of a line with $what: $bar, and no kcal '
          'beside the macros', (tester) async {
        await pumpCard(
          tester,
          ReceiptLineItem(
            id: 'i1',
            rawName: 'ARLA SKYR NATUR',
            totalPrice: 1.49,
            status: ReceiptItemStatus.confirmed,
            matchedProduct: candidate,
          ),
        );

        expect(kcalBarLines(tester, find.byType(ReceiptReviewItemCard)), bar);
        expect(
          find.textContaining('kcal', findRichText: true),
          findsNWidgets(bar.isEmpty ? 0 : 1),
        );
      });
    }

    testWidgets('B17: a suggestion shows its comparison bar and no kcal text', (
      tester,
    ) async {
      await pumpCard(
        tester,
        ReceiptLineItem(
          id: 'i2',
          rawName: 'ARLA SKYR NATUR',
          totalPrice: 1.49,
          status: ReceiptItemStatus.suggested,
          candidates: [product(62)],
        ),
        onConfirmSuggestion: () {},
      );

      final tile = find.byKey(const Key('receipt_suggestion_i2'));
      expect(kcalBarLines(tester, tile), ['62 kcal', 'je 100 g']);
      expect(find.textContaining('kcal', findRichText: true), findsOneWidget);
    });
  });
}
