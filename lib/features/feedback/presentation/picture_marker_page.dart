import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/feedback/presentation/widgets/picture_marker.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens [picture] large to mark and black out. Returns the picture with the
/// marks burned in, or null when the user went back or drew nothing.
Future<Uint8List?> showPictureMarkerPage(
  BuildContext context,
  Uint8List picture,
) => Navigator.of(context, rootNavigator: true).push<Uint8List>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PictureMarkerPage(picture: picture),
  ),
);

/// Decodes [bytes]; throws when they are no picture.
Future<ui.Image> decodePicture(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

/// The page that marks and blacks out one picture (K11).
class PictureMarkerPage extends StatefulWidget {
  /// Creates the page for [picture].
  const new({required this.picture, super.key});

  /// Key of the drawing area.
  static const canvasKey = Key('feedback_marker_canvas');

  /// Key of the choice of the tool.
  static const toolsKey = Key('feedback_marker_tools');

  /// Key of the button that takes back the last mark.
  static const undoKey = Key('feedback_marker_undo');

  /// Key of the button that keeps the marks.
  static const doneKey = Key('feedback_marker_done');

  /// The picture as an encoded file.
  final Uint8List picture;

  @override
  State<PictureMarkerPage> createState() => _PictureMarkerPageState();
}

class _PictureMarkerPageState extends State<PictureMarkerPage> {
  PictureMarkerController? _controller;
  bool _failed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final image = await decodePicture(widget.picture);
      if (!mounted) return image.dispose();
      setState(() {
        _controller = PictureMarkerController(
          image: image,
          lineColor: Theme.of(context).colorScheme.primary,
        );
      });
    } on Object catch (error, stackTrace) {
      _fail(error, stackTrace);
    }
  }

  /// Loads the picture again, or goes back to the marks when only burning
  /// them in failed.
  void _retry() {
    setState(() => _failed = false);
    if (_controller == null) unawaited(_load());
  }

  Future<void> _finish(PictureMarkerController controller) async {
    if (_saving) return;
    if (!controller.canUndo) return Navigator.of(context).pop();
    _saving = true;
    try {
      final marked = await controller.render();
      if (mounted) Navigator.of(context).pop(marked);
    } on Object catch (error, stackTrace) {
      _fail(error, stackTrace);
    } finally {
      _saving = false;
    }
  }

  void _fail(Object error, StackTrace stackTrace) {
    logFailure(
      'Marking a feedback picture failed.',
      'PictureMarkerPage',
      error,
      stackTrace,
    );
    if (mounted) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackMarkTitle)),
      body: SafeArea(
        child: _failed
            ? AppErrorRetryView(
                message: l10n.feedbackPictureFailed,
                retryLabel: l10n.feedbackRetryAction,
                onRetry: _retry,
              )
            : controller == null
            ? const AppLoadingView()
            : Padding(
                padding: AppInsets.page,
                child: Column(
                  spacing: AppSpacing.xl,
                  children: [
                    Expanded(
                      child: PictureMarker(
                        key: PictureMarkerPage.canvasKey,
                        controller: controller,
                      ),
                    ),
                    AppSnackBarFloor(
                      child: _Tools(
                        controller: controller,
                        onDone: () => unawaited(_finish(controller)),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Tools extends StatelessWidget {
  const new({required this.controller, required this.onDone});

  final PictureMarkerController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              SegmentedButton<PictureMarkTool>(
                key: PictureMarkerPage.toolsKey,
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: PictureMarkTool.line,
                    icon: const Icon(Icons.edit_rounded),
                    label: Text(l10n.feedbackMarkTool),
                  ),
                  ButtonSegment(
                    value: PictureMarkTool.redact,
                    icon: const Icon(Icons.visibility_off_rounded),
                    label: Text(l10n.feedbackRedactTool),
                  ),
                ],
                selected: {controller.tool},
                onSelectionChanged: (tools) => controller.tool = tools.single,
              ),
              IconButton(
                key: PictureMarkerPage.undoKey,
                tooltip: l10n.commonUndoAction,
                onPressed: controller.canUndo ? controller.undo : null,
                icon: const Icon(Icons.undo_rounded),
              ),
            ],
          ),
          FilledButton(
            key: PictureMarkerPage.doneKey,
            onPressed: onDone,
            child: Text(l10n.feedbackDone),
          ),
        ],
      ),
    );
  }
}
