import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/core/widgets/home_shell_menu_scope.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_label_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What every state of a meal page shares: the title with the back arrow, the
/// copy action when there is one, and the fixed button that adds food.
///
/// With the side panel open, back closes only the panel: the page's own
/// [PopScope] sees the back before the shell's, which sits above the page's
/// navigator.
class DiaryMealPageFrame extends StatelessWidget {
  /// Creates the frame of the page of [meal] around [body].
  const new({
    required this.meal,
    required this.body,
    this.day,
    this.onCopy,
    super.key,
  });

  /// The meal time of the page.
  final MealType meal;

  /// What the page shows below the title.
  final Widget body;

  /// The day the page shows when it is not today: its date stands under the
  /// title.
  final DateTime? day;

  /// Copies the meal as plans; without it, no copy action.
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final title = KeyedSubtree(
      key: DiaryMealPageKeys.title,
      child: Text(meal.localizedName(l10n)),
    );
    final media = MediaQuery.of(context);
    final scope = HomeShellMenuScope.maybeOf(context);
    return PopScope(
      canPop: !(scope?.isMenuOpen ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) scope?.closeMenu?.call();
      },
      child: MediaQuery(
        // The home shell's bar is gone on this page: only the system's own
        // inset stays at the bottom.
        data: media.copyWith(
          padding: media.padding.copyWith(bottom: media.viewPadding.bottom),
        ),
        child: Scaffold(
          key: DiaryMealPageKeys.page,
          appBar: AppBar(
            title: switch (day) {
              final day? => FittedBox(
                // The two lines shrink before they outgrow the app bar.
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    Text(
                      diaryDateLineOf(context)(day),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              null => title,
            },
            actions: [
              if (onCopy != null)
                IconButton(
                  key: DiaryMealsSectionKeys.mealCopyButton(meal),
                  tooltip: l10n.diaryMealCopyAction,
                  onPressed: onCopy,
                  icon: const Icon(Icons.content_copy_rounded),
                ),
            ],
          ),
          body: body,
          // The rows fade out above the button, as the diary does above its
          // bottom bar.
          bottomNavigationBar: AppSnackBarFloor(
            child: HomeBarBackdrop(
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.xs,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: DiaryMealPageKeys.addButton,
                      onPressed: scope?.openActions,
                      icon: const Icon(
                        Icons.add_rounded,
                        key: DiaryMealPageKeys.addIcon,
                      ),
                      label: Text(l10n.diaryMealPageAdd),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
