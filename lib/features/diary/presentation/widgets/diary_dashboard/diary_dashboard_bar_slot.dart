import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_bar.dart';

/// The bar at the bottom of the diary page: the edit bar while the tiles are
/// edited, [child] otherwise.
class DiaryDashboardBarSlot extends ConsumerWidget {
  /// Creates the slot that shows [child] outside edit mode.
  const new({required this.child, super.key});

  /// The bar of the page, such as its bottom navigation.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(diaryDashboardEditControllerProvider)
      ? const DiaryDashboardEditBar()
      : child;
}
