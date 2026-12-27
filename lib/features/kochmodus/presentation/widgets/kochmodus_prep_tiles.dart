import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kochmodus/domain/line_note.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_ticked_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_line_menu_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_menu_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_caption.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_grid.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The tiles of "Mise en place", one per line of the cooking. A tap on the
/// picture ticks the line off as ready, a tap on the texts opens its menu. A
/// line that is left out has no circle.
class KochmodusPrepTiles extends StatelessWidget {
  /// Creates the tiles of [lines] for the cooking of [target].
  const new({required this.target, required this.lines, super.key});

  /// Key of the tile of the line [lineId].
  static ValueKey<String> tileKey(String lineId) =>
      ValueKey<String>('cook-prep-tile-$lineId');

  /// Key of the picture of that tile, which ticks the line off.
  static ValueKey<String> pictureKey(String lineId) =>
      ValueKey<String>('cook-prep-picture-$lineId');

  /// Key of the texts of that tile, which open the menu of the line.
  static ValueKey<String> textKey(String lineId) =>
      ValueKey<String>('cook-prep-text-$lineId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The lines of the cooking, never empty.
  final List<KochmodusLineView> lines;

  @override
  Widget build(BuildContext context) => KochmodusTileGrid(
    children: [
      for (final line in lines)
        _Tile(key: tileKey(line.id), target: target, line: line),
    ],
  );
}

class _Tile extends ConsumerWidget {
  const new({required this.target, required this.line, super.key});

  final KochmodusTarget target;
  final KochmodusLineView line;

  Future<void> _openMenu(BuildContext context) async {
    final choice = await KochmodusLineMenuSheet.show(
      context,
      line,
      changeAmount: line.opensWeighSheet,
    );
    if (choice == null || !context.mounted) return;
    await KochmodusLineMenuFlow.choose(context, target, line, choice);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final leftOut = line.leftOut;
    final ticked =
        !leftOut &&
        ref.watch(
          kochmodusTickedControllerProvider(target)
              .select((ticked) => ticked.contains(line.id)),
        );
    final texts = kochmodusTileTexts(l10n, line);
    // What a screen reader says: the line without its bracket, which it reads
    // after it.
    final (:name, :note) = splitLineNote(texts.name);
    final amount = texts.amount;
    final spoken = (amount == null ? name : l10n.cookAmountOf(amount, name))
        .replaceAll(noBreakSpace, ' ');
    final details = [?note, ?texts.weight, ?texts.state];
    void tick() => ref
        .read(kochmodusTickedControllerProvider(target).notifier)
        .toggle(line.id);
    void open() => unawaited(_openMenu(context));
    final picture = AppInkWell(
      key: KochmodusPrepTiles.pictureKey(line.id),
      onTap: leftOut ? null : tick,
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppGraphit.tilePadding,
          bottom: AppSpacing.tight,
        ),
        child: Center(
          child: KochmodusTilePicture(
            line: line,
            ticked: leftOut ? null : ticked,
          ),
        ),
      ),
    );
    return Opacity(
      opacity: leftOut ? AppGraphit.leftOutTileOpacity : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leftOut)
            ExcludeSemantics(child: picture)
          else
            Semantics(
              container: true,
              excludeSemantics: true,
              toggled: ticked,
              label: ticked
                  ? l10n.kochmodusLineReadySemantics(spoken)
                  : l10n.kochmodusLineNotReadySemantics(spoken),
              onTap: tick,
              child: picture,
            ),
          Semantics(
            container: true,
            excludeSemantics: true,
            button: true,
            label: l10n.kochmodusLineOptionsSemantics(spoken),
            value: details.isEmpty
                ? null
                : details.reduce(l10n.kochmodusCookLineSub),
            onTap: open,
            child: AppInkWell(
              key: KochmodusPrepTiles.textKey(line.id),
              onTap: open,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTapTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.xxs,
                    bottom: AppGraphit.tilePadding,
                  ),
                  child: KochmodusTileCaption(
                    texts: texts,
                    leftOut: leftOut,
                    opens: true,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
