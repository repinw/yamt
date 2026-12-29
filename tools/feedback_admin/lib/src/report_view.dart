import 'package:feedback_admin/src/report.dart';
import 'package:feedback_admin/src/report_pictures.dart';
import 'package:feedback_admin/src/report_reply.dart';
import 'package:feedback_admin/src/report_store.dart';
import 'package:feedback_admin/src/words.dart';
import 'package:material_ui/material_ui.dart';

/// One Meldung: text, pictures, what came along, and our side (W3, W5).
class ReportView extends StatelessWidget {
  /// Creates the view of [report].
  const new({
    required this.report,
    required this.store,
    required this.now,
    super.key,
  });

  /// The Meldung.
  final Report report;

  /// Writes our side.
  final ReportStore store;

  /// The current time.
  final DateTime now;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    // Not a lazy list: that would drop a typed answer once it scrolls away.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(
          report.text,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 24),
        if (report.pictures.isNotEmpty) ...[
          ReportPictures(paths: report.picturePaths, urlOf: store.pictureUrl),
          const SizedBox(height: 24),
        ],
        for (final (label, value) in [
          ('Gesendet', timeWords(report.sentAt, now: now)),
          (
            'Version',
            '${report.appVersion} · ${platformWords(report.platform)}',
          ),
          ('Seite', pageWords(report.page)),
          ('Sprache', languageWords(report.language)),
          ('Konto-ID', report.uid),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 100, child: Text(label)),
                Expanded(child: SelectableText(value)),
              ],
            ),
          ),
        const SizedBox(height: 16),
        ReportReply(report: report, store: store),
      ],
    ),
  );
}
