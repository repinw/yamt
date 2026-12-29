import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_reports_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Verlauf": what the user sent us, with our state and answer.
class FeedbackReportsPage extends ConsumerStatefulWidget {
  /// Creates the page.
  const new({super.key});

  /// Key of the card of the report [id].
  static Key reportKey(String id) => Key('feedback_report_$id');

  @override
  ConsumerState<FeedbackReportsPage> createState() =>
      _FeedbackReportsPageState();
}

class _FeedbackReportsPageState extends ConsumerState<FeedbackReportsPage> {
  @override
  void initState() {
    super.initState();
    // News that arrives while the page is open counts as seen too.
    ref.listenManual(feedbackReportsProvider, fireImmediately: true, (_, next) {
      final reports = next.value;
      if (reports == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await ref
            .read(feedbackNewsControllerProvider.notifier)
            .markSeen(reports);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Keeps the controller alive while the page marks the news as seen.
    ref.listen(feedbackNewsControllerProvider, (_, _) {});
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackReportsTitle)),
      body: ref
          .watch(feedbackReportsProvider)
          .when(
            loading: () => const AppLoadingView(),
            error: (_, _) => AppErrorRetryView(
              message: l10n.feedbackReportsLoadFailed,
              retryLabel: l10n.feedbackRetryAction,
              onRetry: () => ref.invalidate(feedbackReportsProvider),
            ),
            data: (reports) => reports.isEmpty
                ? Center(
                    child: Padding(
                      padding: AppInsets.page,
                      child: Text(l10n.feedbackReportsEmpty),
                    ),
                  )
                : ListView.separated(
                    padding: responsivePagePadding(
                      context,
                      top: AppSpacing.xl,
                      bottom:
                          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: reports.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, index) => _ReportCard(
                      key: FeedbackReportsPage.reportKey(reports[index].id),
                      report: reports[index],
                    ),
                  ),
          ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const new({required this.report, super.key});

  final FeedbackReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final isFixed = report.status == FeedbackStatus.fixed;
    final answer = report.answer;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Text(
            switch (report.status) {
              FeedbackStatus.sent => l10n.feedbackStatusSent,
              FeedbackStatus.read => l10n.feedbackStatusRead,
              FeedbackStatus.fixed => l10n.feedbackStatusFixed(
                report.fixedVersion ?? '',
              ),
            },
            style: isFixed
                ? theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  )
                : muted,
          ),
          Text(report.text),
          Text(
            DateFormat.yMMMd(Localizations.localeOf(context).toString())
                .format(report.createdAt),
            style: muted,
          ),
          if (answer != null && answer.isNotEmpty)
            Text(
              l10n.feedbackAnswer(answer),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
