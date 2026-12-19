import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_dashboard_sheet.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_background.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_entries_view_picker.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What a tile menu shows.
enum DiaryTileSheetPart {
  /// The views to swap between: display modes and sizes.
  style,

  /// The tile's own settings.
  settings,
}

/// Opens the menu of [tile] with [part].
Future<void> showDiaryDashboardTileSheet(
  BuildContext context,
  DiaryDashboardTile tile,
  DateTime day,
  DiaryTileSheetPart part,
) => showAppDashboardSheet(
  context,
  (_) => DiaryDashboardTileSheet(tile: tile, day: day, part: part),
);

/// Content of the menu of one tile. A layout that was not saved says so
/// inside the menu, because a snack bar would hide under a sheet or dialog
/// that opens over the root navigator.
class DiaryDashboardTileSheet extends ConsumerStatefulWidget {
  /// Creates the menu of [tile].
  const new({
    required this.tile,
    required this.day,
    required this.part,
    super.key,
  });

  /// What the menu shows.
  final DiaryTileSheetPart part;

  /// The tile.
  final DiaryDashboardTile tile;

  /// Normalized diary day the tile's own settings are for.
  final DateTime day;

  @override
  ConsumerState<DiaryDashboardTileSheet> createState() =>
      _DiaryDashboardTileSheetState();
}

class _DiaryDashboardTileSheetState
    extends ConsumerState<DiaryDashboardTileSheet> {
  bool _saveFailed = false;

  Future<void> _change(
    Future<bool> Function(DiaryDashboardLayoutController layout) run,
  ) async {
    final saved = await run(
      ref.read(diaryDashboardLayoutControllerProvider.notifier),
    );
    if (mounted) setState(() => _saveFailed = !saved);
  }

  @override
  Widget build(BuildContext context) {
    final tile = widget.tile;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final placement = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (l) => l.placementOf(tile.id),
      ),
    );
    if (placement == null) return const SizedBox.shrink();
    // A tile on a stack takes the size of the tile it lies on.
    final stacked = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (l) => !l.tiles.any((t) => t.id == tile.id),
      ),
    );
    final hasBackground = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (l) => l.hasBackground(tile.id),
      ),
    );
    final style = widget.part == DiaryTileSheetPart.style;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AppDashboardSheetHeading(icon: tile.icon, label: tile.label(l10n)),
        if (style && tile.modes.length > 1) ...[
          AppSectionHeader(title: l10n.diaryDashboardModesLabel),
          if (tile.id == DiaryTileIds.entries)
            DiaryEntriesViewPicker(
              selected: placement.mode,
              onPick: (mode) =>
                  unawaited(_change((l) => l.setMode(tile.id, mode))),
            )
          else
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final mode in tile.modes)
                  ChoiceChip(
                    key: DiaryDashboardKeys.mode(mode.id),
                    // The icon of the picked view is its mark.
                    avatar: Icon(
                      mode.icon,
                      key: placement.mode == mode.id
                          ? DiaryTileEditKeys.viewSelected
                          : null,
                    ),
                    // In the label's color: the Material default would paint
                    // the icon of a selected chip in its fill, others in the
                    // accent.
                    iconTheme: IconThemeData(
                      color: placement.mode == mode.id
                          ? colors.surface
                          : colors.onSurface,
                    ),
                    showCheckmark: false,
                    label: Text(mode.label(l10n)),
                    selected: placement.mode == mode.id,
                    onSelected: (_) =>
                        unawaited(_change((l) => l.setMode(tile.id, mode.id))),
                  ),
              ],
            ),
        ],
        if (style && !stacked && placement.stackSizes.length > 1) ...[
          AppSectionHeader(title: l10n.diaryDashboardSizesLabel),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final size in placement.stackSizes)
                ChoiceChip(
                  key: DiaryDashboardKeys.size(size.name),
                  showCheckmark: false,
                  label: Text(_sizeLabel(l10n, size)),
                  selected: placement.size == size,
                  onSelected: (_) =>
                      unawaited(_change((l) => l.setSize(tile.id, size))),
                ),
            ],
          ),
        ],
        if (tile.settings case final settings? when !style)
          settings(
            DiaryTileArgs(
              day: widget.day,
              size: placement.size,
              mode: placement.mode,
            ),
          ),
        if (!style && tile.hasBackground)
          _BackgroundSwitch(
            value: hasBackground,
            onChanged: (on) =>
                unawaited(_change((l) => l.setBackground(tile.id, on: on))),
          ),
        if (_saveFailed)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.diaryDashboardSaveFailed,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.error),
            ),
          ),
      ],
    );
  }
}

/// The switch that gives a tile its card colour and border, or takes them
/// off. The `Switch` carries the key; a `SwitchListTile` cannot key it.
class _BackgroundSwitch extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = AppHapticFeedback.wrapValueChanged<bool>(this.onChanged);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(AppLocalizations.of(context)!.diaryDashboardTileBackground),
      trailing: Switch(
        key: DiaryTileEditKeys.backgroundSwitch,
        value: value,
        onChanged: onChanged,
      ),
      onTap: () => onChanged?.call(!value),
    );
  }
}

String _sizeLabel(AppLocalizations l10n, DiaryTileSize size) =>
    switch (size.rows) {
      final rows? => l10n.diaryDashboardSizeLabel(size.columns, rows),
      null => l10n.diaryDashboardSizeWide,
    };
