import 'package:feedback_admin/src/report.dart';
import 'package:feedback_admin/src/words.dart';
import 'package:material_ui/material_ui.dart';

/// The list of Meldungen with its filter (W2).
class ReportList extends StatelessWidget {
  /// Creates the list.
  const new({
    required this.reports,
    required this.filter,
    required this.openId,
    required this.now,
    required this.onFilter,
    required this.onOpen,
    required this.onSignOut,
    super.key,
  });

  /// The shown Meldungen, newest first.
  final List<Report> reports;

  /// The chosen filter.
  final ReportFilter filter;

  /// The id of the open Meldung.
  final String? openId;

  /// The current time.
  final DateTime now;

  /// Changes the filter.
  final ValueChanged<ReportFilter> onFilter;

  /// Opens a Meldung.
  final ValueChanged<Report> onOpen;

  /// Signs out.
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Meldungen',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              tooltip: 'Abmelden',
              onPressed: onSignOut,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final choice in ReportFilter.values)
              ChoiceChip(
                key: Key('filter_${choice.name}'),
                label: Text(choice.label),
                showCheckmark: false,
                selected: choice == filter,
                onSelected: (_) => onFilter(choice),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (reports.isEmpty) const Text('Keine Meldungen.'),
        for (final report in reports)
          ListTile(
            key: Key('report_${report.id}'),
            selected: report.id == openId,
            selectedTileColor: Theme.of(context).colorScheme.surfaceContainer,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            title: Text(
              report.text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${report.status.label} · ${summaryWords(report, now: now)}',
            ),
            leading: Icon(switch (report.status) {
              ReportStatus.fresh => Icons.mark_email_unread_rounded,
              ReportStatus.read => Icons.drafts_rounded,
              ReportStatus.fixed => Icons.check_circle_rounded,
            }),
            onTap: () => onOpen(report),
          ),
      ],
    );
  }
}
