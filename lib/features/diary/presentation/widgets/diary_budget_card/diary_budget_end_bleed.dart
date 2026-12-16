import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';

/// Lays [child] out [AppBudgetCard.dayTypeHitOverhang] wider than the room
/// it has, to the end. The card's rows keep that much end padding for the
/// pause button's tap area; without a card the content runs to the tile's
/// edge, so this takes the padding back and the tap area reaches past the
/// edge. What reaches past the edge takes no tap.
class DiaryBudgetEndBleed extends StatelessWidget {
  /// Creates the widget around [child].
  const new({required this.child, super.key});

  /// The card's rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth + AppBudgetCard.dayTypeHitOverhang;
        return OverflowBox(
          alignment: AlignmentDirectional.topStart,
          fit: OverflowBoxFit.deferToChild,
          minWidth: width,
          maxWidth: width,
          child: child,
        );
      },
    );
  }
}
