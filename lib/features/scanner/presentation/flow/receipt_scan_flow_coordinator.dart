import 'dart:async';
import 'dart:developer' as developer;

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/document_scanner.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/contracts/receipt_product_resolver.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_camera_supported.dart';
import 'package:yamt/l10n/app_localizations.dart';

part 'receipt_scan_flow_coordinator.g.dart';

const _maxReceiptPages = 10;

/// Signature for camera photo acquisition: the page paths, or null when
/// the user cancels.
typedef ReceiptCameraPicker = Future<List<String>?> Function();

/// Signature for file acquisition (PDF / images).
typedef ReceiptFilesPicker = Future<List<String>> Function();

/// Provider for [ReceiptScanFlowCoordinator].
@riverpod
ReceiptScanFlowCoordinator receiptScanFlowCoordinator(Ref ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return ReceiptScanFlowCoordinator(
    receiptAi: ref.watch(receiptAiRepositoryProvider),
    resolver: ref.watch(receiptProductResolverProvider),
    draftStore: ref.watch(receiptDraftRepositoryProvider),
    currentUid: () => auth.currentUser?.uid,
    now: ref.watch(clockProvider),
    isCameraSupported: ref.watch(receiptCameraSupportedProvider),
  );
}

/// Orchestrates receipt capturing, AI parsing,
/// product pre-resolution, and the review screen flow.
class ReceiptScanFlowCoordinator {
  /// Creates a [ReceiptScanFlowCoordinator].
  new({
    required this._receiptAi,
    required this._resolver,
    required this._draftStore,
    required this._currentUid,
    this._now = DateTime.now,
    this.isCameraSupported = true,
    ReceiptCameraPicker? cameraPicker,
    ReceiptFilesPicker? filesPicker,
  }) : _cameraPicker = cameraPicker ?? _defaultCameraPicker,
       _filesPicker = filesPicker ?? _defaultFilesPicker;

  final ReceiptAiRepository _receiptAi;
  final ReceiptProductResolver _resolver;
  final ReceiptDraftRepository _draftStore;
  final String? Function() _currentUid;
  final DateTime Function() _now;
  final ReceiptCameraPicker _cameraPicker;
  final ReceiptFilesPicker _filesPicker;

  /// Whether the platform can take a photo of a receipt.
  final bool isCameraSupported;

  /// Starts the camera flow to scan a receipt, a long one in several pages.
  ///
  /// The receipt becomes a draft and its analysis runs on its own; the cook
  /// stays where they are and the bar of the analysis tells when it ended.
  /// Returns whether an analysis started.
  Future<bool> startCameraFlow(BuildContext context) async {
    final List<String>? paths;
    try {
      paths = await _cameraPicker();
    } on Object catch (error, stackTrace) {
      developer.log(
        'Receipt camera failed',
        name: 'ReceiptScanFlowCoordinator',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showAppSnackBar(
          AppLocalizations.of(context)!.receiptCameraFailed,
          tone: AppSnackBarTone.error,
        );
      }
      return false;
    }
    if (paths == null || !context.mounted) return false;

    return await _scan(context, paths, showVorrat: false);
  }

  /// Starts the file picker flow for PDF documents or images.
  Future<bool> startFilePickerFlow(BuildContext context) async {
    final paths = await _filesPicker();
    if (paths.isEmpty || !context.mounted) return false;

    return await _scan(context, paths, showVorrat: false);
  }

  /// Starts a receipt that another app shared: the files become a draft, the
  /// app goes to the Vorrat, where the hint shows the draft as being
  /// analysed, and the analysis runs on its own. Returns whether an analysis
  /// started.
  Future<bool> processFilePaths(BuildContext context, List<String> filePaths) =>
      _scan(context, filePaths, showVorrat: true);

