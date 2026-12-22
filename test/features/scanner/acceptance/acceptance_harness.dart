import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/data/off_selection_feedback_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../fakes/fake_receipt_ai_repository.dart';
import '../fakes/fake_user_changes_auth.dart';
import '../fakes/in_memory_draft_repository.dart';

/// Widget key of the scan button the harness puts on its start page.
const startScanKey = Key('acceptance_start_scan');

/// Widget key the review step must give the suggestion of a line.
///
/// Needed from the builder: one tappable widget per line that shows a
/// suggestion, key `receipt_suggestion_<line id>`, containing the product name
/// of the suggested candidate. A line without a suggestion has no such widget.
Key suggestionKey(String lineId) => Key('receipt_suggestion_$lineId');

/// The save button of the review step.
const saveButtonKey = Key('save_receipt_button');

/// The bulk action that criterion B5 removes.
const bulkButtonKey = Key('confirm_all_suggestions_button');

/// One product the fake search server returns, in server order.
typedef ServerHit = ({String code, String name});

/// A line the AI read from the receipt.
typedef AiLine = ({String id, String raw, String? name});

/// In-memory alias store that answers like the real one for an exact line:
/// same store, same normalized line. Aliases the cook saves become own aliases.
/// Keeps the Vorrat providers warm the way `lib/app.dart` does, so that the
/// icons of the Vorrat are known to the pages and to the writer.
class _InventoryWarmup extends ConsumerWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(inventoryItemsProvider)
      ..watch(inventoryItemsControllerProvider);
    return child;
  }
}

class InMemoryAliasRepository implements GlobalFoodReceiptAliasRepository {
  final List<GlobalFoodReceiptAlias> stored = <GlobalFoodReceiptAlias>[];

  /// Every alias written through [appendAll], in order.
  final List<GlobalFoodReceiptAlias> appended = <GlobalFoodReceiptAlias>[];

  /// Seeds an alias as another user (or the cook) saved it earlier.
  void seed({
    required String store,
    required String printedLine,
    required String productId,
    required String productName,
    required bool own,
    int users = 1,
  }) {
    final alias = GlobalFoodReceiptAlias.tryCreate(
      storeName: store,
      receiptName: printedLine,
      globalFoodItem: GlobalFoodItem.create(
        id: productId,
        name: productName,
        now: DateTime(2026, 11),
      ),
      now: DateTime(2026, 11),
    )!;
    stored.add(alias.copyWith(isOwnChoice: own, uniqueUserCount: users));
  }

  @override
  Future<List<GlobalFoodReceiptAlias>> searchCandidates({
    required String normalizedStoreName,
    required String normalizedReceiptName,
    int limit = 5,
  }) async {
    return stored
        .where(
          (a) =>
              a.normalizedStoreName == normalizedStoreName &&
              a.normalizedReceiptName == normalizedReceiptName,
        )
        .toList(growable: false);
  }

  @override
  Future<bool> appendAll(List<GlobalFoodReceiptAlias> aliases) async {
    appended.addAll(aliases);
    for (final alias in aliases) {
      stored
        ..removeWhere((a) => a.id == alias.id)
        ..add(alias.copyWith(isOwnChoice: true));
    }
    return true;
  }
}

/// In-memory catalog: every search returns [catalog], the matcher decides.
class InMemoryCatalogRepository implements GlobalFoodItemRepository {
  /// Items the catalog answers every search with.
  List<GlobalFoodItem> catalog = <GlobalFoodItem>[];

  /// When true, every search throws, like the real catalog without a
  /// connection.
  bool fails = false;

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    if (fails) throw Exception('catalog unreachable');
    return catalog;
  }

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async => true;
}

/// Drives the whole receipt scan, from the AI result to the saved receipt,
/// with fakes only at the outside: the AI, the search server, the feedback
/// endpoint, and the stores behind the repositories.
class AcceptanceHarness {
  new() {
    searchClient = MockClient((request) async {
      searchRequests.add(request.url);
      if (searchFails) {
        throw http.ClientException('search server unreachable', request.url);
      }
      return http.Response(
        jsonEncode(<Object>[
          for (final hit in serverHits)
            <String, Object>{'code': hit.code, 'name': hit.name, 'score': 1},
        ]),
        200,
        headers: const <String, String>{
          'content-type': 'application/json; charset=utf-8',
        },
      );
    });
    feedbackClient = MockClient((request) async {
      feedbackBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
      return http.Response('{}', 200);
    });
  }

  final FakeReceiptAiRepository ai = FakeReceiptAiRepository();
  final InMemoryAliasRepository aliases = InMemoryAliasRepository();
  final InMemoryCatalogRepository catalog = InMemoryCatalogRepository();
  final FakeInventoryItemRepository inventory = FakeInventoryItemRepository(
    const [],
  );

  /// What the search server answers to every search, in server order.
  List<ServerHit> serverHits = <ServerHit>[];

  /// When true, the search server gives no answer (the real repository
  /// throws), like without a connection.
  bool searchFails = false;

