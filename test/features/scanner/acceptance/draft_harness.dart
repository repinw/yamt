// Harness of the receipt draft criteria E1-E21 (#962).
//
// Widget tests run on the in-memory draft repository (real file access never
// completes in their fake-async zone); the plain tests run on the real
// ReceiptDraftRepository over a temp directory. The review page, the hint
// and the gateway are the production ones: the gateway comes from
// receiptStorageGatewayProvider, with only the leaf repositories faked.
// The signed-in account is a FakeUserChangesAuth, because the hint follows
// the auth stream.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/data/off_selection_feedback_repository.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_draft_resume_hint.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_draft_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../fakes/fake_user_changes_auth.dart';
import '../fakes/in_memory_draft_repository.dart';
import '../fakes/scripted_receipt_ai.dart';
import 'acceptance_harness.dart';

// ---------------------------------------------------------------- Keys

/// The single resume hint (exactly one draft).
const hintKey = Key('receipt_draft_hint');

/// The line „N Belege noch nicht fertig“ (two or more drafts).
const countLineKey = Key('receipt_draft_count_line');

/// One draft as the hint or the list shows it (text + actions inside).
Key rowKey(String id) => Key('receipt_draft_row_$id');

/// "Fortsetzen" of a draft.
Key resumeKey(String id) => Key('receipt_draft_resume_$id');

/// "Verwerfen" of a draft.
Key discardKey(String id) => Key('receipt_draft_discard_$id');

/// "Erneut analysieren" of a draft.
Key reanalyzeKey(String id) => Key('receipt_draft_reanalyze_$id');

/// Confirms "Verwerfen" (no partial save).
const discardConfirmKey = Key('receipt_draft_discard_confirm');

/// Cancels the "Verwerfen" question.
const discardCancelKey = Key('receipt_draft_discard_cancel');

/// After a partial save: the saved items stay in the Vorrat. It also
/// confirms the discard.
const keepSavedKey = Key('receipt_draft_keep_saved_items');

/// After a partial save: the saved items are removed. It also confirms the
/// discard.
const removeSavedKey = Key('receipt_draft_remove_saved_items');

/// Shown on the review page after a failed save; tapping it saves again.
const saveRetryKey = Key('receipt_save_retry_button');

/// The old cancel button of the blocking analysis dialog (#962 removes it).
const oldCancelAnalysisKey = Key('receipt_analysis_cancel_button');

/// The floating bottom navigation bar of the home shell stand-in (see
/// [DraftHarness.bottomBar]).
const bottomBarKey = Key('draft_harness_bottom_bar');

// ---------------------------------------------------------------- data

/// A receipt as the AI read it and the cook reviewed it: line l1 has a
/// suggestion only, l2 is pre-filled from the cook's own alias, l3 has no
/// candidates.
ScannedReceipt sampleReceipt({
  String? draftId,
  String id = 'receipt-1',
  String store = 'REWE',
  DateTime? dateTime,
}) {
  const bananen = ProductCandidate(id: 'p-bananen', name: 'Bananen');
  const milch = ProductCandidate(
    id: 'p-milch',
    name: 'Milch',
    source: CandidateSource.aliasExact,
  );
  return ScannedReceipt(
    id: id,
    draftId: draftId,
    storeName: store,
    dateTime: dateTime ?? DateTime(2026, 12, 8),
    items: const [
      ReceiptLineItem(
        id: 'l1',
        rawName: 'Bananen Lose MT',
        totalPrice: 1.99,
        status: ReceiptItemStatus.suggested,
        candidates: [bananen],
      ),
      ReceiptLineItem(
        id: 'l2',
        rawName: 'Milch 1L',
        totalPrice: 1.19,
        status: ReceiptItemStatus.confirmed,
        matchedProduct: milch,
        isPrefilled: true,
        candidates: [milch],
      ),
      ReceiptLineItem(id: 'l3', rawName: 'Hafermilch', totalPrice: 2.49),
    ],
  );
}

/// A ready-made draft for seeding the in-memory store.
ReceiptDraft draftOf({
  String id = 'd1',
  DateTime? takenAt,
  List<String> paths = const ['/draft/a.jpg'],
  ScannedReceipt? receipt,
  Set<String> saved = const {},
  bool unreadable = false,
}) => ReceiptDraft(
  id: id,
  takenAt: takenAt ?? DateTime(2026, 12, 9, 14, 30),
  filePaths: paths,
  receipt: receipt,
  savedLineIds: saved,
  unreadable: unreadable,
);

ReceiptLineItem lineOf(ReceiptDraft draft, String id) =>
    draft.receipt!.items.firstWhere((l) => l.id == id);

/// Keeps [receipt] as the analysis result of [draftId] (a first run).
Future<void> keepAnalysis(
  ReceiptDraftRepository store,
  String draftId,
  ScannedReceipt receipt,
) => store.saveAnalysis(draftId, store.beginAnalysis(draftId), receipt);

