import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_hint.dart';

/// Opens room for the hint line above the dashboard [child] in edit mode.
///
/// The room waits until no tile is held: the hold that starts edit mode
/// would else push the next tile under the resting finger and reorder them.
/// Once open it stays until edit mode ends, so no tile moves when the hint
/// goes or another tile is held.
class DiaryDashboardEditRoom extends StatefulWidget {
  /// Creates the room.
  const new({
    required this.editing,
    required this.held,
    required this.showHint,
    required this.child,
    super.key,
  });

  /// Whether edit mode is on.
  final bool editing;

  /// Whether a finger holds a tile now.
  final bool held;

  /// Whether the open room shows the hint line.
  final bool showHint;

  /// The dashboard.
  final Widget child;

  @override
  State<DiaryDashboardEditRoom> createState() => _DiaryDashboardEditRoomState();
}

class _DiaryDashboardEditRoomState extends State<DiaryDashboardEditRoom> {
  late bool _open = _opens(false);

  bool _opens(bool open) => widget.editing && (open || !widget.held);

  @override
  void didUpdateWidget(DiaryDashboardEditRoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    _open = _opens(_open);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: _open ? AppDashboard.editTopRoom : 0),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (_open && widget.showHint)
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: DiaryDashboardEditHint(),
          ),
      ],
    ),
  );
}
