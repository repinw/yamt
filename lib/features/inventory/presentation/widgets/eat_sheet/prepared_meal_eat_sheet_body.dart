import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/hero_tags.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_actions.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_gone_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_amount_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_components_list.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_detail_sections.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_pot_weighing_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/prepared_meal_eat_sheet_texts.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/prepared_meal_split_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Eat page content for a prepared meal.
class PreparedMealEatSheetBody extends ConsumerStatefulWidget {
  /// Creates the prepared meal eat page content.
  const new({
    required this.meal,
    required this.localeName,
    this.initialLoggedAt,
    this.initialMealType,
    this.actions,
    super.key,
  });

  /// Key of the note that "Rest" empties the pot.
  static const restHintKey = Key('prepared_meal_rest_hint');

  /// Key of the meal's nutrition label.
  static const nutritionTableKey = Key('prepared_meal_nutrition_table');

  /// Key of the note that a plan of a meal with open rows is a reminder.
  static const reminderHintKey = Key('prepared_meal_reminder_hint');

  /// Meal to eat.
  final PreparedMeal meal;

  /// Locale the amounts are formatted in.
  final String localeName;

  /// Preselected log time.
  final DateTime? initialLoggedAt;

  /// Preselected meal.
  final MealType? initialMealType;

  /// Meal actions of the Vorrat. With them the page is the meal's detail
  /// page: it lists the ingredients and offers edit, unbundle and throw
  /// away.
  final PreparedMealActions? actions;

  @override
  ConsumerState<PreparedMealEatSheetBody> createState() =>
      _PreparedMealEatSheetBodyState();
}

