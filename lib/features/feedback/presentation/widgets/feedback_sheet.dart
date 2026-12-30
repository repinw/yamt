import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_progress_button.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_reports_controller.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_send_controller.dart';
import 'package:yamt/features/feedback/presentation/feedback_reports_page.dart';
import 'package:yamt/features/feedback/presentation/picture_marker_page.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_sheet_fields.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_thanks.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// An attached picture; the page behind the sheet can be attached once.
typedef _Attached = ({Uint8List bytes, bool isPage});

/// Opens the own reports above the sheet, so the typed text stays. A route of
/// the router would lie below the sheet.
Future<void> openReportsAboveSheet(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push<void>(MaterialPageRoute(builder: (_) => const FeedbackReportsPage()));

/// The sheet that sends feedback. Pops `true` when the user wants to see the
/// own reports.
class FeedbackSheet extends ConsumerStatefulWidget {
  /// Creates the sheet, opened over the page [pagePattern] that looks like
  /// [screenshot].
  const new({required this.pagePattern, required this.screenshot, super.key});

  /// Key of the button that sends.
  static const sendKey = Key('feedback_send');

  /// The pattern of the page's address, without ids.
  final String pagePattern;

  /// The page as a picture, or null when it could not be taken.
  final Uint8List? screenshot;

  @override
  ConsumerState<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<FeedbackSheet> {
  final _text = TextEditingController();
  final _pictures = <_Attached>[];
  bool _sent = false;
  bool _pictureFailed = false;

  /// Whether a gallery picture is being picked or read. Sending waits for it.
  bool _isPicking = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _hasRoom => _pictures.length < feedbackMaxPictures;

  void _attach(Uint8List bytes, {required bool isPage}) => setState(() {
    _pictureFailed = false;
    _pictures.add((bytes: bytes, isPage: isPage));
  });

  Future<void> _attachFromGallery() async {
    setState(() => _isPicking = true);
    try {
      final picked = await ref
          .read(feedbackSendControllerProvider.notifier)
          .pickPicture();
      if (picked == null) return;
      // Proves that it is a picture before it is attached.
      (await decodePicture(picked)).dispose();
      if (mounted && _hasRoom) _attach(picked, isPage: false);
    } on Object catch (error, stackTrace) {
      logFailure(
        'Attaching a feedback picture failed.',
        'FeedbackSheet',
        error,
        stackTrace,
      );
      if (mounted) setState(() => _pictureFailed = true);
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _mark(int index) async {
    final picture = _pictures[index];
    final marked = await showPictureMarkerPage(context, picture.bytes);
    if (marked == null || !mounted) return;
    setState(() => _pictures[index] = (bytes: marked, isPage: picture.isPage));
  }

  Future<void> _send(FeedbackContext context) async {
    setState(() => _pictureFailed = false);
    final sent = await ref
        .read(feedbackSendControllerProvider.notifier)
        .send(
          text: _text.text,
          pictures: [for (final picture in _pictures) picture.bytes],
          context: context,
        );
    if (sent && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) return const FeedbackThanks();
    final l10n = AppLocalizations.of(context)!;
    final sending = ref.watch(feedbackSendControllerProvider);
    final busy = sending.isLoading;
    final reports = ref.watch(feedbackReportsProvider);
    final canAttach = _hasRoom && !busy && !_isPicking;
    final version = ref.watch(appVersionProvider).value;
    final feedbackContext = (
      // Without the build number: exactly what the sheet names.
      appVersion: version?.split('+').first ?? '',
      platform: defaultTargetPlatform.name,
      page: widget.pagePattern,
      language: Localizations.localeOf(context).languageCode,
    );
    final screenshot = widget.screenshot;
    final canAttachPage =
        screenshot != null &&
        canAttach &&
        !_pictures.any((picture) => picture.isPage);
    return ListenableBuilder(
      listenable: _text,
      builder: (context, _) => AppLeaveGuard(
        isDirty:
            !busy && (_text.text.trim().isNotEmpty || _pictures.isNotEmpty),
        title: l10n.feedbackDiscardTitle,
        consequence: l10n.feedbackDiscardConsequence,
        child: _StaysOpen(
          stays: busy,
          child: AppSheet(
            title: l10n.feedbackSendAction,
            canClose: !busy,
            error: _pictureFailed
                ? l10n.feedbackPictureFailed
                : sending.hasError && !busy
                ? l10n.feedbackSendFailed
                : null,
            footer: AppProgressButton(
              key: FeedbackSheet.sendKey,
              busy: busy,
              onPressed:
                  !_isPicking &&
                      isSendableFeedback(_text.text) &&
                      version != null
                  ? () => unawaited(_send(feedbackContext))
                  : null,
              child: Text(l10n.feedbackSubmit),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: FeedbackSheetFields(
                text: _text,
                pictures: [for (final picture in _pictures) picture.bytes],
                feedbackContext: feedbackContext,
                // After an error too: the list names it and loads again.
                hasReports:
                    reports.hasError || (reports.value?.isNotEmpty ?? false),
                needsText: _pictures.isNotEmpty && _text.text.trim().isEmpty,
                enabled: !busy,
                onAttachPage: canAttachPage
                    ? () => _attach(screenshot, isPage: true)
                    : null,
                onAttachFromGallery: canAttach
                    ? () => unawaited(_attachFromGallery())
                    : null,
                onOpenPicture: (index) => unawaited(_mark(index)),
                onOpenReports: () => unawaited(openReportsAboveSheet(context)),
                onRemovePicture: (index) =>
                    setState(() => _pictures.removeAt(index)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the sheet open while [stays]: neither back, the X, the scrim nor a
/// drag closes it. A sheet that closed while sending would still arrive.
class _StaysOpen extends StatelessWidget {
  const new({required this.stays, required this.child});

  final bool stays;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !stays,
    child: GestureDetector(
      // Also beside the handle, where nothing else is hit.
      behavior: HitTestBehavior.translucent,
      // Takes the drag from the sheet, which would close without asking.
      onVerticalDragUpdate: stays ? (_) {} : null,
      child: child,
    ),
  );
}
