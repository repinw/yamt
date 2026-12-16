import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_page_header.dart';

/// Scrollable content of one diary day: the header and the tile dashboard.
class DiaryDayView extends ConsumerWidget {
  /// Creates the view of [day].
  const new({required this.day, required this.weeklyCheckInKey, super.key});

  /// Normalized diary day.
  final DateTime day;

  /// Key of the weekly check-in section, shared by all days.
  final GlobalKey weeklyCheckInKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horizontalPagePadding = responsivePageHorizontalPadding(context);
    final bottomPagePadding = homeShellPageBottomPadding(context);
    final dashboardData = ref
        .watch(diaryDayDashboardControllerProvider(day))
        .data;
    return CustomScrollView(
      scrollCacheExtent: const ScrollCacheExtent.pixels(0),
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        // Above the tiles, so the food list tile cannot push it away. Not
        // in a lazy list: the weekly check-in in the header opens itself.
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPagePadding),
          sliver: SliverToBoxAdapter(
            child: DiaryPageHeader(
              selectedDay: day,
              dashboardData: dashboardData,
              weeklyCheckInKey: weeklyCheckInKey,
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontalPagePadding,
            0,
            horizontalPagePadding,
            bottomPagePadding,
          ),
          sliver: SliverToBoxAdapter(
            child: _NarrowContent(child: DiaryDashboard(day: day)),
          ),
        ),
      ],
    );
  }
}

/// Centers page content at the narrow content width.
class _NarrowContent extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.narrowContentMaxWidth,
        ),
        // Fills the width up to the maximum instead of shrinking to fit.
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