class _PreparedMealEatSheetBodyState
    extends ConsumerState<PreparedMealEatSheetBody> {
  late final PreparedMealEatSheetControllerProvider _provider =
      preparedMealEatSheetControllerProvider(
        meal: widget.meal,
        localeName: widget.localeName,
        initialLoggedAt: widget.initialLoggedAt,
        initialMealType: widget.initialMealType,
      );
  final _amount = EatSheetTextField();

  PreparedMealEatSheetController get _controller =>
      ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    _syncText(ref.read(_provider));
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider, (_, next) => _syncText(next));
    PreparedMealGoneFlow.closeWhenGone(ref, context, widget.meal.id);
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(_provider);
    // The meal the page shows and logs.
    final meal = state.calculator.meal;
    // The entered portions start from the opened copy, so a meal that was in
    // the pot when the page opened waits for "Gekocht" and a reopen.
    final isInPot = widget.meal.isInPot || meal.isInPot;
    // A meal plans also from the pot, and with open rows as a reminder
    // without kcal; eating it waits for "Gekocht" and every row. A pot
    // cooked while the page is open waits for a reopen, as the entered
    // share would turn into portions.
    final canPlan =
        meal.allows(PreparedMealAction.plan) &&
        widget.meal.isInPot == meal.isInPot;
    final canEat = !isInPot && meal.allows(PreparedMealAction.eat);
    final nutrition = state.nutrition;
    // A nutrient that only some ingredients list is a minimum.
    final facts = nutrition == null
        ? const <NutritionFactsRow>[]
        : nutritionFactsRows(
            context,
            eaten: nutrition.total,
            per100: nutrition.per100,
            listed: nutrition.listed,
            atLeast: nutrition.incomplete,
            unknownEaten: l10n.eatPageMealUnknownValue,
          );
    final imageRef = maybeLocalImageAssetRef(meal.imageAssetId);
    final imageBytes = imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).asData?.value;

    return EatPageScaffold(
      whenControl: EatWhenMenu(
        loggedAt: state.loggedAt,
        today: state.today,
        mealType: state.mealType,
        onDayPicked: _controller.setLoggedDay,
        onMealTypeChanged: _controller.setMealType,
        allowsPlanDays: canPlan,
      ),
      isPlan: state.isPlan,
      // A reminder of a meal with open rows saves no kcal.
      kcal: meal.hasPendingRecipeIngredients ? null : nutrition?.total.kcal,
      confirmButtonKey: const Key('prepared_meal_eat_confirm_button'),
      // A meal in the pot can only be planned, a share of the pot.
      onConfirm: !state.isPotTooLight && (canEat || (canPlan && state.isPlan))
          ? _submit
          : null,
      // On a later day the confirm button plans already.
      onPlan: canPlan && !state.isPotTooLight && !state.isPlan ? _plan : null,
      onPlanDays: _planDays,
      // A pot too light hides Plan; its place stays so the top row keeps its
      // height.
      planHidden: canPlan && state.isPotTooLight && !state.isPlan,
      cancelButtonKey: const Key('prepared_meal_eat_cancel_button'),
      children: [
        EatPageHeader(
          title: meal.name,
          caption: isInPot
              ? l10n.inventoryMealInPot
              : meal.hasPendingRecipeIngredients
              ? l10n.cookedOpenRows(meal.pendingRecipeIngredients.length)
              : l10n.eatPageInStock(state.stockLabel(l10n)),
          imageUrl: meal.imageUrl,
          imageBytes: imageBytes,
          collageImageUrls: [
            for (final component in meal.components) component.imageUrl,
          ],
          imageKey: const Key('prepared_meal_eat_sheet_hero_cover'),
          heroTag: HeroTags.preparedMealImage(meal.id),
          fallbackLetter: inventoryPictureLetter(meal.name),
        ),
        if (nutrition != null)
          EatLabelTable(
            key: PreparedMealEatSheetBody.nutritionTableKey,
            rows: facts,
            // Only a weighed meal has per-100 values: cooking changes the
            // weight of the ingredients.
            per100Header: nutrition.per100 == null
                ? null
                : l10n.caloriesEntryPer100Label(l10n.caloriesUnitGram),
            eatenHeader: state.portionsHeader(l10n),
          ),
        if (meal.potTareWeight case final tare? when canEat)
          EatPotWeighingSection(
            tareWeight: tare,
            netWeight: state.freshPotNetWeight,
            isTooLight: state.isPotTooLight,
            showsReminder: state.calculator.needsPotWeighing(state.today),
            onChanged: _controller.setPotGrossText,
          ),
        EatAmountRuler(
          controller: _amount.controller,
          focusNode: _amount.focusNode,
          unitLabel: state.amountUnit(l10n),
          value: state.amountValue,
          max: state.amountMax,
          step: state.amountStep,
          marks: [
            for (final (index, value) in state.sortedQuickValues)
              EatRulerMark(
                label: state.markLabel(l10n, index, value),
                value: value.toDouble(),
                // Everything left reads back rounded from the field.
                isSelected: index == 0
                    ? state.takesRest
                    : state.amount == value,
                isAccent: index == 0 && state.offersRest,
                onPressed: () => _controller.pickAmount(value),
              ),
          ],
          allowFractionalInput: true,
          hint: state.amountHint(l10n),
          errorText: state.hasAmountError
              ? l10n.preparedMealInvalidPortionsRange
              : null,
          onTextChanged: (text) => _controller.setAmountText(text),
          onSliderChanged: (value) => _controller.pickAmount(value),
          onUnitPressed: state.calculator.canUseGrams
              ? () => _controller.switchMode()
              : null,
        ),
        if (state.offersRest && state.takesRest)
          Text(
            l10n.eatPageRestHint,
            key: PreparedMealEatSheetBody.restHintKey,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: FoodLabelColors.of(context).muted),
          ),
        if (canPlan && meal.hasPendingRecipeIngredients)
          Text(
            l10n.eatPagePlanReminderHint,
            key: PreparedMealEatSheetBody.reminderHintKey,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: FoodLabelColors.of(context).muted),
          ),
        if (widget.actions case final actions?)
          EatMealDetailSections(
            meal: meal,
            actions: actions,
            onSplit: () => _split(meal),
          )
        else if (state.components.isNotEmpty)
          EatComponentsList(
            components: [
              for (final (:component, :amount) in state.components)
                (
                  name: component.name,
                  amount: eatComponentAmount(l10n, amount, component.usedUnit),
                  kcal: null,
                ),
            ],
          ),
      ],
    );
  }

  /// Opens "Anders teilen"; after a split the amount is one portion again.
  Future<void> _split(PreparedMeal meal) async {
    final portions = await showPreparedMealSplitSheet(context, meal: meal);
    if (portions != null && mounted) _controller.resetAmount();
  }

  void _syncText(PreparedMealEatSheetState state) {
    _amount.sync(state.amountText);
  }

  /// Plans the meal at once for the day at the top. The page closes as it
  /// is; showing the day first would rename the main button to "Einplanen".
  void _plan() => _submit(asPlan: true);

  Future<void> _planDays() async {
    final state = ref.read(_provider);
    final meal = state.calculator.meal;
    final days = await showEatPlanDaysSheet(
      context,
      name: meal.name,
      today: state.today,
    );
    if (days != null && mounted) _submit(asPlan: true, planDays: days);
  }

  void _submit({bool asPlan = false, List<DateTime> planDays = const []}) {
    final request = _controller.submit(asPlan: asPlan, planDays: planDays);
    if (request == null) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(request);
  }
}
