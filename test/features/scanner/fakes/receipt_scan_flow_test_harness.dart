import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'fake_receipt_ai_repository.dart';
import 'fake_receipt_product_resolver.dart';
import 'fake_receipt_storage_gateway.dart';
import 'fake_user_changes_auth.dart';
import 'in_memory_draft_repository.dart';

/// Harness of the coordinator tests. The coordinator comes from
/// [receiptScanFlowCoordinatorProvider], so the bar of #962 (E20) and the
/// coordinator share the app's state, as in production. The review step
/// opens only through the bar; [openReview] taps it.
class ReceiptScanFlowTestHarness {
  final FakeReceiptAiRepository fakeReceiptAi = FakeReceiptAiRepository();
  final FakeReceiptProductResolver fakeResolver = FakeReceiptProductResolver();
  final FakeReceiptStorageGateway fakeGateway = FakeReceiptStorageGateway();

  /// The draft store of the signed-in account `u1`.
  final InMemoryDraftStore drafts = InMemoryDraftStore();

  /// What the camera returns; set before [pump].
  ReceiptCameraPicker? cameraPicker;

  /// What the file picker returns; set before [pump].
  ReceiptFilesPicker? filesPicker;

  /// The coordinator the app uses; [pump] puts it behind
  /// [receiptScanFlowCoordinatorProvider].
  ReceiptScanFlowCoordinator createCoordinator({
    bool isCameraSupported = true,
  }) {
    return ReceiptScanFlowCoordinator(
      receiptAi: fakeReceiptAi,
      resolver: fakeResolver,
      draftStore: drafts,
      currentUid: () => 'u1',
      isCameraSupported: isCameraSupported,
      cameraPicker: cameraPicker,
      filesPicker: filesPicker,
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required Widget Function(BuildContext context, WidgetRef ref) builder,
  }) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: AppRoutes.root,
      routes: [
        GoRoute(
          path: AppRoutes.root,
          builder: (context, state) => Scaffold(
            body: Consumer(builder: (context, ref, _) => builder(context, ref)),
          ),
        ),
        GoRoute(
          path: AppRoutes.homeInventory,
          builder: (context, state) => Scaffold(
            body: Consumer(builder: (context, ref, _) => builder(context, ref)),
          ),
        ),
        GoRoute(
          path: AppRoutes.homeInventoryReceiptReview,
          builder: (context, state) {
            final receipt = state.extra! as ScannedReceipt;
            return ReceiptReviewPage(initialReceipt: receipt);
          },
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
          receiptDraftRepositoryProvider.overrideWithValue(drafts),
          receiptAiRepositoryProvider.overrideWithValue(fakeReceiptAi),
          receiptProductResolverProvider.overrideWithValue(fakeResolver),
          receiptStorageGatewayProvider.overrideWithValue(fakeGateway),
          receiptScanFlowCoordinatorProvider.overrideWith(
            (ref) => createCoordinator(),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) =>
              ReceiptAnalysisBar(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }

  /// Taps "Beleg öffnen" of the bar and expects the review step.
  Future<ScannedReceipt> openReview(WidgetTester tester) async {
    expect(find.byKey(ReceiptAnalysisBar.barKey), findsOneWidget);
    await tester.tap(find.byKey(ReceiptAnalysisBar.primaryActionKey));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    return tester
        .widget<ReceiptReviewPage>(find.byType(ReceiptReviewPage))
        .initialReceipt;
  }
}