  /// Every search request the app sent to the server.
  final List<Uri> searchRequests = <Uri>[];

  /// Overrides that a test adds last, such as the fake icon server of #967.
  /// Set it before [pump].
  List<Override> extraOverrides = const [];

  /// Every selection feedback body the app sent to the server.
  final List<Map<String, dynamic>> feedbackBodies = <Map<String, dynamic>>[];

  late final MockClient searchClient;
  late final MockClient feedbackClient;

  /// Sets what the AI reads next.
  void aiReads({
    required List<AiLine> lines,
    String id = 'receipt-1',
    String store = 'REWE',
  }) {
    ai.nextReceipt = ScannedReceipt(
      id: id,
      storeName: store,
      items: [
        for (final line in lines)
          ReceiptLineItem(
            id: line.id,
            rawName: line.raw,
            productName: line.name,
            totalPrice: 1.29,
          ),
      ],
    );
  }

  Future<void> pump(WidgetTester tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: AppRoutes.homeInventory,
      routes: [
        GoRoute(
          path: AppRoutes.homeInventory,
          builder: (context, state) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                key: startScanKey,
                onPressed: () => unawaited(
                  ref.read(receiptScanFlowCoordinatorProvider).processFilePaths(
                    context,
                    const ['receipt.jpg'],
                  ),
                ),
                child: const Text('scan'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.homeInventoryReceiptReview,
          builder: (context, state) =>
              ReceiptReviewPage(initialReceipt: state.extra! as ScannedReceipt),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appRouterProvider.overrideWithValue(router),
          navigatorKeyProvider.overrideWithValue(navigatorKey),
          firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth('u1')),
          receiptDraftRepositoryProvider.overrideWithValue(
            InMemoryDraftStore(),
          ),
          receiptAiRepositoryProvider.overrideWithValue(ai),
          offProductSearchRepositoryProvider.overrideWithValue(
            HttpOffProductSearchRepository(
              client: searchClient,
              searchUri: Uri.parse('https://search.test/search'),
              deviceLocale: () => const Locale('de', 'DE'),
            ),
          ),
          offSelectionFeedbackRepositoryProvider.overrideWithValue(
            HttpOffSelectionFeedbackRepository(
              client: feedbackClient,
              feedbackUri: Uri.parse('https://search.test/feedback'),
            ),
          ),
          globalFoodReceiptAliasRepositoryProvider.overrideWithValue(aliases),
          globalFoodItemRepositoryProvider.overrideWithValue(catalog),
          inventoryItemRepositoryProvider.overrideWithValue(inventory),
          ...extraOverrides,
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          // The same place and pattern as in lib/app.dart.
          builder: (context, child) => _InventoryWarmup(
            child: ReceiptAnalysisBar(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }

  /// Scans the receipt the AI reads next. The review step does not open by
  /// itself (E18); the bar of E20 offers it, and "Beleg öffnen" opens it.
  Future<void> scan(WidgetTester tester) async {
    await tester.tap(find.byKey(startScanKey));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptReviewPage), findsNothing);
    await tester.tap(find.byKey(ReceiptAnalysisBar.primaryActionKey));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptReviewPage), findsOneWidget);
  }

  /// The review controller of the open review step.
  ReceiptReviewController controller(WidgetTester tester) {
    final element = tester.element(find.byType(ReceiptReviewPage));
    final container = ProviderScope.containerOf(element);
    final page = tester.widget<ReceiptReviewPage>(
      find.byType(ReceiptReviewPage),
    );
    return container.read(
      receiptReviewControllerProvider(page.initialReceipt).notifier,
    );
  }

  /// The reviewed lines as they stand now.
  List<ReceiptLineItem> lines(WidgetTester tester) {
    final element = tester.element(find.byType(ReceiptReviewPage));
    final container = ProviderScope.containerOf(element);
    final page = tester.widget<ReceiptReviewPage>(
      find.byType(ReceiptReviewPage),
    );
    return container
        .read(receiptReviewControllerProvider(page.initialReceipt))
        .receipt
        .items;
  }

  ReceiptLineItem line(WidgetTester tester, String id) =>
      lines(tester).firstWhere((l) => l.id == id);

  /// Whether the cook has a product selected on [item] (pre-filled, accepted
  /// or picked), as opposed to a suggestion that is only shown.
  bool isSelected(ReceiptLineItem item) =>
      item.status == ReceiptItemStatus.confirmed && item.matchedProduct != null;

  /// Names of the candidates of [item], in listed order.
  List<String> candidateNames(ReceiptLineItem item) =>
      item.candidates.map((c) => c.name).toList();

  /// Whether the save button can be tapped.
  bool saveEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(saveButtonKey)).onPressed != null;

  /// Search requests that carry a receipt line (`raw`).
  List<Uri> get receiptLineSearches => searchRequests
      .where((u) => u.queryParameters.containsKey('raw'))
      .toList(growable: false);

  /// Hits with a barcode that the feedback endpoint accepts.
  static ServerHit hit(String name, {int n = 1}) =>
      (code: '40000000000$n$n', name: name);
}
