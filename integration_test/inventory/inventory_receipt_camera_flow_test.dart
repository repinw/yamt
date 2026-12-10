import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/home/presentation/widgets/inventory_add_actions.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_camera_supported.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/scanner/fakes/fake_receipt_ai_repository.dart';
import '../../test/features/scanner/fakes/fake_receipt_product_resolver.dart';
import '../../test/features/scanner/fakes/fake_receipt_storage_gateway.dart';
import '../../test/features/scanner/fakes/fake_user_changes_auth.dart';
import '../../test/features/scanner/fakes/in_memory_draft_repository.dart';
import '../../test/helpers/sheet_launcher.dart';

Widget _buildHarness({
  required FakeReceiptAiRepository fakeReceiptAi,
  void Function(FakeReceiptProductResolver resolver)? setUpResolver,
}) {
  final routeObserver = RouteObserver<ModalRoute<void>>();
  final navigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: navigatorKey,
    observers: [routeObserver],
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const Scaffold(
          body: Center(child: SheetLauncher(actions: inventoryAddActions)),
        ),
      ),
      GoRoute(
        path: AppRoutes.homeInventoryReceiptReview,
        builder: (context, state) {
          final args = state.extra! as ScannedReceipt;
          return ReceiptReviewPage(initialReceipt: args);
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  final fakeResolver = FakeReceiptProductResolver();
  setUpResolver?.call(fakeResolver);
  final fakeGateway = FakeReceiptStorageGateway();
  final drafts = InMemoryDraftStore();

  final container = ProviderContainer(
    overrides: [
      appRouterProvider.overrideWithValue(router),
      navigatorKeyProvider.overrideWithValue(navigatorKey),
      firebaseAuthProvider.overrideWithValue(
        FakeUserChangesAuth('integration-user'),
      ),
      receiptDraftRepositoryProvider.overrideWithValue(drafts),
      appRouteObserverProvider.overrideWithValue(routeObserver),
      receiptCameraSupportedProvider.overrideWithValue(true),
      receiptAiRepositoryProvider.overrideWithValue(fakeReceiptAi),
      receiptProductResolverProvider.overrideWithValue(fakeResolver),
      receiptStorageGatewayProvider.overrideWithValue(fakeGateway),
      receiptScanFlowCoordinatorProvider.overrideWith(
        (ref) => ReceiptScanFlowCoordinator(
          receiptAi: fakeReceiptAi,
          resolver: fakeResolver,
          cameraPicker: () async => ['/tmp/camera_photo.jpg'],
          draftStore: drafts,
          currentUid: () => 'integration-user',
        ),
      ),
    ],
  );
  addTearDown(container.dispose);

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('en'),
      routerConfig: router,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          ReceiptAnalysisBar(child: child ?? const SizedBox.shrink()),
    ),
  );
}

/// The analysis ended: the bar offers the review, and "Beleg öffnen" opens
/// it (the review step never opens by itself).
Future<void> _openReviewFromBar(WidgetTester tester) async {
  expect(find.byType(ReceiptReviewPage), findsNothing);
  expect(find.byKey(ReceiptAnalysisBar.barKey), findsOneWidget);
  await tester.tap(find.byKey(ReceiptAnalysisBar.primaryActionKey));
  await _pumpVisibleStep(tester, observeFor: const Duration(seconds: 1));
}

Future<void> _pumpVisibleStep(
  WidgetTester tester, {
  Duration observeFor = const Duration(milliseconds: 600),
}) async {
  await tester.pump();
  await Future<void>.delayed(observeFor);
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('camera receipt flow from the add actions opens review page', (
    tester,
  ) async {
    final fakeReceiptAi = FakeReceiptAiRepository()
      ..nextReceipt = const ScannedReceipt(
        id: 'camera-receipt-1',
        storeName: 'Store',
        items: [
          ReceiptLineItem(id: 'item-milk', rawName: 'Milk', totalPrice: 1.29),
        ],
      );

    await tester.pumpWidget(_buildHarness(fakeReceiptAi: fakeReceiptAi));
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(SheetLauncher.buttonKey));
    await _pumpVisibleStep(tester, observeFor: const Duration(seconds: 1));
    await tester.tap(find.byKey(InventoryAddActionKeys.receiptPhoto));
    await _pumpVisibleStep(tester, observeFor: const Duration(seconds: 1));

    await _openReviewFromBar(tester);

    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
  });

  testWidgets('a suggestion stays open until its tile is tapped', (
    tester,
  ) async {
    final fakeReceiptAi = FakeReceiptAiRepository()
      ..nextReceipt = const ScannedReceipt(
        id: 'camera-receipt-2',
        storeName: 'Store',
        items: [
          ReceiptLineItem(id: 'item-banana', rawName: 'Banana', totalPrice: 1),
        ],
      );

    await tester.pumpWidget(
      _buildHarness(
        fakeReceiptAi: fakeReceiptAi,
        setUpResolver: (resolver) => resolver.registerCandidatesForText(
          'Banana',
          const [ProductCandidate(id: 'p-banana', name: 'Organic bananas')],
        ),
      ),
    );
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(SheetLauncher.buttonKey));
    await _pumpVisibleStep(tester, observeFor: const Duration(seconds: 1));
    await tester.tap(find.byKey(InventoryAddActionKeys.receiptPhoto));
    await _pumpVisibleStep(tester, observeFor: const Duration(seconds: 1));

    await _openReviewFromBar(tester);

    final suggestion = find.byKey(const Key('receipt_suggestion_item-banana'));
    expect(suggestion, findsOneWidget);
    expect(
      find.byKey(const Key('confirm_all_suggestions_button')),
      findsNothing,
    );
    FilledButton save() => tester.widget<FilledButton>(
      find.byKey(const Key('save_receipt_button')),
    );
    expect(save().onPressed, isNull);

    await tester.tap(suggestion);
    await _pumpVisibleStep(tester);

    expect(
      find.byKey(const Key('receipt_suggestion_item-banana')),
      findsNothing,
    );
    expect(save().onPressed, isNotNull);
  });

  testWidgets('the analysis blocks nothing; the bar reports its end', (
    tester,
  ) async {
    final analysis = Completer<void>();
    final fakeReceiptAi = FakeReceiptAiRepository()..gate = analysis.future;

    await tester.pumpWidget(_buildHarness(fakeReceiptAi: fakeReceiptAi));
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(SheetLauncher.buttonKey));
    await _pumpVisibleStep(tester, observeFor: const Duration(seconds: 1));
    await tester.tap(find.byKey(InventoryAddActionKeys.receiptPhoto));
    await _pumpVisibleStep(tester);

    expect(find.byType(Dialog), findsNothing);
    expect(
      find.byKey(const Key('receipt_analysis_cancel_button')),
      findsNothing,
    );
    expect(find.byKey(SheetLauncher.buttonKey), findsOneWidget);

    analysis.complete();
    await _pumpVisibleStep(tester, observeFor: const Duration(seconds: 1));

    expect(find.byType(ReceiptReviewPage), findsNothing);
    expect(find.byKey(ReceiptAnalysisBar.barKey), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byKey(SheetLauncher.buttonKey), findsOneWidget);
  });
}
