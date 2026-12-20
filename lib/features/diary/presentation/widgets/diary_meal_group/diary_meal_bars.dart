import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_heading.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_image_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_unfold_scroll.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One meal time as a block of the view "Balken": the heading and the thick
/// kcal bar open the meal page; the image row opens the meal's rows in
/// place, as the view "Liste" shows them, and scrolls them into view.
class DiaryMealBars extends StatefulWidget {
  /// Creates the block of [group]'s meal.
  const new({required this.group, super.key});

  /// The meal group whose data and callbacks the block shows.
  final DiaryMealGroup group;

  @override
  State<DiaryMealBars> createState() => _DiaryMealBarsState();
}

class _DiaryMealBarsState extends State<DiaryMealBars>
    with SingleTickerProviderStateMixin {
  bool _open = false;
  final GlobalKey _sizeKey = GlobalKey();
  final GlobalKey _rowsKey = GlobalKey();
  late final DiaryMealUnfoldScroll _scroll = DiaryMealUnfoldScroll(this);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toggle() {
    final opening = !_open;
    setState(() => _open = opening);
    if (opening) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    } else {
      _scroll.stop();
    }
  }

  /// Scrolls the opened meal into view. The target uses the height the
  /// block will have once its rows are out, because the rows grow while the
  /// scroll runs.
  void _reveal() {
    if (!mounted) {
      return;
    }
    final rows = _rowsKey.currentContext?.findRenderObject();
    final animated = _sizeKey.currentContext?.findRenderObject();
    final block = context.findRenderObject();
    if (block is! RenderBox ||
        rows is! RenderBox ||
        animated is! RenderBox ||
        !block.hasSize) {
      return;
    }
    _scroll.reveal(
      context,
      finalHeight: block.size.height - animated.size.height + rows.size.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final section = group.section;
    final meal = section.mealType;
    final l10n = AppLocalizations.of(context)!;
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final kcal = section.barKcal(withOpenPlans: group.countsOpenPlans);
    final hasRows =
        section.entries.isNotEmpty || section.plannedEntries.isNotEmpty;
    final name = meal.localizedName(l10n);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMealView.unfold;

    return Column(
      key: DiaryMealBarKeys.block(meal),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The name, the bar and the macros open the page of the meal.
        Semantics(
          button: true,
          label: name,
          onTap: group.onOpen,
          child: AppInkWell(
            onTap: group.onOpen,
            excludeFromSemantics: true,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DiaryMealBarHeading(
                  meal: meal,
                  name: name,
                  macros: hasRows
                      ? section.headingMacros(
                          withOpenPlans: group.countsOpenPlans,
                        )
                      : null,
                ),
                const SizedBox(height: AppSpacing.tight),
                DiaryMealKcalBar(
                  keys: DiaryMealKcalBarKeys.ofMeal(meal),
                  eaten: kcal.eaten.round(),
                  planned: kcal.planned.round(),
                  target: group.targetKcal?.round(),
                  format: numberFormat.format,
                ),
              ],
            ),
          ),
        ),
        if (hasRows)
          DiaryMealImageRow(
            meal: meal,
            label: name,
            // Newest food first.
            eaten: [
              for (final entryGroup in section.entryGroups.reversed)
                entryGroup.combined,
            ],
            plans: section.plannedEntries,
            open: _open,
            onTap: _toggle,
          ),
        AnimatedSize(
          key: _sizeKey,
          duration: duration,
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: !_open || !hasRows
              ? const SizedBox(width: double.infinity)
              : Column(
                  key: _rowsKey,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MealActions(group: group),
                    ...group.eatenRows(),
                    ...group.planRows(),
                  ],
                ),
        ),
      ],
    );
  }
}

/// What the view "Liste" offers in the heading of a meal: copy it as plans,
/// and eat all its plans.
class _MealActions extends StatelessWidget {
  const new({required this.group});

  final DiaryMealGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meal = group.section.mealType;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (group.onCopy case final copy?)
          IconButton(
            key: DiaryMealsSectionKeys.mealCopyButton(meal),
            tooltip: l10n.diaryMealCopyAction,
            onPressed: copy,
            icon: const Icon(Icons.content_copy_rounded),
          ),
        if (group.onAcceptAllPlans case final acceptAll?
            when group.hasSeveralPlansToEat)
          IconButton(
            key: DiaryMealsSectionKeys.planAcceptAllButton(meal),
            tooltip: l10n.diaryPlanAcceptAllAction,
            onPressed: acceptAll,
            icon: const Icon(Icons.done_all_rounded),
          ),
      ],
    );
  }
}
