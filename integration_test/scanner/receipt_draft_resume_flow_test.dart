import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/core/router/home_shell_routes.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/closed_day_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_draft_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/features/scanner/acceptance/draft_harness.dart';
import '../../test/features/scanner/fakes/fake_user_changes_auth.dart';
import '../../test/features/scanner/fakes/in_memory_draft_repository.dart';
import '../../test/features/scanner/fakes/scripted_receipt_ai.dart';
import '../../test/helpers/fake_cook_run_repository.dart';
import '../../test/helpers/fake_prepared_meal_repository.dart';
import '../../test/helpers/fake_prepared_meal_template_repository.dart';
import '../../test/helpers/fake_signed_in_user.dart';
import '../../test/helpers/inventory_item_whole_list_writes.dart';
import '../../test/helpers/kcal_bar_handles.dart';
import '../../test/helpers/memory_app_preferences.dart';

/// A Vorrat without stock.
class _EmptyInventory with InventoryItemWholeListWrites {
  @override
  Stream<List<InventoryItem>> watchAll() => Stream.value(const []);

  @override
  Future<List<InventoryItem>> readAll() async => const [];

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async => true;

  @override
  Future<bool> appendAll(List<InventoryItem> items) async => true;
}

/// The real Vorrat tab of the home shell route, with a draft on the phone.
Widget _app(InMemoryDraftStore drafts, {ScriptedReceiptAi? ai}) {
  final navigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.homeInventory,
    routes: [
      buildHomeShellRoute(),
      GoRoute(
        path: AppRoutes.homeInventoryReceiptReview,
        builder: (context, state) =>
            ReceiptReviewPage(initialReceipt: state.extra! as ScannedReceipt),
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [
      appRouterProvider.overrideWithValue(router),
      navigatorKeyProvider.overrideWithValue(navigatorKey),
      firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth('u1')),
      receiptAiRepositoryProvider.overrideWithValue(ai ?? ScriptedReceiptAi()),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 20)),
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser('u1')),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        FakePreparedMealTemplateRepository(),
      ),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      closedDayRepositoryProvider.overrideWithValue(
        ClosedDayRepository(MemoryAppPreferences(), 'user-1'),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(_EmptyInventory()),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      receiptDraftRepositoryProvider.overrideWithValue(drafts),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(router.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('de'),
      routerConfig: router,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          ReceiptAnalysisBar(child: child ?? const SizedBox.shrink()),
    ),
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the Vorrat tab offers an unfinished receipt; Fortsetzen opens its review',
    (tester) async {
      final drafts = InMemoryDraftStore()
        ..seed(draftOf(receipt: sampleReceipt(draftId: 'd1')));

      await tester.pumpWidget(_app(drafts));
      await tester.pumpAndSettle();

      expect(find.byKey(hintKey), findsOneWidget);
      expect(
        find.textContaining('Beleg von REWE, 08.12. noch nicht fertig'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(resumeKey('d1')));
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptReviewPage), findsOneWidget);
    },
  );

  testWidgets('the Vorrat tab shows no hint without a draft', (tester) async {
    await tester.pumpWidget(_app(InMemoryDraftStore()));
    await tester.pumpAndSettle();

    expect(find.byKey(hintKey), findsNothing);
    expect(find.byKey(countLineKey), findsNothing);
  });

  testWidgets(
    'Erneut analysieren in the Vorrat: a loading circle in the hint, no '
    'dialog, then the bar; Beleg öffnen opens the review',
    (tester) async {
      final ai = ScriptedReceiptAi();
      final drafts = InMemoryDraftStore()..seed(draftOf());

      await tester.pumpWidget(_app(drafts, ai: ai));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(reanalyzeKey('d1')));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byKey(ReceiptDraftRow.loadingKey), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byKey(resumeKey('d1')), findsNothing);

      ai.calls.single.succeed(sampleReceipt(draftId: 'd1'));
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptReviewPage), findsNothing);
      expect(find.byKey(ReceiptAnalysisBar.barKey), findsOneWidget);
      await tester.tap(find.byKey(ReceiptAnalysisBar.primaryActionKey));
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      expect(find.byKey(ReceiptAnalysisBar.barKey), findsNothing);
    },
  );

  testWidgets(
    'a line with an assigned product opens its sheet with the card of that '
    'product, without an exception',
    (tester) async {
      final drafts = InMemoryDraftStore()
        ..seed(draftOf(receipt: sampleReceipt(draftId: 'd1')));
      await tester.pumpWidget(_app(drafts));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(resumeKey('d1')));
      await tester.pumpAndSettle();
      expect(find.byType(ReceiptReviewPage), findsOneWidget);

      // The second line of the sample receipt holds the product "Milch".
      await tester.tap(find.byKey(const Key('receipt_review_item_l2')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('receipt_matched_product_card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('receipt_matched_product_switch_button')),
        findsOneWidget,
      );
      // The product has no nutrition: no bar, and never "0 kcal".
      expect(kcalBarsIn(), findsNothing);
      expect(find.textContaining('kcal'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
