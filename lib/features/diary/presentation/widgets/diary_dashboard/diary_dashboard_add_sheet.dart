import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_dashboard_sheet.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_dashboard_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_catalog.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Lists the hidden tiles of [tiles]; a tap shows one at the end of the
/// dashboard, or lays it on the tile [stackOn] as a stack.
Future<void> showDiaryDashboardAddSheet(
  BuildContext context,
  List<DiaryDashboardTile> tiles, {
  DiaryTilePlacement? stackOn,
}) => showAppDashboardSheet(
  context,
  (_) => DiaryDashboardAddSheet(tiles: tiles, stackOn: stackOn),
);

/// Content of the sheet that adds a hidden tile back.
class DiaryDashboardAddSheet extends ConsumerWidget {
  /// Creates the sheet for a dashboard with [tiles].
  const new({required this.tiles, this.stackOn, super.key});

  /// The tiles the dashboard offers.
  final List<DiaryDashboardTile> tiles;

  /// The shown tile the picked one is laid on as a stack; null shows the
  /// picked tile at the end. A stack lists only tiles of that tile's size.
  final DiaryTilePlacement? stackOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final host = stackOn;
    // A stack also takes tiles the dashboard shows.
    final hidden = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (l) => host == null ? l.hidden : l.stackable(host.id),
      ),
    );

    final hiddenTiles = [
      for (final id in hidden)
        if (tiles.byId(id) case final tile?
            when host == null || tile.sizes.contains(host.size))
          tile,
    ];

    return Column(
      key: host == null
          ? DiaryTileEditKeys.addSheet
          : DiaryTileEditKeys.stackSheet,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDashboardSheetHeading(
          icon: Icons.add_rounded,
          label: host == null
              ? l10n.diaryDashboardAddTile
              : (host.stack.isEmpty
                    ? l10n.diaryDashboardStackCreate
                    : l10n.diaryDashboardStackAdd),
        ),
        for (final (label, main) in [
          (l10n.diaryDashboardMainTilesLabel, true),
          (l10n.diaryDashboardExtraTilesLabel, false),
        ])
          if (hiddenTiles.where((t) => t.isMain == main).toList()
              case final group when group.isNotEmpty) ...[
            AppSectionHeader(title: label),
            for (final tile in group)
              ListTile(
                key: DiaryDashboardKeys.addTile(tile.id),
                leading: Icon(tile.icon),
                title: Text(tile.label(l10n)),
                onTap: () {
                  unawaited(
                    changeDiaryDashboardFlow(
                      context,
                      ref,
                      (layout) => host == null
                          ? layout.show(tile.id)
                          : layout.stackOn(host.id, tile.id),
                    ),
                  );
                  Navigator.of(context).pop();
                },
              ),
          ],
      ],
    );
  }
}