/// The drafts of [uid] as the repository lists them now.
Future<List<ReceiptDraft>> draftsOf(ReceiptDraftRepository store, String uid) =>
    store.watch(uid).first;

/// The draft of [uid] from a fresh read; fails if there is not exactly one.
Future<ReceiptDraft> onlyDraft(ReceiptDraftRepository store, String uid) async {
  final drafts = await draftsOf(store, uid);
  expect(drafts, hasLength(1));
  return drafts.single;
}

// ---------------------------------------------------------------- stores

/// A fresh temp directory for a real store; removed after the test.
Future<Directory> tempRoot() async {
  final dir = await Directory.systemTemp.createTemp('yamt_drafts_');
  addTearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });
  return dir;
}

/// Writes a small file with [content] in a fresh temp directory.
Future<String> writePhoto(String name, String content) async {
  final dir = await Directory.systemTemp.createTemp('yamt_photo_');
  addTearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });
  final file = File('${dir.path}/$name');
  await file.writeAsString(content);
  return file.path;
}

/// Waits (real time) until [read] satisfies [done]; returns the last value.
Future<T> eventually<T>(
  Future<T> Function() read,
  bool Function(T value) done,
) async {
  var value = await read();
  for (var i = 0; i < 60 && !done(value); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    value = await read();
  }
  return value;
}

