import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_matched_product_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/item_icon_finders.dart';

Future<void> _pumpCard(
  WidgetTester tester,
  ProductCandidate? product, {
  VoidCallback? onClear,
  VoidCallback? onSearch,
}) => tester.pumpWidget(
  ProviderScope(
    child: MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ReceiptItemMatchedProductCard(
          product: product,
          onClearProduct: onClear ?? () {},
          onSearchProduct: onSearch ?? () {},
        ),
      ),
    ),
  ),
);

void main() {
  group('ReceiptItemMatchedProductCard', () {
    testWidgets('renders unmatched placeholder when product is null', (
      tester,
    ) async {
      var searched = false;
      await _pumpCard(tester, null, onSearch: () => searched = true);

      expect(find.text('Kein Produkt zugewiesen'), findsOneWidget);
      expect(find.text('Produkt suchen'), findsOneWidget);

      await tester.tap(find.text('Produkt suchen'));
      expect(searched, isTrue);
    });

    testWidgets('renders matched product info and macro chips', (tester) async {
      var switchTapped = false;
      var clearTapped = false;

      const product = ProductCandidate(
        id: 'p1',
        name: 'Bio Haferdrink',
        brand: 'REWE Bio',
        barcode: '4388844093814',
        packageSize: '1 l',
        nutrition: GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.verified,
          per100Kcal: 46,
          per100Protein: 0.8,
          per100Carbs: 6.8,
          per100Fat: 1.4,
        ),
      );

      await _pumpCard(
        tester,
        product,
        onClear: () => clearTapped = true,
        onSearch: () => switchTapped = true,
      );

      expect(find.text('Bio Haferdrink'), findsOneWidget);
      expect(find.text('REWE Bio · 4388844093814'), findsOneWidget);
      expect(find.text('Produkt wechseln'), findsOneWidget);
      expect(find.text('Nährwerte je 100 g/ml'), findsOneWidget);
      expect(find.text('Packung: 1 l'), findsOneWidget);
      expect(find.text('46 kcal'), findsOneWidget);
      expect(find.text('Fett'), findsOneWidget);
      expect(find.text('1.4 g'), findsOneWidget);
      expect(find.text('KH'), findsOneWidget);
      expect(find.text('6.8 g'), findsOneWidget);
      expect(find.text('Eiweiß'), findsOneWidget);
      expect(find.text('0.8 g'), findsOneWidget);

      await tester.tap(find.text('Produkt wechseln'));
      expect(switchTapped, isTrue);

      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(clearTapped, isTrue);
    });

    testWidgets('I3: a plain food shows the icon of the list, not the green '
        'box', (tester) async {
      await _pumpCard(
        tester,
        const ProductCandidate(
          id: 'p-apfel',
          name: 'Apfel',
          source: CandidateSource.plainFood,
          iconName: 'apfel',
        ),
      );

      // The drawings load asynchronously.
      await tester.pumpAndSettle();

      expect(iconOnScreen('apfel'), findsOneWidget);
      expect(find.byIcon(Icons.inventory_2_outlined), findsNothing);
    });

    testWidgets('I3: a product without a picture and without a known icon '
        'shows its letter, not the green box', (tester) async {
      await _pumpCard(
        tester,
        const ProductCandidate(id: 'p1', name: 'Milchreis'),
      );

      expect(
        letterIn(find.byType(ReceiptItemMatchedProductCard), 'M'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.inventory_2_outlined), findsNothing);
    });

    testWidgets('I3: a product with a picture keeps its picture', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        const ProductCandidate(
          id: 'p1',
          name: 'Bio Haferdrink',
          imageUrl: 'https://example.com/hafer.jpg',
        ),
      );

      expect(find.byType(AppCachedNetworkImage), findsOneWidget);
      expect(find.byIcon(Icons.inventory_2_outlined), findsNothing);
      expect(
        anyIconIn(find.byType(ReceiptItemMatchedProductCard)),
        findsNothing,
      );
    });

    testWidgets('I3: without a product the question mark stays', (
      tester,
    ) async {
      await _pumpCard(tester, null);

      expect(find.byIcon(Icons.help_outline), findsOneWidget);
    });
  });
}
