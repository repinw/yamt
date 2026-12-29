// Harness of B18, B19 and of K96, K97 for a receipt line: the real "Beleg
// prüfen" page and the real search over it, with only the data faked. The
// camera is `FakeMobileScannerPlatform`.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_barcode_sources.dart';
import '../../../helpers/fake_voice_search_service.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';
import '../../product_search_hub/support/fake_search_vorrat.dart';
import '../fakes/fake_receipt_product_resolver.dart';
import '../fakes/fake_receipt_storage_gateway.dart';
import '../fakes/in_memory_draft_repository.dart';

/// The line of the criteria: 2x "KOELLN HAFERFL.", 3,58 €, read by the AI as
/// "Kölln Haferflocken".
const oatsLine = ReceiptLineItem(
  id: 'oats',
  rawName: 'KOELLN HAFERFL.',
  productName: 'Kölln Haferflocken',
  quantity: 2,
  totalPrice: 3.58,
);

/// A second line without a product.
const skyrLine = ReceiptLineItem(
  id: 'skyr',
  rawName: 'ARLA SKYR NATUR',
  totalPrice: 1.99,
);

/// A line with only a suggestion.
const goudaLine = ReceiptLineItem(
  id: 'gouda',
  rawName: 'GOUDA JUNG',
  totalPrice: 2.49,
  status: ReceiptItemStatus.suggested,
  candidates: [ProductCandidate(id: 'g1', name: 'Gouda jung')],
);

/// A line that has its product.
const milkLine = ReceiptLineItem(
  id: 'milk',
  rawName: 'VOLLM 1L',
  totalPrice: 1.19,
  status: ReceiptItemStatus.confirmed,
  matchedProduct: ProductCandidate(id: 'm1', name: 'Vollmilch'),
);

/// An ignored line.
const depositLine = ReceiptLineItem(
  id: 'deposit',
  rawName: 'PFAND',
  totalPrice: 0.25,
  isDeposit: true,
  status: ReceiptItemStatus.ignored,
);

/// "Beleg prüfen" with a receipt over a search with faked sources.
class ScanLineApp {
  new _(this._tester, this._receipt);

  final WidgetTester _tester;
  final ScannedReceipt _receipt;

  /// The line [id] as the review holds it now.
  ReceiptLineItem line(String id) =>
      ProviderScope.containerOf(
            _tester.element(
              find.byType(ReceiptReviewPage, skipOffstage: false),
            ),
            listen: false,
          )
          .read(receiptReviewControllerProvider(_receipt))
          .receipt
          .items
          .singleWhere((item) => item.id == id);
}

/// Lets pages, sheets and the search settle; the search waits for its delay.
Future<void> settleLine(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Opens the sheet of the line [id].
Future<void> openLineSheet(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(Key('receipt_review_item_$id')));
  await settleLine(tester);
}

/// Opens "Beleg prüfen" with [items] in German on a 411 dp phone.
Future<ScanLineApp> openReceiptLines(
  WidgetTester tester,
  List<ReceiptLineItem> items, {
  required OffProductSearchRepository off,
  List<Override> overrides = const [],
}) async {
  final receipt = ScannedReceipt(
    id: 'receipt-350',
    storeName: 'REWE',
    items: items,
  );
  tester.view.physicalSize = const Size(411 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.textInput,
    (_) async => null,
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => ReceiptReviewPage(initialReceipt: receipt),
      ),
      GoRoute(
        path: AppRoutes.homeProductSearchHub,
        builder: (_, state) => ProductSearchHubPage(
          args: state.extra! as ProductSearchHubRouteArgs,
        ),
      ),
      GoRoute(
        path: AppRoutes.productSearchChildFlow,
        redirect: redirectInvalidManualProductSearchRoute,
        pageBuilder: buildManualProductSearchRoutePage,
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
        deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
        authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        globalFoodItemRepositoryProvider.overrideWithValue(
          FakeGlobalFoodItemRepository(),
        ),
        globalBarcodeCandidateRepositoryProvider.overrideWithValue(
          FakeGlobalBarcodeCandidateRepository(),
        ),
        offProductSearchRepositoryProvider.overrideWithValue(off),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeSearchVorrat(const []),
        ),
        receiptDraftRepositoryProvider.overrideWithValue(InMemoryDraftStore()),
        receiptProductResolverProvider.overrideWithValue(
          FakeReceiptProductResolver(),
        ),
        receiptStorageGatewayProvider.overrideWithValue(
          FakeReceiptStorageGateway(),
        ),
        ...overrides,
      ],
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await settleLine(tester);
  return ScanLineApp._(tester, receipt);
}
