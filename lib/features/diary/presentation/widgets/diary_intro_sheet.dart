import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Explains the diary: where plans land, how a row moves, and what the check
/// does.
Future<void> showDiaryIntroSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const DiaryIntroSheet());

/// The sheet "So geht dein Tagebuch" with three rows and "Verstanden".
class DiaryIntroSheet extends StatelessWidget {
  /// Creates the sheet.
  const new({super.key});

  /// Key of the button "Verstanden".
  static const confirmKey = Key('diary_intro_confirm');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppSheet(
      title: l10n.diaryIntroTitle,
      footer: FilledButton(
        key: confirmKey,
        onPressed: () => Navigator.of(context).pop(),
        child: Text(l10n.diaryIntroConfirm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xl,
          children: [
            _IntroRow(
              icon: Icons.calendar_today_rounded,
              iconColor: FoodLabelColors.of(context).plan,
              title: l10n.diaryIntroPlannedTitle,
              text: l10n.diaryIntroPlannedText,
            ),
            _IntroRow(
              icon: Icons.move_down_rounded,
              title: l10n.diaryIntroDragTitle,
              text: l10n.diaryIntroDragText,
            ),
            _IntroRow(
              icon: Icons.check_rounded,
              title: l10n.diaryIntroEatenTitle,
              text: l10n.diaryIntroEatenText,
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.text,
    this.iconColor,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return MergeSemantics(
      child: Row(
        spacing: AppSpacing.md,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: SizedBox.square(
              dimension: AppSizes.minTapTarget,
              child: Icon(icon, color: iconColor ?? colors.onSurface),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
