import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_caption.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_grid.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The tiles under a step of the guide, one per line the AI assigned to it:
/// the line's picture, its amount in this cooking and its food's name (the
/// strongest texts), its weight ("≈ 80 g" while it is estimated, none where the
/// amount says it already) and its state ("wiegen" while the weight is only a
/// guess, "statt 2 EL" when the cook said another amount than the recipe's). A
/// "nicht gewogen" line says so instead. A line that is left out is struck
/// through and faint. A tap opens "Wiegen" of the line, also of one that is not
/// weighed, unless nothing can be weighed on it.
class KochmodusStepTiles extends StatelessWidget {
  /// Creates the tiles of [lines] for the cooking of [target].
  const new({required this.target, required this.lines, super.key});

  /// Key of the tile of the line [lineId].
  static ValueKey<String> tileKey(String lineId) =>
      ValueKey<String>('cook-step-tile-$lineId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The lines of the step, in the order the AI gave them; never empty.
  final List<KochmodusLineView> lines;

  @override
  Widget build(BuildContext context) => KochmodusTileGrid(
    atStep: true,
    children: [for (final line in lines) _Tile(target: target, line: line)],
  );
}

class _Tile extends StatelessWidget {
  const new({required this.target, required this.line});

  final KochmodusTarget target;
  final KochmodusLineView line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppInkWell(
      key: KochmodusStepTiles.tileKey(line.id),
      // A line that is left out or "nicht gewogen" opens the sheet too.
      onTap: line.opensWeighSheet
          ? () => unawaited(KochmodusActionFlow.weigh(context, target, line))
          : null,
      child: Opacity(
        opacity: line.leftOut ? AppGraphit.leftOutTileOpacity : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppGraphit.tilePadding),
          child: Column(
            spacing: AppGraphit.tilePadding,
            children: [
              KochmodusTilePicture(line: line),
              KochmodusTileCaption(
                texts: kochmodusTileTexts(l10n, line),
                leftOut: line.leftOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
