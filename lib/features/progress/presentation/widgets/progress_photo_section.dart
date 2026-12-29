import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/diary/presentation/progress_photo_capture_flow.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/application/progress_photo_overview_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_photo_overview.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_head.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_row.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_actions.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_pose_chips.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Before and after photos of a pose in the period of a scope, with links to
/// all photos and to the comparison.
class ProgressPhotoSection extends ConsumerStatefulWidget {
  /// Creates the photo section for [scope].
  const new({required this.scope, super.key});

  /// Which goals the photos cover.
  final ProgressScope scope;

  /// Stable key of the section.
  static const sectionKey = ValueKey<String>('progress-photo-section');

  /// Key of the row that opens all photos.
  static const allKey = ValueKey<String>('progress-photos-all');

  /// Key of the button that opens the comparison.
  static const ValueKey<String> compareKey = ProgressPhotoActions.compareKey;

  /// Key of the button that adds a photo.
  static const ValueKey<String> addKey = ProgressPhotoActions.addKey;

  @override
  ConsumerState<ProgressPhotoSection> createState() =>
      _ProgressPhotoSectionState();
}

class _ProgressPhotoSectionState extends ConsumerState<ProgressPhotoSection> {
  ProgressPhotoPose _pose = ProgressPhotoPose.front;

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(progressPhotoOverviewProvider(widget.scope))
        .when(
          skipLoadingOnReload: true,
          data: (overview) => _content(context, overview),
          loading: () => const ProgressSectionLoading(),
          error: (_, _) => const ProgressSectionError(),
        );
  }

  Widget _content(BuildContext context, ProgressPhotoOverview overview) {
    final l10n = AppLocalizations.of(context)!;
    final (:before, :after, :beforeKg, :afterKg, :changeKg, :weeks) = overview
        .beforeAfter(_pose);
    final isPastGoal = widget.scope is ProgressPastGoalScope;
    final allCount =
        ref
            .watch(progressPhotoOverviewProvider(ProgressScope.all))
            .value
            ?.photos
            .length ??
        overview.photos.length;
    return Column(
      key: ProgressPhotoSection.sectionKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (overview.photos.isNotEmpty) ...[
          ProgressDetailHead(
            value: changeKg == null
                ? '–'
                : ProgressNumbers(context).signedKg(changeKg),
            unit: l10n.caloriesUnitKg,
            strong: weeks == null ? null : l10n.progressPhotosWeeks(weeks),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (overview.photos.isEmpty) ...[
          ProgressSectionNote(
            text: isPastGoal
                ? l10n.progressPhotosEmptyPastGoal
                : l10n.progressPhotosEmpty,
          ),
          // A photo taken today does not belong to a past goal.
          if (!isPastGoal)
            OutlinedButton.icon(
              key: ProgressPhotoSection.addKey,
              onPressed: () => unawaited(showProgressPhotoCapture(context)),
              icon: const Icon(Icons.add_a_photo_rounded),
              label: Text(l10n.progressPhotosAdd),
            ),
        ] else ...[
          ProgressPhotoPoseChips(
            selected: _pose,
            onSelected: (pose) => setState(() => _pose = pose),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: ProgressPhotoTile(
                  name: l10n.progressPhotosBefore,
                  photo: before,
                  weightKg: beforeKg,
                  today: overview.today,
                ),
              ),
              Expanded(
                child: ProgressPhotoTile(
                  name: l10n.progressPhotosAfter,
                  photo: after,
                  weightKg: afterKg,
                  today: overview.today,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ProgressPhotoActions(
            // Before and after both exist only from two photos of the pose.
            onCompare: before == null || after == null
                ? null
                : () => unawaited(
                    context.push(
                      AppRoutes.homeProgressPhotoComparePath(
                        pose: _pose.name,
                        scope: widget.scope.name,
                      ),
                    ),
                  ),
            // A photo taken today does not belong to a past goal.
            onAdd: isPastGoal
                ? null
                : () =>
                      unawaited(showProgressPhotoCapture(context, pose: _pose)),
          ),
        ],
        // Photos of other goals stay reachable from here.
        if (allCount > 0) ...[
          const SizedBox(height: AppSpacing.md),
          ProgressDetailRow(
            key: ProgressPhotoSection.allKey,
            name: l10n.progressPhotosAll,
            value: '$allCount',
            onTap: () => unawaited(context.push(AppRoutes.homeProgressPhotos)),
          ),
        ],
      ],
    );
  }
}

/// The day of [photo] and, if known, its [weightKg].
String progressPhotoCaption(
  BuildContext context,
  ProgressPhoto photo,
  double? weightKg,
) {
  final locale = Localizations.localeOf(context).toString();
  final day = DateFormat.yMMMd(locale).format(photo.day);
  if (weightKg == null) {
    return day;
  }
  final kg = NumberFormat('0.0', locale).format(weightKg);
  return AppLocalizations.of(context)!.progressPhotoCaption(day, kg);
}