  /// Runs the analysis of the draft [draftId] again with its own files.
  /// Returns whether an analysis started.
  Future<bool> reanalyzeDraft(BuildContext context, String draftId) async {
    // The bar that started this may be gone when the draft is loaded.
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context)!.receiptReviewProcessingFailed;
    final analyses = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(receiptAnalysisControllerProvider.notifier);
    final run = analyses.start(draftId);
    ReceiptDraft? draft;
    try {
      draft = await _draftStore.load(draftId);
    } on Object catch (error, stackTrace) {
      developer.log(
        'Receipt draft could not be loaded',
        name: 'ReceiptScanFlowCoordinator',
        error: error,
        stackTrace: stackTrace,
      );
      analyses.forget(draftId);
      messenger.showAppSnackBar(failed, tone: AppSnackBarTone.error);
      return false;
    }
    if (draft == null) {
      analyses.forget(draftId);
      return false;
    }
    _run(analyses, run, draft);
    return true;
  }

  /// Makes a draft of the files and starts its analysis. The page of
  /// [context] is not used after that: the analysis runs without it.
  Future<bool> _scan(
    BuildContext context,
    List<String> filePaths, {
    required bool showVorrat,
  }) async {
    final validPaths = filePaths
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (validPaths.isEmpty) return false;

    final container = ProviderScope.containerOf(context, listen: false);
    final ReceiptDraft draft;
    try {
      final uid = _currentUid();
      if (uid == null) throw StateError('A receipt draft needs a user.');
      draft = await _draftStore.create(
        uid: uid,
        sourcePaths: validPaths,
        takenAt: _now(),
      );
    } on Object catch (error, stackTrace) {
      developer.log(
        'Receipt draft could not be made',
        name: 'ReceiptScanFlowCoordinator',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showAppSnackBar(
          AppLocalizations.of(context)!.receiptReviewProcessingFailed,
          tone: AppSnackBarTone.error,
        );
      }
      return false;
    }
    final analyses = container.read(receiptAnalysisControllerProvider.notifier);
    final run = analyses.start(draft.id);
    if (showVorrat) {
      container.read(appRouterProvider).go(AppRoutes.homeInventory);
    }
    _run(analyses, run, draft);
    return true;
  }

  /// Analyses [draft] without waiting for it. The cook hears of the end in
  /// the bar, unless the cook discarded the draft meanwhile.
  void _run(ReceiptAnalysisController analyses, int run, ReceiptDraft draft) {
    unawaited(
      _analyze(draft).then<void>(
        (receipt) => analyses.end(draft.id, run, receipt),
        onError: (Object error, StackTrace stackTrace) {
          developer.log(
            'Receipt analysis failed',
            name: 'ReceiptScanFlowCoordinator',
            error: error,
            stackTrace: stackTrace,
          );
          analyses.end(draft.id, run, null);
        },
      ),
    );
  }

  Future<ScannedReceipt> _analyze(ReceiptDraft draft) async {
    final run = _draftStore.beginAnalysis(draft.id);
    final parsed = await _receiptAi.parseReceipt(draft.filePaths);
    final resolved = await _preResolveProducts(parsed);
    final receipt = resolved.copyWith(draftId: draft.id);
    try {
      await _draftStore.saveAnalysis(draft.id, run, receipt);
    } on Object catch (error, stackTrace) {
      // The paid result still goes to the review, whose next change writes
      // the draft again.
      developer.log(
        'Receipt draft could not keep the analysis',
        name: 'ReceiptScanFlowCoordinator',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return receipt;
  }

  Future<ScannedReceipt> _preResolveProducts(ScannedReceipt receipt) async {
    final openItems = receipt.items
        .where((item) => item.status == ReceiptItemStatus.unmatched)
        .toList(growable: false);
    if (openItems.isEmpty) return receipt;

    ReceiptBatchResolution resolution;
    try {
      resolution = await _resolver.resolveBatch(
        items: openItems,
        storeName: receipt.storeName,
      );
    } on Object catch (error, stackTrace) {
      developer.log(
        'Receipt line suggestions could not be loaded',
        name: 'ReceiptScanFlowCoordinator',
        error: error,
        stackTrace: stackTrace,
      );
      resolution = (
        candidates: const <String, List<ProductCandidate>>{},
        unavailableItemIds: {for (final item in openItems) item.id},
      );
    }

    final updatedItems = receipt.items
        .map((item) {
          final withCandidates = item.withCandidates(
            resolution.candidates[item.id] ?? const [],
          );
          return withCandidates.copyWith(
            suggestionsUnavailable: resolution.unavailableItemIds.contains(
              item.id,
            ),
          );
        })
        .toList(growable: false);

    return receipt.copyWith(items: updatedItems);
  }

  static Future<List<String>?> _defaultCameraPicker() {
    return scanDocumentPages(maxPages: _maxReceiptPages, allowGallery: true);
  }

  static Future<List<String>> _defaultFilesPicker() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
    );
    return files.map((f) => f.path).whereType<String>().toList(growable: false);
  }
}
