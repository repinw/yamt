import 'dart:async';
import 'dart:developer' as developer;

import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/document_scanner.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/contracts/receipt_product_resolver.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_camera_supported.dart';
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
  return ReceiptScanFlowCoordinator(
    receiptAi: ref.watch(receiptAiRepositoryProvider),
    resolver: ref.watch(receiptProductResolverProvider),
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
    this.isCameraSupported = true,
    ReceiptCameraPicker? cameraPicker,
    ReceiptFilesPicker? filesPicker,
    ReceiptReviewLauncher? reviewLauncher,
  }) : _cameraPicker = cameraPicker ?? _defaultCameraPicker,
       _filesPicker = filesPicker ?? _defaultFilesPicker,
       _reviewLauncher = reviewLauncher ?? _defaultReviewLauncher;

  final ReceiptAiRepository _receiptAi;
  final ReceiptProductResolver _resolver;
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
  /// Returns `true` if a receipt was successfully reviewed and saved.
  Future<bool> processFilePaths(
    BuildContext context,
    List<String> filePaths,
  ) async {
    final validPaths = filePaths
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (validPaths.isEmpty) return false;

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
        builder: (dialogContext) => Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.receiptReviewAnalyzing),
                  const SizedBox(height: 8),
                  TextButton(
                    key: const Key('receipt_analysis_cancel_button'),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(
                      MaterialLocalizations.of(dialogContext).cancelButtonLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ).whenComplete(() {
        if (dialogOpen) canceled.complete(null);
        dialogOpen = false;
      }),
    );

    // The AI request cannot be stopped; after a cancel its result or error
    // is dropped.
    final analysis = _analyze(validPaths);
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

  Future<ScannedReceipt> _analyze(List<String> paths) async {
    return await _preResolveProducts(await _receiptAi.parseReceipt(paths));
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
        .map((item) {
          final candidates =
              candidateMap[item.id] ?? const <ProductCandidate>[];
          if (candidates.isEmpty) return item;

          // Only the cook's own earlier choice fills a line; any other
          // first candidate is only a suggestion.
          final best = candidates.first;
          final isOwnChoice = best.source == CandidateSource.aliasExact;
          return item.copyWith(
            matchedProduct: isOwnChoice ? best : null,
            isPrefilled: isOwnChoice,
            candidates: candidates,
            status: isOwnChoice
                ? ReceiptItemStatus.confirmed
                : ReceiptItemStatus.suggested,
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
