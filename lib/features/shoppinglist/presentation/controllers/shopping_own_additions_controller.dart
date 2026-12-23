import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shopping_own_additions_controller.g.dart';

/// Counts the additions on this phone that brought an entry onto the list,
/// so that the list page can show it. What someone else adds, and a switch
/// of the view, do not count.
@riverpod
class ShoppingOwnAdditionsController extends _$ShoppingOwnAdditionsController {
  @override
  int build() => 0;

  /// An addition brought an entry onto the list.
  void note() => state++;
}
