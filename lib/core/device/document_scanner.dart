import 'dart:async';
import 'dart:developer' show log;

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:image_picker/image_picker.dart';

// The scan goes through the plugin's channel here because its public
// CunningDocumentScanner.scanDocuments folds an empty result into null, the
// same as a cancel, and so loses #764. The test compares this call with the
// package's own: a plugin upgrade that renames the method or its arguments
// fails a test instead of silently opening the camera.
const _scannerChannel = MethodChannel('cunning_document_scanner');

/// How long the plugin may still answer after the app came back from the
/// scanner before the answer counts as lost.
const _lostAnswerGrace = Duration(seconds: 3);

/// The scan of ours that is in flight and not yet counted as lost.
Object? _activeScan;

/// The scanner closed and the app is in front again, but the plugin never
/// answered (#764). Unlike a cancel, a photo is missing that the user took
/// or wanted to take.
class DocumentScanLostException implements Exception {
  /// Creates the exception.
  const new({required this.lateAnswer});

  /// The pages the scanner still delivers, or null when it ends without a
  /// page, fails, or never answers. The scanner may only have been slow to
  /// open, so a caller can still use a late page.
  final Future<List<String>?> lateAnswer;

  @override
  String toString() => 'DocumentScanLostException: the scanner gave no answer';
}

/// Takes up to [maxPages] photos with the native document scanner, which
/// finds the edges, crops, and straightens each page. Returns the paths of
/// the pages, or null when the user cancels.
///
/// A scan that ends without a cancel but also without a page takes the
/// camera photo, so an empty scan never looks like a cancel.
///
/// On Android the plugin can lose the answer of a scan: the app comes back
/// from the scanner and the call never completes (#764). Three seconds after
/// the app returned from being hidden or paused (a bare inactive, such as
/// the notification shade, does not count) without an answer, the scan
/// counts as lost. With [throwOnLostAnswer] this throws a
/// [DocumentScanLostException]; the camera does not open by itself. A late
/// answer reaches the caller through the exception's `lateAnswer`. If the
/// plugin never answers, it then stays stuck on the lost scan and answers
/// every later scan with ALREADY_ACTIVE, which takes a camera photo from
/// [fallbackPicker] on the user's own tap. Without [throwOnLostAnswer], the
/// call keeps waiting for the late answer, and ALREADY_ACTIVE returns null.
/// While a scan of ours runs, another call returns null at once; a scan
/// counted as lost no longer counts as running.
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
  bool throwOnLostAnswer = false,
  ImagePicker? fallbackPicker,
}) async {
  if (_activeScan != null) {
    // A second tap while a scan runs: the running scan answers.
    debugPrint('[DocumentScanner] A scan already runs; ignoring the tap.');
    return null;
  }
  final scan = _activeScan = Object();
  void stopRunning() {
    if (identical(_activeScan, scan)) _activeScan = null;
  }

  try {
    return await _scan(
      maxPages,
      allowGallery,
      throwOnLostAnswer,
      fallbackPicker,
      stopRunning,
    );
  } finally {
    stopRunning();
  }
}

Future<List<String>?> _scan(
  int maxPages,
  bool allowGallery,
  bool throwOnLostAnswer,
  ImagePicker? fallbackPicker,
  void Function() onLost,
) async {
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
    pages = await _scanUnlessLost(
      maxPages,
      allowGallery: allowGallery,
      throwOnLostAnswer: throwOnLostAnswer,
      onLost: onLost,
    );
  } on DocumentScanLostException {
    debugPrint('[DocumentScanner] The scan answer is lost.');
    rethrow;
  } on CunningDocumentScannerException catch (error, stackTrace) {
    if (error.code == 'ALREADY_ACTIVE') {
      if (!throwOnLostAnswer) return null;
      // No scan of ours is running, so the plugin is stuck on an earlier
      // scan whose answer never came; it takes the camera photo as well.
      debugPrint(
        '[DocumentScanner] The scanner is stuck on an earlier scan; '
        'using the camera.',
      );
      return await _pickCameraPhoto(fallbackPicker);
    }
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

/// The pages of the scan. When the app came back from the scanner and the
/// plugin did not answer within [_lostAnswerGrace], [onLost] runs, and with
/// [throwOnLostAnswer] this throws a [DocumentScanLostException]; without it,
/// this keeps waiting for the answer.
Future<List<String>?> _scanUnlessLost(
  int maxPages, {
  required bool allowGallery,
  required bool throwOnLostAnswer,
  required void Function() onLost,
}) async {
  // Only on Android does the app's return mean the scanner is gone: its
  // scanner is a separate activity. On iOS the plugin's sheets keep the app
  // on screen, so the app can come back while they are still open.
  if (defaultTargetPlatform != TargetPlatform.android) {
    return await _scanPages(maxPages, allowGallery: allowGallery);
  }
  final lost = Completer<void>();
  Timer? grace;
  var wasAway = false;
  AppLifecycleListener? lifecycle;
  void stopWatching() {
    lifecycle?.dispose();
    lifecycle = null;
    grace?.cancel();
  }

  lifecycle = AppLifecycleListener(
    onHide: () {
      wasAway = true;
      grace?.cancel();
    },
    onResume: () {
      if (!wasAway) return;
      wasAway = false;
      grace = Timer(_lostAnswerGrace, lost.complete);
    },
  );
  final answer = _scanPages(maxPages, allowGallery: allowGallery);
  try {
    return await Future.any([
      answer,
      lost.future.then<List<String>?>((_) {
        stopWatching();
        onLost();
        if (!throwOnLostAnswer) return answer;
        throw DocumentScanLostException(lateAnswer: _lateAnswer(answer));
      }),
    ]);
  } finally {
    stopWatching();
  }
}

/// The pages of a scan that answered after it counted as lost, or null when
/// it ended without a page or failed.
Future<List<String>?> _lateAnswer(Future<List<String>?> answer) => answer.then(
  (pages) {
    debugPrint('[DocumentScanner] The lost scan answered late.');
    return pages == null || pages.isEmpty ? null : pages;
  },
  onError: (Object error) {
    debugPrint('[DocumentScanner] The lost scan failed late: $error');
    return null;
  },
);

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
