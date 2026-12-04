import 'dart:developer' show log;

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

// The scan goes through the plugin's channel here because its public
// CunningDocumentScanner.scanDocuments folds an empty result into null, the
// same as a cancel, and so loses #764. The test compares this call with the
// package's own: a plugin upgrade that renames the method or its arguments
// fails a test instead of silently opening the camera.
const _scannerChannel = MethodChannel('cunning_document_scanner');

/// Takes up to [maxPages] photos with the native document scanner, which
/// finds the edges, crops, and straightens each page. Returns the paths of
/// the pages, or null when the user cancels.
///
/// A scan that ends without a cancel but also without a page takes the
/// camera photo, so a lost scan never looks like a cancel.
///
/// When the scanner reports a failure ([CunningDocumentScannerException]),
/// for example on a device without it, a plain camera photo from
/// [fallbackPicker] stands in for it. A denied camera permission throws the
/// scanner's exception. Any other error, such as a plugin method that does
/// not exist, is thrown as it is, so a broken plugin never looks like a
/// working camera.
///
/// With [allowGallery], the scanner also offers a photo from the gallery to
/// crop: a button in the Android scanner, a camera or gallery choice first on
/// iOS. The plugin ships the iOS labels.
Future<List<String>?> scanDocumentPages({
  required int maxPages,
  bool allowGallery = false,
  ImagePicker? fallbackPicker,
}) async {
  // The scanner keeps its pages in app storage, not the cache. The pages of
  // the last scan are read by the time the next scan starts.
  try {
    await CunningDocumentScanner.cleanCache();
  } on Object catch (error, stackTrace) {
    log(
      'Cleaning the old scans failed.',
      name: 'DocumentScanner',
      error: error,
      stackTrace: stackTrace,
    );
  }
  final List<String>? pages;
  try {
    pages = await _scanPages(maxPages, allowGallery: allowGallery);
  } on CunningDocumentScannerException catch (error, stackTrace) {
    // A second tap while a scan runs: the running scan answers.
    if (error.code == 'ALREADY_ACTIVE') return null;
    // The plain camera needs the same permission.
    if (error.code == 'permission_denied') rethrow;
    // Release builds drop developer.log; debugPrint still reaches logcat.
    debugPrint(
      '[DocumentScanner] The scanner failed: $error; using the camera.',
    );
    log(
      'The document scanner failed; falling back to the camera.',
      name: 'DocumentScanner',
      error: error,
      stackTrace: stackTrace,
    );
    return await _pickCameraPhoto(fallbackPicker);
  } on Object catch (error, stackTrace) {
    debugPrint('[DocumentScanner] The scan call is broken: $error');
    log(
      'The document scan call failed.',
      name: 'DocumentScanner',
      error: error,
      stackTrace: stackTrace,
    );
    rethrow;
  }
  if (pages == null) {
    // Also the plugin's answer to a scan that ended without RESULT_OK.
    debugPrint('[DocumentScanner] The scan was canceled.');
    return null;
  }
  if (pages.isNotEmpty) return pages;
  debugPrint('[DocumentScanner] The scan returned no page; using the camera.');
  return await _pickCameraPhoto(fallbackPicker);
}

/// The plugin's scanDocuments without its null for an empty result.
Future<List<String>?> _scanPages(
  int maxPages, {
  required bool allowGallery,
}) async {
  try {
    final result = await _scannerChannel.invokeMethod<Map<Object?, Object?>>(
      'scanDocuments',
      {
        'noOfPages': maxPages,
        'scannerSource':
            (allowGallery
                    ? ScannerSource.cameraAndGallery
                    : ScannerSource.camera)
                .methodChannelValue,
        'output': ScanOutput.images.methodChannelValue,
        'androidScannerMode': AndroidScannerMode.full.methodChannelValue,
        // iOS writes PNG by default; JPEG keeps the pages small.
        'iosScannerOptions': IosScannerOptions(
          imageFormat: IosImageFormat.jpg,
          jpgCompressionQuality: 0.9,
        ).toMap(),
      },
    );
    return result == null ? null : ScanResult.fromMap(result).images;
  } on PlatformException catch (error) {
    throw CunningDocumentScannerException(
      error.message ?? 'The document scan failed',
      code: error.code,
    );
  }
}

Future<List<String>?> _pickCameraPhoto(ImagePicker? fallbackPicker) async {
  final file = await (fallbackPicker ?? ImagePicker()).pickImage(
    source: ImageSource.camera,
  );
  return file == null ? null : [file.path];
}
