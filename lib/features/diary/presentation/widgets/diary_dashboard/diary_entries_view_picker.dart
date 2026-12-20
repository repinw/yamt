import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_entries_view_preview.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The views of the food list as a row of cards, each with a small drawing of
/// the view and its name. The view that is not built yet stands greyed out
/// and cannot be picked.
class DiaryEntriesViewPicker extends StatelessWidget {
  /// Creates the picker; [selected] is the mode id of the picked view.
  const new({required this.selected, required this.onPick, super.key});

  /// Mode id of the picked view.
  final String selected;

  /// Called with the mode id of the view a card picks.
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final views = [
      (DiaryTileModes.bars, l10n.diaryDashboardMealsModeBars, true),
      (DiaryTileModes.list, l10n.diaryDashboardMealsModeList, true),
      (DiaryTileModes.pictures, l10n.diaryEntriesViewPictures, false),
      (DiaryTileModes.table, l10n.diaryEntriesViewTable, false),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        for (final (id, label, available) in views)
          Expanded(
            child: _ViewCard(
              id: id,
              label: label,
              picked: id == selected,
              onTap: available ? () => onPick(id) : null,
            ),
          ),
      ],
    );
  }
}

class _ViewCard extends StatelessWidget {
  const new({
    required this.id,
    required this.label,
    required this.picked,
    required this.onTap,
  });

  final String id;
  final String label;
  final bool picked;

  /// Null for a view that cannot be picked.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      key: DiaryDashboardKeys.mode(id),
      button: true,
      selected: picked,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: onTap == null ? AppMealView.disabledViewOpacity : 1,
        child: AppInkWell(
          onTap: onTap,
          excludeFromSemantics: true,
          borderRadius: BorderRadius.circular(AppMealView.previewRadius),
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              DecoratedBox(
                key: picked ? DiaryTileEditKeys.viewSelected : null,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(
                    AppMealView.previewRadius,
                  ),
                  border: Border.all(
                    color: picked ? colors.primary : colors.outlineVariant,
                    width: AppMealView.previewBorder,
                  ),
                ),
                child: SizedBox(
                  height: AppMealView.previewHeight,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: DiaryEntriesViewPreview(
                      key: DiaryTileEditKeys.viewPreview(id),
                      view: id,
                    ),
                  ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (picked
                            ? context.graphitNameOn(theme.textTheme.labelMedium)
                            : theme.textTheme.labelMedium)
                        ?.copyWith(color: colors.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
