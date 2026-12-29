import 'dart:async';
import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/feedback/presentation/models/feedback_page_name.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_page_boundary.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_shake_question.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_sheet.dart';

/// Marks the open question and the open sheet, so a second shake does nothing.
/// The tree knows it best: a sheet can also go with the page below it, for
/// example at a sign-out, and then its route never returns.
final GlobalKey _questionKey = GlobalKey(debugLabel: 'feedback-question');
final GlobalKey _sheetKey = GlobalKey(debugLabel: 'feedback-sheet');

bool get _isOpen =>
    _questionKey.currentContext != null || _sheetKey.currentContext != null;

/// Whether a picture of the page is being taken for the next question or sheet.
bool _isCapturing = false;

/// The page as it looked before feedback covered it; the picture is null when
/// it could not be taken, and "Diese Seite" is off then.
typedef FeedbackPagePicture = ({Uint8List? screenshot});

/// Takes the picture of the page behind the side menu, for
/// [showFeedbackSheet]. Null while feedback is open already.
Future<FeedbackPagePicture?> captureFeedbackPage() =>
    _captureOnce(FeedbackPageBoundary.capture);

/// Asks after a shake whether the user wants to write to us, and opens the
/// sheet on yes. [capture] takes the picture of the page before it is covered.
Future<void> askForFeedback(
  BuildContext context, {
  required Future<Uint8List?> Function() capture,
}) async {
  final page = await _captureOnce(capture);
  // The menu may have opened the sheet while the picture was taken.
  if (page == null || _isOpen || !context.mounted) return;
  final wanted = await showAppSheet<bool>(
    context,
    builder: (_) => FeedbackShakeQuestion(key: _questionKey),
  );
  if ((wanted ?? false) && context.mounted) {
    await showFeedbackSheet(context, page);
  }
}

/// Takes the picture of the page, or returns null while feedback is open
/// already.
Future<FeedbackPagePicture?> _captureOnce(
  Future<Uint8List?> Function() capture,
) async {
  if (_isCapturing || _isOpen) return null;
  _isCapturing = true;
  try {
    return (screenshot: await capture());
  } on Object catch (error, stackTrace) {
    logFailure('Taking the page failed.', 'Feedback', error, stackTrace);
    return (screenshot: null);
  } finally {
    _isCapturing = false;
  }
}

/// Opens the feedback sheet over the page that [page] shows.
Future<void> showFeedbackSheet(
  BuildContext context,
  FeedbackPagePicture page,
) async {
  final pattern = feedbackPagePattern(GoRouter.of(context));
  final showReports = await showAppSheet<bool>(
    context,
    builder: (_) => FeedbackSheet(
      key: _sheetKey,
      pagePattern: pattern,
      screenshot: page.screenshot,
    ),
  );
  if ((showReports ?? false) && context.mounted) {
    unawaited(context.push(AppRoutes.homeFeedback));
  }
}
