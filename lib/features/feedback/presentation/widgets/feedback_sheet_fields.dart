import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';
import 'package:yamt/features/feedback/presentation/models/feedback_page_name.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_news_point.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_pictures_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The content of the feedback sheet: text, pictures, what goes along, and the
/// way to the own reports.
class FeedbackSheetFields extends StatelessWidget {
  /// Creates the content.
  const new({
    required this.text,
    required this.pictures,
    required this.feedbackContext,
    required this.hasReports,
    required this.needsText,
    required this.enabled,
    required this.onAttachPage,
    required this.onAttachFromGallery,
    required this.onOpenPicture,
    required this.onRemovePicture,
    required this.onOpenReports,
    super.key,
  });

  /// Key of the text field.
  static const textKey = Key('feedback_text');

  /// Key of "Diese Seite".
  static const attachPageKey = Key('feedback_attach_page');

  /// Key of "Aus Galerie".
  static const attachGalleryKey = Key('feedback_attach_gallery');

  /// Key of the line that names what goes along.
  static const contextKey = Key('feedback_context');

  /// Key of the button "Verlauf".
  static const reportsKey = Key('feedback_reports_link');

  /// The typed text.
  final TextEditingController text;

  /// The attached pictures.
  final List<Uint8List> pictures;

  /// What goes along.
  final FeedbackContext feedbackContext;

  /// Whether the user has sent something before.
  final bool hasReports;

  /// Whether a picture is attached and only the text is missing.
  final bool needsText;

  /// Whether the content can change; false while sending.
  final bool enabled;

  /// Attaches the page; null while it cannot be attached.
  final VoidCallback? onAttachPage;

  /// Attaches a picture from the gallery; null while there is no room.
  final VoidCallback? onAttachFromGallery;

  /// Opens the picture at an index.
  final ValueChanged<int> onOpenPicture;

  /// Takes away the picture at an index.
  final ValueChanged<int> onRemovePicture;

  /// Opens the own reports.
  final VoidCallback onOpenReports;

  String _contextLine(AppLocalizations l10n) {
    final (:appVersion, :platform, :page, language: _) = feedbackContext;
    return l10n.feedbackContext(
      appVersion,
      platform == TargetPlatform.iOS.name
          ? l10n.feedbackPlatformIos
          : l10n.feedbackPlatformAndroid,
      feedbackPageName(l10n, page),
      l10n.feedbackLanguage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (hasReports)
          OutlinedButton(
            key: reportsKey,
            onPressed: enabled ? onOpenReports : null,
            child: Row(
              spacing: AppSpacing.md,
              children: [
                const Icon(Icons.history_rounded),
                Expanded(
                  child: Row(
                    spacing: AppSpacing.md,
                    children: [
                      Flexible(child: Text(l10n.feedbackReportsTitle)),
                      const FeedbackNewsPoint(),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        Text(l10n.feedbackTextLabel),
        TextField(
          key: textKey,
          controller: text,
          enabled: enabled,
          minLines: 3,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: const [
            TextInputFormatter.withFunction(_limitFeedbackText),
          ],
          decoration: InputDecoration(
            hint: Semantics(label: l10n.feedbackTextLabel),
            helperText: needsText ? l10n.feedbackTextMissing : null,
          ),
        ),
        if (pictures.isEmpty)
          Text(l10n.feedbackAttachHint, style: muted)
        else ...[
          FeedbackPicturesRow(
            pictures: pictures,
            onOpen: enabled ? onOpenPicture : null,
            onRemove: enabled ? onRemovePicture : null,
          ),
          Text(l10n.feedbackMarkHint, style: muted),
        ],
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: OutlinedButton(
                key: attachPageKey,
                onPressed: onAttachPage,
                child: Text(l10n.feedbackAttachPage),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                key: attachGalleryKey,
                onPressed: onAttachFromGallery,
                child: Text(l10n.feedbackAttachGallery),
              ),
            ),
          ],
        ),
        Text(_contextLine(l10n), key: contextKey, style: muted),
        Text(l10n.feedbackPrivacyNote, style: muted),
      ],
    );
  }
}

/// Takes of what the user adds to [old] only what still fits, wherever the
/// cursor is. The text that was there stays, and no character such as an emoji
/// is cut in half.
TextEditingValue _limitFeedbackText(
  TextEditingValue old,
  TextEditingValue next,
) {
  if (next.text.length <= feedbackMaxTextLength) return next;
  final before = old.text.characters.toList();
  final after = next.text.characters.toList();
  final shorter = math.min(before.length, after.length);
  var start = 0;
  while (start < shorter && before[start] == after[start]) {
    start++;
  }
  var end = 0;
  while (end < shorter - start &&
      before[before.length - 1 - end] == after[after.length - 1 - end]) {
    end++;
  }
  final tail = after.sublist(after.length - end).join();
  final kept = StringBuffer(after.take(start).join());
  for (final character in after.sublist(start, after.length - end)) {
    final length = kept.length + character.length + tail.length;
    if (length > feedbackMaxTextLength) break;
    kept.write(character);
  }
  return TextEditingValue(
    text: '$kept$tail',
    selection: TextSelection.collapsed(offset: kept.length),
  );
}
