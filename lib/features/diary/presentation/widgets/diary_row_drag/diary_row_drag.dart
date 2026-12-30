import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag_copy.dart';

/// A row of the food list that can move to another meal: one plan, or the
/// eaten entries it stands for.
typedef DiaryMovableRow = ({List<String> ids, bool isPlan, MealType? meal});

/// The drag of one row of the food list to a meal: which row is lifted and
/// which meal is under the finger. Listeners hear of both.
///
/// The meals are looked up where they are now, also after the page scrolled
/// under a resting finger, so a row never lands on a meal that was there
/// before.
class DiaryRowDrag extends ChangeNotifier {
  /// Creates the drag; [onDrop] runs when a row is let go over another meal.
  new({required this.onDrop});

  /// Moves the row to the meal.
  final void Function(DiaryMovableRow row, MealType meal) onDrop;

  final _zones = <MealType, BuildContext>{};
  final _copy = DiaryRowDragCopy();
  BuildContext? _rowContext;
  Offset _start = Offset.zero;
  bool _moved = false;

  /// The lifted row, or null without a drag.
  DiaryMovableRow? get row => _row;
  DiaryMovableRow? _row;

  /// The other meal under the finger, or null.
  MealType? get over => _over;
  MealType? _over;

  /// Whether [row] is the lifted one.
  bool isLifted(DiaryMovableRow row) =>
      _row?.ids.first == row.ids.first && _row?.ids.length == row.ids.length;

  /// The place of [meal] is what [context] draws.
  void addZone(MealType meal, BuildContext context) => _zones[meal] = context;

  /// Forgets the place of [meal] when it is still that of [context].
  void removeZone(MealType meal, BuildContext context) {
    if (_zones[meal] == context) {
      _zones.remove(meal);
    }
  }

  /// Lifts [row], drawn by [context], held at [pointer] in global
  /// coordinates. [copy] follows the finger, and the page scrolls at its
  /// edges, also over the [bottomInset] that floats over its bottom.
  void lift(
    BuildContext context, {
    required DiaryMovableRow row,
    required Offset pointer,
    required Widget copy,
    required double bottomInset,
  }) {
    final box = context.findRenderObject();
    if (_row != null || box is! RenderBox || !box.hasSize) {
      return;
    }
    AppHapticFeedback.mediumImpact();
    _rowContext = context;
    _start = pointer;
    _moved = false;
    _copy.show(
      context,
      rect: box.localToGlobal(Offset.zero) & box.size,
      pointer: pointer,
      bottomInset: bottomInset,
      onScrolled: _look,
      child: copy,
    );
    _keepRowInPlace(() => _row = row);
  }

  /// The finger moved to [pointer].
  void follow(Offset pointer) {
    if (_row == null) {
      return;
    }
    // A finger that only trembles does not move the row.
    _moved = _moved || (pointer - _start).distance > AppDashboard.menuDragSlop;
    _copy.follow(pointer);
    _look();
  }

  /// The finger let go: the row moves to the meal under it, if any.
  void drop() {
    _look();
    final row = _row;
    final over = _over;
    cancel();
    if (row != null && over != null) {
      onDrop(row, over);
    }
  }

  /// Ends the drag and changes nothing.
  void cancel() {
    if (_row == null) {
      return;
    }
    _copy.remove();
    _keepRowInPlace(() {
      _row = null;
      _over = null;
    });
    _rowContext = null;
  }

  /// Looks which meal is under the finger now.
  void _look() {
    if (_row == null || !_moved) {
      return;
    }
    final over = _zones.entries
        .where((zone) => zone.key != _row?.meal && _isUnderFinger(zone.value))
        .firstOrNull
        ?.key;
    if (over == _over) {
      return;
    }
    _over = over;
    if (over != null) {
      AppHapticFeedback.selectionClick();
    }
    notifyListeners();
  }

  bool _isUnderFinger(BuildContext zone) {
    final box = zone.mounted ? zone.findRenderObject() : null;
    return box is RenderBox &&
        box.hasSize &&
        (box.localToGlobal(Offset.zero) & box.size).contains(_copy.pointer);
  }

  /// Runs [change] and scrolls the page by what it moved the row. "Liste"
  /// shows its empty meals during a drag, and those above the row would else
  /// push another meal under the resting finger.
  void _keepRowInPlace(VoidCallback change) {
    final context = _rowContext;
    final before = _topOf(context);
    change();
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final after = _topOf(context);
      if (before == null || after == null || before == after) {
        return;
      }
      final position = Scrollable.maybeOf(context!)?.position;
      position?.jumpTo(
        (position.pixels + after - before).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
      );
    });
  }

  double? _topOf(BuildContext? context) {
    final box = context != null && context.mounted
        ? context.findRenderObject()
        : null;
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero).dy
        : null;
  }

  @override
  void dispose() {
    // A row that goes away with the list ends its drag after this.
    _row = null;
    _copy.remove();
    super.dispose();
  }
}