/// Container with the real [store] and a signed-in [uid].
ProviderContainer containerWith({
  required ReceiptDraftRepository store,
  String uid = 'u1',
  List<Override> more = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth(uid)),
      receiptDraftRepositoryProvider.overrideWithValue(store),
      ...more,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

// ---------------------------------------------------------------- widgets

/// Widget harness: the old [AcceptanceHarness] fakes plus a draft store. The
/// start page has the scan buttons and, below them, the resume hint (the top
/// of the Vorrat).
class DraftHarness {
  new({this.uid = 'u1'});

  final String uid;
  late final FakeUserChangesAuth auth = FakeUserChangesAuth(uid);
  final AcceptanceHarness base = AcceptanceHarness();

  /// Leaf repositories that replace the harness's own (for example the
  /// failing ones of a SaveRig); the gateway itself stays the production one.
  InventoryItemRepository? inventoryOverride;
  GlobalFoodItemRepository? catalogOverride;
  GlobalFoodReceiptAliasRepository? aliasOverride;
  final InMemoryDraftStore drafts = InMemoryDraftStore();

  /// What the camera returns (null = cancelled).
  List<String>? cameraResult;

  /// What the file picker returns (empty = cancelled).
  List<String> filesResult = <String>[];

  /// Paths shared from another app.
  List<String> sharedPaths = <String>['shared.jpg'];

  /// The AI that every analysis of this harness waits on until the test ends
  /// it ([scripted]); without it the plain [AcceptanceHarness.ai] answers.
  bool useScriptedAi = false;
  final ScriptedReceiptAi scripted = ScriptedReceiptAi();

  /// The time the coordinator stamps on a new draft.
  DateTime now = DateTime(2026, 12, 9, 14, 30);

  /// Puts the start page into a shell like the home shell: its own nested
  /// navigator under a bottom bar that floats over the content.
  bool bottomBar = false;

  int cameraCalls = 0;
  int filesCalls = 0;

  static const cameraButtonKey = Key('draft_harness_camera');
  static const filesButtonKey = Key('draft_harness_files');
  static const sharedButtonKey = Key('draft_harness_shared');

  /// Opens the second page (a page on top of the Vorrat).
  static const openSecondKey = Key('draft_harness_open_second');

  /// Opens a plain dialog on the Vorrat.
  static const openDialogKey = Key('draft_harness_open_dialog');

  /// Closes that dialog.
  static const closeDialogKey = Key('draft_harness_close_dialog');

  /// The scan buttons of the second page.
  static const secondCameraKey = Key('draft_harness_second_camera');
  static const secondFilesKey = Key('draft_harness_second_files');
  static const secondSharedKey = Key('draft_harness_second_shared');

  /// A text field of the second page, to see that the page stays unchanged.
  static const secondFieldKey = Key('draft_harness_second_field');

  /// Goes back from the second page.
  static const secondBackKey = Key('draft_harness_second_back');

  /// Text of the second page.
  static const secondPageText = 'Zweite Seite';

  /// Text of the harness dialog.
  static const dialogText = 'Harness-Dialog';

  static const _secondPath = '/second';

  /// The draft the camera, file picker or share has made; fails otherwise.
  ReceiptDraft get onlyCurrent {
    final list = drafts.current(uid);
    expect(list, hasLength(1));
    return list.single;
  }

  Future<void> pump(WidgetTester tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: AppRoutes.homeInventory,
      routes: [
        _shellOrNot(
          GoRoute(
            path: AppRoutes.homeInventory,
            builder: (context, state) => Scaffold(
              body: Consumer(
                builder: (context, ref, _) => Column(
                  children: [
                    const ReceiptDraftResumeHint(),
                    ..._scanButtons(
                      ref,
                      context,
                      cameraButtonKey,
                      filesButtonKey,
                      sharedButtonKey,
                    ),
                    TextButton(
                      key: openSecondKey,
                      onPressed: () => context.push(_secondPath),
                      child: const Text('second'),
                    ),
                    TextButton(
                      key: openDialogKey,
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          content: const Text(dialogText),
                          actions: [
                            TextButton(
                              key: closeDialogKey,
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(),
                              child: const Text('close'),
                            ),
                          ],
                        ),
                      ),
                      child: const Text('dialog'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: _secondPath,
          builder: (context, state) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) => Column(
                children: [
                  const Text(secondPageText),
                  const TextField(key: secondFieldKey),
                  ..._scanButtons(
                    ref,
                    context,
                    secondCameraKey,
                    secondFilesKey,
                    secondSharedKey,
                  ),
                  TextButton(
                    key: secondBackKey,
                    onPressed: () => context.pop(),
                    child: const Text('back'),
                  ),
                ],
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
        // A fresh app on every pump, like a start after the app was closed.
        key: UniqueKey(),
        overrides: [
          appRouterProvider.overrideWithValue(router),
          navigatorKeyProvider.overrideWithValue(navigatorKey),
          firebaseAuthProvider.overrideWithValue(auth),
          receiptDraftRepositoryProvider.overrideWithValue(drafts),
          receiptScanFlowCoordinatorProvider.overrideWith((ref) {
            final user = ref.watch(firebaseAuthProvider);
            return ReceiptScanFlowCoordinator(
              receiptAi: ref.watch(receiptAiRepositoryProvider),
              resolver: ref.watch(receiptProductResolverProvider),
              cameraPicker: () async {
                cameraCalls++;
                return cameraResult;
              },
              filesPicker: () async {
                filesCalls++;
                return filesResult;
              },
              draftStore: ref.watch(receiptDraftRepositoryProvider),
              currentUid: () => user.currentUser?.uid,
              now: () => now,
            );
          }),
          receiptAiRepositoryProvider.overrideWithValue(
            useScriptedAi ? scripted : base.ai,
          ),
          offProductSearchRepositoryProvider.overrideWithValue(
            HttpOffProductSearchRepository(
              client: base.searchClient,
              searchUri: Uri.parse('https://search.test/search'),
              deviceLocale: () => const Locale('de', 'DE'),
            ),
          ),
          offSelectionFeedbackRepositoryProvider.overrideWithValue(
            HttpOffSelectionFeedbackRepository(
              client: base.feedbackClient,
              feedbackUri: Uri.parse('https://search.test/feedback'),
            ),
          ),
          globalFoodReceiptAliasRepositoryProvider.overrideWithValue(
            aliasOverride ?? base.aliases,
          ),
          globalFoodItemRepositoryProvider.overrideWithValue(
            catalogOverride ?? base.catalog,
          ),
          inventoryItemRepositoryProvider.overrideWithValue(
            inventoryOverride ?? base.inventory,
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          // The same place and pattern as in lib/app.dart.
          builder: (context, child) =>
              ReceiptAnalysisBar(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
    await settle(tester);
  }

  List<Widget> _scanButtons(
    WidgetRef ref,
    BuildContext context,
    Key cameraKey,
    Key filesKey,
    Key sharedKey,
  ) => [
    TextButton(
      key: cameraKey,
      onPressed: () => unawaited(
        ref.read(receiptScanFlowCoordinatorProvider).startCameraFlow(context),
      ),
      child: const Text('camera'),
    ),
    TextButton(
      key: filesKey,
      onPressed: () => unawaited(
        ref
            .read(receiptScanFlowCoordinatorProvider)
            .startFilePickerFlow(context),
      ),
      child: const Text('files'),
    ),
    TextButton(
      key: sharedKey,
      onPressed: () => unawaited(
        ref
            .read(receiptScanFlowCoordinatorProvider)
            .processFilePaths(context, sharedPaths),
      ),
      child: const Text('shared'),
    ),
  ];

  RouteBase _shellOrNot(GoRoute start) {
    if (!bottomBar) return start;
    return ShellRoute(
      builder: (context, state, child) => Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            child,
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: 80,
                child: AbsorbPointer(
                  child: Material(key: bottomBarKey, color: Colors.black12),
                ),
              ),
            ),
          ],
        ),
      ),
      routes: [start],
    );
  }

  /// Lets a snack bar run out, so it no longer covers the hint.
  Future<void> letSnackBarGo(WidgetTester tester) async {
    // The snack bar starts its timeout after it has slid in.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 5));
    }
    await settle(tester);
  }

  /// Lets the frames run until the app is idle, or for two seconds when a
  /// loading circle keeps it busy (E19: it spins as long as an analysis
  /// runs, so `pumpAndSettle` never ends).
  Future<void> settle(WidgetTester tester) async {
    try {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 2),
      );
      // ignore: avoid_catching_errors, pumpAndSettle reports its timeout as a FlutterError.
    } on FlutterError {
      // The frames never stopped: a loading circle is spinning.
    }
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await settle(tester);
    await tester.tap(find.byKey(key));
    await settle(tester);
  }

  // ------------------------------------------------------ the bar (E20)

  /// The bar of E20.
  Finder get bar => find.byKey(ReceiptAnalysisBar.barKey);

  /// [text] inside the bar.
  Finder barText(String text) =>
      find.descendant(of: bar, matching: find.text(text));

  /// The bar says the analysis is done, with "Beleg öffnen" and "Später".
  void expectDoneBar() {
    expect(bar, findsOneWidget);
    expect(barText('Analyse ist fertig'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ReceiptAnalysisBar.primaryActionKey),
        matching: find.text('Beleg öffnen'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(ReceiptAnalysisBar.laterKey),
        matching: find.text('Später'),
      ),
      findsOneWidget,
    );
  }

  /// The bar says the analysis failed, with "Erneut analysieren" and
  /// "Später".
  void expectFailedBar() {
    expect(bar, findsOneWidget);
    expect(barText('Analyse fehlgeschlagen'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ReceiptAnalysisBar.primaryActionKey),
        matching: find.text('Erneut analysieren'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(ReceiptAnalysisBar.laterKey),
        matching: find.text('Später'),
      ),
      findsOneWidget,
    );
  }

  /// "Beleg öffnen" (or "Erneut analysieren") of the bar.
  Future<void> tapBarPrimary(WidgetTester tester) =>
      tapKey(tester, ReceiptAnalysisBar.primaryActionKey);

  /// "Später" of the bar.
  Future<void> tapBarLater(WidgetTester tester) =>
      tapKey(tester, ReceiptAnalysisBar.laterKey);

  /// Taps "Beleg öffnen" and expects the review step.
  Future<void> openFromBar(WidgetTester tester) async {
    await tapBarPrimary(tester);
    expect(find.byType(ReceiptReviewPage), findsOneWidget);
  }

  /// The loading circle inside the hint or the line "N Belege ...".
  Finder get hintLoading => find.byKey(ReceiptDraftResumeHint.loadingKey);

  /// Every loading circle of an entry (single hint or list).
  Finder get anyRowLoading => find.byKey(ReceiptDraftRow.loadingKey);

  /// The loading circle of the entry of draft [id].
  Finder rowLoading(String id) => find.descendant(
    of: find.byKey(rowKey(id)),
    matching: find.byKey(ReceiptDraftRow.loadingKey),
  );

  /// No dialog of any kind covers the app (E18).
  void expectNoBlockingDialog() {
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(oldCancelAnalysisKey), findsNothing);
    expect(find.text('Beleg wird analysiert…'), findsNothing);
  }

  /// Ends the first running call of the scripted AI with [receipt].
  void aiSucceeds(ScannedReceipt receipt, {int call = 0}) =>
      scripted.calls[call].succeed(receipt);

  /// Ends the call [call] of the scripted AI with an error.
  void aiFails({int call = 0}) => scripted.calls[call].fail();

  /// Whether the text [text] shows inside the row of draft [id].
  Finder textInRow(String id, String text) => find.descendant(
    of: find.byKey(rowKey(id)),
    matching: find.textContaining(text),
  );

  /// Taps "Verwerfen" of [id] and answers every question the app asks:
  /// [keepSaved] decides the partial-save question when there is one.
  /// Returns whether the app asked something at all.
  Future<bool> discardAndConfirm(
    WidgetTester tester,
    String id, {
    bool keepSaved = true,
  }) async {
    await tapKey(tester, discardKey(id));
    var asked = false;
    for (var i = 0; i < 3; i++) {
      final choice = find.byKey(keepSaved ? keepSavedKey : removeSavedKey);
      final confirm = find.byKey(discardConfirmKey);
      if (choice.evaluate().isNotEmpty) {
        asked = true;
        await tapKey(tester, keepSaved ? keepSavedKey : removeSavedKey);
      } else if (confirm.evaluate().isNotEmpty) {
        asked = true;
        await tapKey(tester, discardConfirmKey);
      }
    }
    return asked;
  }
}

/// Utf8 text of a file.
String readText(String path) => File(path).readAsStringSync();
