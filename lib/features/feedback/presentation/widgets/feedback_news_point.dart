import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_reports_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A point while an own report has news the user has not seen; nothing
/// otherwise (K19).
class FeedbackNewsPoint extends ConsumerWidget {
  /// Creates the point.
  const new({super.key});

  /// Key of the visible point.
  static const pointKey = Key('feedback_news_point');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(feedbackNewsControllerProvider)) {
      return const SizedBox.shrink();
    }
    return Semantics(
      label: AppLocalizations.of(context)!.feedbackNews,
      child: Container(
        key: pointKey,
        width: AppSizes.newsPoint,
        height: AppSizes.newsPoint,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
