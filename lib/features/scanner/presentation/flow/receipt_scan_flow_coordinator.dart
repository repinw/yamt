import 'dart:async';
import 'dart:developer' as developer;

import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/document_scanner.dart';
import 'package:yamt/core/provider/clock_provider.dart';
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
import 'package:yamt/features/scanner/presentation/flow/receipt_camera_supported.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_progress_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

part 'receipt_scan_flow_coordinator.g.dart';

const _maxReceiptPages = 10;

/// Signature for camera photo acquisition: the page paths, or null when
/// the user cancels.
typedef ReceiptCameraPicker = Future<List<String>?> Function();

/// Signature for file acquisition (PDF / images).
typedef ReceiptFilesPicker = Future<List<String>> Function();

/// Signature for opening the receipt review screen.
typedef ReceiptReviewLauncher = Future<bool?> Function(
  BuildContext context,
  ScannedReceipt receipt,
);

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
    ReceiptReviewLauncher? reviewLauncher,
  }) : _cameraPicker = cameraPicker ?? _defaultCameraPicker,
       _filesPicker = filesPicker ?? _defaultFilesPicker,
       _reviewLauncher = reviewLauncher ?? _defaultReviewLauncher;

  final ReceiptAiRepository _receiptAi;
  final ReceiptProductResolver _resolver;
  final ReceiptDraftRepository _draftStore;
  final String? Function() _currentUid;
  final DateTime Function() _now;
  final ReceiptCameraPicker _cameraPicker;
  final ReceiptFilesPicker _filesPicker;
  final ReceiptReviewLauncher _reviewLauncher;

  /// Whether the platform can take a photo of a receipt.
  final bool isCameraSupported;

  /// Starts the camera flow to scan a receipt, a long one in several pages.
  ///
  /// Returns `true` if a receipt was successfully scanned and saved.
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

    return await processFilePaths(context, paths);
  }

  /// Starts the file picker flow for PDF documents or images.
  ///
  /// Returns `true` if a receipt was successfully scanned and saved.
  Future<bool> startFilePickerFlow(BuildContext context) async {
    final paths = await _filesPicker();
    if (paths.isEmpty || !context.mounted) return false;

    return await processFilePaths(context, paths);
  }

  /// Processes pre-selected file paths (e.g. from shared intent or picker).
  ///
  /// The files become a draft before the analysis starts. Returns `true` if
  /// a receipt was successfully reviewed and saved.
  Future<bool> processFilePaths(
    BuildContext context,
    List<String> filePaths,
  ) async {
    final validPaths = filePaths
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (validPaths.isEmpty) return false;

    return await _runAnalysis(context, () async {
      final uid = _currentUid();
      if (uid == null) throw StateError('A receipt draft needs a user.');
      final draft = await _draftStore.create(
        uid: uid,
        sourcePaths: validPaths,
        takenAt: _now(),
      );
      return await _analyze(draft);
    });
  }

  /// Runs the analysis of the draft [draftId] again with its own files.
  /// Returns `true` if a receipt was successfully reviewed and saved.
  Future<bool> reanalyzeDraft(BuildContext context, String draftId) async {
    final draft = await _draftStore.load(draftId);
    if (draft == null || !context.mounted) return false;

    return await _runAnalysis(context, () => _analyze(draft));
  }

  Future<bool> _runAnalysis(
    BuildContext context,
    Future<ScannedReceipt> Function() analyze,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context, rootNavigator: true);
    // Set to false before the flow closes the dialog itself; a close while
    // it is still true comes from the user (cancel button or back).
    var dialogOpen = true;
    final canceled = Completer<ScannedReceipt?>();

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => ReceiptAnalysisProgressDialog(
          onCancel: () => Navigator.of(dialogContext).pop(),
        ),
      ).whenComplete(() {
        if (dialogOpen) canceled.complete(null);
        dialogOpen = false;
      }),
    );

    // The AI request cannot be stopped; after a cancel its result or error
    // is dropped. The draft keeps the result.
    final analysis = analyze();
    unawaited(
      analysis.then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          if (!canceled.isCompleted) return;
          developer.log(
            'Receipt analysis failed after cancel',
            name: 'ReceiptScanFlowCoordinator',
            error: error,
            stackTrace: stackTrace,
          );
        },
      ),
    );
    try {
      final enriched = await Future.any([analysis, canceled.future]);
      if (enriched == null) return false;

      if (dialogOpen && navigator.mounted) {
        dialogOpen = false;
        navigator.pop();
      }

      if (!context.mounted) return false;

      final saved = await _reviewLauncher(context, enriched);

      return saved ?? false;
    } on Object catch (error, stackTrace) {
      developer.log(
        'Receipt processing failed',
        name: 'ReceiptScanFlowCoordinator',
        error: error,
        stackTrace: stackTrace,
      );
      if (dialogOpen && navigator.mounted) {
        dialogOpen = false;
        navigator.pop();
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showAppSnackBar(
          l10n.receiptReviewProcessingFailed,
          tone: AppSnackBarTone.error,
        );
      }
      return false;
    }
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

    Map<String, List<ProductCandidate>> candidateMap;
    try {
      candidateMap = await _resolver.resolveBatch(
        items: openItems,
        storeName: receipt.storeName,
      );
    } on Object {
      candidateMap = const <String, List<ProductCandidate>>{};
    }

    final updatedItems = receipt.items
        .map((item) => item.withCandidates(candidateMap[item.id] ?? const []))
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

  static Future<bool?> _defaultReviewLauncher(
    BuildContext context,
    ScannedReceipt receipt,
  ) {
    return context.push<bool>(
      AppRoutes.homeInventoryReceiptReview,
      extra: receipt,
    );
  }
}
