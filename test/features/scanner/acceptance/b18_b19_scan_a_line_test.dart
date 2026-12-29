// B18, B19: the barcode button of an open line; and K96, K97 of
// product_search_hub for the search it opens.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_top_row_layout.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_text.dart';
import 'package:yamt/features/product_search_hub/data/food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/product_ai_search_page.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_review_item_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_mobile_scanner_platform.dart';
import '../../product_search_hub/acceptance/acceptance_harness.dart';
import '../../product_search_hub/acceptance/k51_code_support.dart';
import '../../product_search_hub/acceptance/round2_harness.dart';
import '../../product_search_hub/acceptance/search_hub_scenario.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';
import '../../product_search_hub/support/scan_under_field.dart';
import 'scan_line_harness.dart';

Finder _button(String id) => find.byKey(Key('receipt_item_scan_$id'));

Finder _strip(String text) => find.descendant(
  of: find.byKey(const Key('product_search_receipt_line')),
  matching: find.textContaining(text),
);

final OffProductSearchResult _oats = codeHit(
  'Haferflocken zart',
  brand: 'Kölln',
  nutrition: fullLabel(372),
);

void main() {
  late FakeMobileScannerPlatform phone;

  Future<ScanLineApp> open(
    WidgetTester tester, {
    List<OffProductSearchResult> hits = const [],
    List<ReceiptLineItem> lines = const [oatsLine, skyrLine],
  }) async {
    phone = FakeMobileScannerPlatform.install();
    return await openReceiptLines(
      tester,
      lines,
      off: CodeSource(hits: hits),
      overrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates('Haferbrei'),
        ),
      ],
    );
  }

  Future<void> scanLine(WidgetTester tester, String id) async {
    await tester.tap(_button(id));
    await settleCamera(tester);
  }

  void expectUntouched(ScanLineApp app) {
    final line = app.line('oats');
    expect(line.rawName, 'KOELLN HAFERFL.');
    expect((line.quantity, line.totalPrice), (2, 3.58));
    expect(line.isOpen, isTrue);
    expect(line.matchedProduct, isNull);
  }

  testWidgets('B18: the barcode button stands on lines without a product and '
      'on suggestions, not on finished or ignored lines', (tester) async {
    await open(
      tester,
      lines: const [oatsLine, goudaLine, milkLine, depositLine],
    );
    expect(_button('oats'), findsOneWidget);
    expect(_button('gouda'), findsOneWidget);
    expect(_button('milk'), findsNothing);
    expect(_button('deposit'), findsNothing);
    expect(
      tester.getSize(_button('oats')).shortestSide,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('B18, K97: the button opens the search with the camera, an '
      'empty field and the line; a scanned hit goes to this line only, after '
      'a tap; then the next line scans', (tester) async {
    final app = await open(tester, hits: [_oats]);
    await scanLine(tester, 'oats');
    expect(phone.isRunning, isTrue);
    expect(fieldText(tester), isEmpty);
    for (final text in ['KOELLN HAFERFL.', '2x', '3,58']) {
      expect(_strip(text), findsOneWidget);
    }

    await scanUnderField(tester, scannedCode);
    expect(app.line('oats').matchedProduct, isNull, reason: 'no tap yet');
    await tester.tap(searchRows);
    await settleCamera(tester);

    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    expect(phone.isRunning, isFalse, reason: 'the next line does not open');
    final line = app.line('oats');
    expect(line.matchedProduct!.name, 'Haferflocken zart');
    expect(line.matchedProduct!.barcode, scannedCode);
    expect((line.quantity, line.totalPrice), (2, 3.58));
    expect(app.line('skyr').matchedProduct, isNull);
    expect(_button('oats'), findsNothing);

    await scanLine(tester, 'skyr');
    expect(phone.isRunning, isTrue);
    expect(_strip('ARLA SKYR NATUR'), findsOneWidget);
  });

  testWidgets('B18: the barcode button in the sheet of the line opens the '
      'same search', (tester) async {
    await open(tester);
    await openLineSheet(tester, 'oats');
    await tester.tap(find.byTooltip('Barcode scannen').last);
    await settleCamera(tester);
    expect(phone.isRunning, isTrue);
    expect(fieldText(tester), isEmpty);
  });

  for (final scans in [true, false]) {
    testWidgets('B19: ${scans ? 'an unknown code' : 'nothing scanned'}, then '
        'back: the line is as before', (tester) async {
      final app = await open(tester);
      await scanLine(tester, 'oats');
      if (scans) await scanUnderField(tester, scannedCode);
      await tester.binding.handlePopRoute();
      await settleCamera(tester);
      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      expect(phone.isRunning, isFalse);
      expectUntouched(app);
    });
  }

  testWidgets('B19: no network while I scan: the search says so, not '
      '"unknown"; back: the line is as before', (tester) async {
    phone = FakeMobileScannerPlatform.install();
    final app = await openReceiptLines(tester, const [
      oatsLine,
    ], off: FakeOffProductSearchRepository(fails: true, barcodeFails: true));
    await scanLine(tester, 'oats');
    await scanUnderField(tester, scannedCode);
    expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
    expect(find.text('Produktsuche fehlgeschlagen.'), findsOneWidget);
    expect(searchRows, findsNothing);
    await tester.binding.handlePopRoute();
    await settleCamera(tester);
    expectUntouched(app);
  });

  testWidgets('B19: an unknown code, "Selbst eintragen", saved: my product '
      'with the code; quantity and price as before', (tester) async {
    final app = await open(tester);
    await scanLine(tester, 'oats');
    await scanUnderField(tester, scannedCode);
    await enterOwnFood(
      tester,
      'Meine Flocken',
      brand: 'Kölln',
      keepsBarcode: true,
    );

    final line = app.line('oats');
    expect(line.matchedProduct?.name, 'Meine Flocken');
    expect(line.matchedProduct?.barcode, scannedCode);
    expect((line.quantity, line.totalPrice), (2, 3.58));
  });

  for (final typed in [scannedCode, 'Kölln Haferflocken']) {
    testWidgets('K96, K97: "$typed" in the field, "Mit KI schätzen": the AI '
        'gets the printed name; its page says "Übernehmen" and gives the '
        'food to the line', (tester) async {
      final app = await open(tester);
      await scanLine(tester, 'oats');
      await typeSearch(tester, typed);
      await tester.tap(find.byKey(aiActionKey));
      await settleCamera(tester);
      expect(
        find.descendant(
          of: find.byKey(ManualProductAiSearchPage.descriptionKey),
          matching: find.text('KOELLN HAFERFL.'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
      await settleCamera(tester);
      expect(find.textContaining('Vorrat'), findsNothing);
      expect(find.byType(EatWhenMenu), findsNothing, reason: 'no meal');
      await tester.tap(find.textContaining('Übernehmen'));
      await settleCamera(tester);
      expect(app.line('oats').matchedProduct?.name, 'Haferbrei');
      expect(
        (app.line('oats').quantity, app.line('oats').totalPrice),
        (2, 3.58),
      );
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('K97: text size $scale on 360 dp: the AI page of a line leaves '
        'no gap where the day and meal stand on other pages', (tester) async {
      await open(tester);
      await scanLine(tester, 'oats');
      await tester.tap(find.byKey(aiActionKey));
      await settleCamera(tester);
      await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
      await settleCamera(tester);
      tester.view.physicalSize = const Size(360 * 3, 900 * 3);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await settleCamera(tester);

      final topRow = find.byType(EatTopRowLayout);
      final close = find.descendant(
        of: topRow,
        matching: find.byType(IconButton),
      );
      expect(find.byType(EatWhenText), findsNothing);
      expect(find.byType(EatWhenMenu), findsNothing);
      expect(
        tester.getSize(topRow).height,
        tester.getSize(close).height,
        reason: 'the row is only as high as its close button',
      );
      expect(tester.takeException(), isNull);
    });
  }

  group('B18 (Look)', () {
    setUpAll(loadAppFonts);
    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('B18: text size 2.0 on 360 dp, $name: the card of the line '
          'with its button does not overflow', (tester) async {
        tester.view.physicalSize = const Size(360, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 900),
                textScaler: TextScaler.linear(2),
              ),
              child: Scaffold(
                body: ReceiptReviewItemCard(
                  item: oatsLine,
                  currencyCode: 'EUR',
                  pictureWidth: 38,
                  onTap: () {},
                  onScan: () {},
                ),
              ),
            ),
          ),
        );
        expect(tester.getRect(_button('oats')).right, lessThanOrEqualTo(360));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
