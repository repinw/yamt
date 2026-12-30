import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_design_controller.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/settings_design_flow.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Settings row with System, Light, Dark, and Custom segments. A tap
/// switches the app at once and saves the choice.
class SettingsDesignTile extends ConsumerWidget {
  /// Creates the design row.
  const new({super.key});

  /// Key of the segment for [design].
  static Key segmentKey(AppDesign design) =>
      ValueKey('settings_theme_mode_${design.name}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final design = ref.watch(appDesignControllerProvider);

    return Column(
      key: SettingsPageKeys.designTile,
      children: [
        SettingsTile(
          icon: Icons.contrast_rounded,
          title: l10n.settingsThemeModeTitle,
          showChevron: false,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: _DesignSegments(
            design: design,
            onSelected: (design) =>
                unawaited(selectSettingsDesignFlow(context, ref, design)),
          ),
        ),
      ],
    );
  }
}

/// Space beside the word of a segment.
const double _segmentPadding = AppSpacing.xxs;

/// The four designs in one row, or in two rows of two when a word would not
/// fit its segment, such as at large text. No word shrinks or breaks.
class _DesignSegments extends StatelessWidget {
  const new({required this.design, required this.onSelected});

  final AppDesign design;
  final ValueChanged<AppDesign> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = {
      AppDesign.system: l10n.settingsThemeModeSystem,
      AppDesign.light: l10n.settingsThemeModeLight,
      AppDesign.dark: l10n.settingsThemeModeDark,
      AppDesign.custom: l10n.settingsDesignCustom,
    };
    final style = Theme.of(context).textTheme.labelLarge;
    final widest = labels.values
        .map((label) => measureTextWidth(context, label, style))
        .max;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fits =
            widest + 2 * _segmentPadding <=
            constraints.maxWidth / labels.length;
        return Column(
          spacing: AppSpacing.xs,
          children: [
            for (final row in labels.entries.slices(fits ? labels.length : 2))
              _DesignRow(
                labels: row,
                style: style,
                design: design,
                onSelected: onSelected,
              ),
          ],
        );
      },
    );
  }
}

/// One row of design segments.
class _DesignRow extends StatelessWidget {
  const new({
    required this.labels,
    required this.style,
    required this.design,
    required this.onSelected,
  });

  final List<MapEntry<AppDesign, String>> labels;
  final TextStyle? style;
  final AppDesign design;
  final ValueChanged<AppDesign> onSelected;

  @override
  Widget build(BuildContext context) => SegmentedButton<AppDesign>(
    expandedInsets: EdgeInsets.zero,
    showSelectedIcon: false,
    // Of two rows only one holds the chosen design.
    emptySelectionAllowed: true,
    style: SegmentedButton.styleFrom(
      textStyle: style,
      padding: const EdgeInsets.symmetric(horizontal: _segmentPadding),
    ),
    segments: [
      for (final MapEntry(key: value, value: label) in labels)
        ButtonSegment(
          value: value,
          label: Text(label, key: SettingsDesignTile.segmentKey(value)),
        ),
    ],
    selected: {
      for (final MapEntry(key: value) in labels)
        if (value == design) value,
    },
    onSelectionChanged: (selection) {
      // Empty after a tap on the chosen design: it stays chosen.
      if (selection.firstOrNull case final picked?) onSelected(picked);
    },
  );
}
