import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

/// A stack of tiles in one cell of the dashboard, as a phone's home screen
/// stacks widgets: the user swipes sideways between [pages], and dots at the
/// bottom show which one is in front.
class DiaryDashboardStack extends StatefulWidget {
  /// Creates the stack of [pages].
  const new({
    required this.pages,
    required this.onPage,
    this.initialPage = 0,
    super.key,
  });

  /// The tiles of the stack, the first in front at the start.
  final List<Widget> pages;

  /// The user swiped to the page at this index.
  final ValueChanged<int> onPage;

  /// The page in front when the stack is built, so it stays in front when
  /// edit mode builds the tile anew.
  final int initialPage;

  @override
  State<DiaryDashboardStack> createState() => _DiaryDashboardStackState();
}

class _DiaryDashboardStackState extends State<DiaryDashboardStack> {
  late final int _first = widget.initialPage.clamp(0, widget.pages.length - 1);
  late final _controller = PageController(initialPage: _first);
  late int _page = _first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView(
          controller: _controller,
          onPageChanged: (page) {
            setState(() => _page = page);
            widget.onPage(page);
          },
          children: widget.pages,
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: AppDashboard.stackDotInset,
          child: IgnorePointer(
            child: Row(
              key: DiaryTileEditKeys.stackDots,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppDashboard.stackDot,
              children: [
                for (var i = 0; i < widget.pages.length; i++)
                  DecoratedBox(
                    key: DiaryTileEditKeys.stackDot(i),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.muted,
                    ),
                    child: SizedBox.square(
                      dimension: AppDashboard.stackDot,
                      child: i == _page
                          ? DecoratedBox(
                              key: DiaryTileEditKeys.stackDotMarked,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.ink,
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
