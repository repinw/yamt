import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_heading.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_empty_line.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_image_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_kcal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_opened.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_unfold_scroll.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One meal time as a block of the view "Balken": the heading and the thick
/// kcal bar open the meal page; the image row opens the meal's rows in its
/// place and scrolls them into view; a meal time with nothing in it is one
/// line.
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
  void didUpdateWidget(DiaryMealBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An emptied meal time closes, so a food added later shows closed.
    if (widget.group.section.isEmpty) {
      _open = false;
    }
  }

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

  /// Lets [child] change its height softly, unless the system asks for less
  /// motion: then it only carries the key that [_reveal] measures, because an
  /// animation without a duration would end inside its own layout.
  Widget _sized(BuildContext context, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return KeyedSubtree(key: _sizeKey, child: child);
    }
    return AnimatedSize(
      key: _sizeKey,
      duration: AppMealView.unfold,
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final section = group.section;
    final meal = section.mealType;
    final l10n = AppLocalizations.of(context)!;
    final name = meal.localizedName(l10n);
    final hasRows =
        section.entries.isNotEmpty || section.plannedEntries.isNotEmpty;
    if (!hasRows) {
      return Column(
        key: DiaryMealBarKeys.block(meal),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DiaryMealEmptyLine(
            meal: meal,
            name: name,
            target: group.targetKcal?.round(),
            onOpen: group.onOpen,
          ),
        ],
      );
    }
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final kcal = section.barKcal(withOpenPlans: group.countsOpenPlans);
    final macros = section.headingMacros(withOpenPlans: group.countsOpenPlans);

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
                  trailing: KeyedSubtree(
                    key: DiaryMealBarKeys.macroLine(meal),
                    child: DiaryMacroSummary(
                      protein: macros.protein,
                      carbs: macros.carbs,
                      fat: macros.fat,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.tight),
                DiaryMealKcalBar(
                  keys: DiaryMealKcalBarKeys.ofMeal(meal),
                  eaten: kcal.eaten.round(),
                  planned: kcal.planned.round(),
                  target: group.targetKcal?.round(),
                  format: numberFormat.format,
                  overIsMiss: group.overIsMiss,
                ),
              ],
            ),
          ),
        ),
        _sized(
          context,
          _open
              ? KeyedSubtree(
                  key: _rowsKey,
                  child: DiaryMealOpened(group: group, onClose: _toggle),
                )
              : DiaryMealImageRow(
                  meal: meal,
                  label: name,
                  eaten: [
                    for (final entryGroup in section.entryGroups)
                      entryGroup.combined,
                  ],
                  plans: section.plannedEntries,
                  onTap: _toggle,
                ),
        ),
      ],
    );
  }
}
