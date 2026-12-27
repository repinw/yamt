import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/device/screen_wake_lock.dart';
import 'package:yamt/features/cookbook_new/domain/cooked_pot.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cooked_meal_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_discard_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_save_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_cookbook_switch.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_frame.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_portion_line.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_pot_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_save_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_saved.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_summary.dart';
import 'package:yamt/features/inventory/application/inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_detail_flow.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_gone_flow.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// How long the page waits for a meal that is missing from the stream. A
/// meal saved just now can reach the stream a moment after the page opens.
const _mealArrivalWait = Duration(seconds: 5);

/// "Gekocht": the cook sets the portions of a meal in the pot, picks the
/// pot, and may weigh it. Saving marks the meal as cooked and keeps it in
/// the Vorrat; the "Ins Kochbuch" switch also saves it as a template.
class CookedMealPage extends ConsumerStatefulWidget {
  /// Creates the page for the meal [mealId].
  const new({required this.mealId, super.key});

  /// Key of the message shown when another device cooked the meal.
  static const doneElsewhereKey = ValueKey<String>('cooked-done-elsewhere');

  /// The meal in the pot.
  final String mealId;

  @override
  ConsumerState<CookedMealPage> createState() => _CookedMealPageState();
}

class _CookedMealPageState extends ConsumerState<CookedMealPage> {
  final _grossController = TextEditingController();

  /// The meal's name, made once the meal arrives.
  CookedMealNameController? _name;
  int? _portions;

  /// Pieces or portions as picked; until then the meal's own unit.
  bool? _inPieces;

  /// Whether the cook weighs a combined meal instead of its ingredients' sum.
  var _weighs = false;
  String? _utensilId;
  var _toCookbook = false;

  /// The saved meal and its new recipe while the page asks for a photo.
  ({PreparedMeal meal, String recipeId})? _saved;

  late final Timer _arrivalTimer;
  late final ScreenWakeLock _wakeLock;

  /// Whether a missing meal counts as not found instead of not arrived yet.
  var _waitedForMeal = false;

  /// Whether the cook discards the meal, so its leaving the Vorrat does not
  /// count as gone.
  var _discarding = false;

  /// Whether this page saves the meal, so its leaving the pot is no news.
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _wakeLock = ref.read(screenWakeLockProvider)..acquire();
    _grossController.addListener(() => setState(() {}));
    _arrivalTimer = Timer(
      _mealArrivalWait,
      () => setState(() => _waitedForMeal = true),
    );
  }

  @override
  void dispose() {
    _arrivalTimer.cancel();
    _grossController.dispose();
    _name?.dispose();
    _wakeLock.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Saved, nothing that happens to the meal closes the page.
    if (_saved case (:final meal, :final recipeId)) {
      return CookedMealSaved(meal: meal, recipeId: recipeId);
    }
    final l10n = AppLocalizations.of(context)!;
    if (!_discarding) {
      PreparedMealGoneFlow.closeWhenGone(ref, context, widget.mealId);
    }
    PreparedMealGoneFlow.closeWhenOutOfPot(
      ref,
      context,
      widget.mealId,
      message: l10n.cookedDoneElsewhere,
      // Saved counts too: this listener lasts until the next frame, and the
      // change of the save itself can arrive before it.
      unless: () => _saving || _saved != null,
      key: CookedMealPage.doneElsewhereKey,
    );
    final mealAsync = ref.watch(livePreparedMealProvider(widget.mealId));
    final isSaving = ref
        .watch(cookedMealControllerProvider(widget.mealId))
        .isLoading;

    return CookedMealFrame(
      meal: mealAsync,
      waitedForMeal: _waitedForMeal,
      discardable: !isSaving && !_discarding,
      onDiscard: () => unawaited(_discard()),
      builder: (meal) => _body(context, meal, isSaving: isSaving),
    );
  }

  /// Discards the meal, gives its foods back, and closes the page.
  Future<void> _discard() async {
    final gone = await CookedMealDiscardFlow.discard(
      context: context,
      ref: ref,
      mealId: widget.mealId,
      onConfirmed: () => setState(() => _discarding = true),
    );
    if (!mounted) {
      return;
    }
    if (gone) {
      context.pop();
    } else if (_discarding) {
      setState(() => _discarding = false);
    }
  }

  Widget _body(
    BuildContext context,
    PreparedMeal meal, {
    required bool isSaving,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final name = _name ??= CookedMealNameController(meal.name);
    final portions = _portions ?? meal.totalPortions;
    final inPieces = _inPieces ?? meal.isServedInPieces;
    final utensilsAsync = ref.watch(kitchenUtensilListProvider);
    final utensils = utensilsAsync.value ?? const <KitchenUtensil>[];
    final utensil = utensils.firstWhereOrNull((item) => item.id == _utensilId);
    final ingredientsWeight = meal.isCombined && !_weighs
        ? meal.ingredientsGrams
        : null;
    final pot = CookedPot(
      // The section hides the scale for pieces and without a pot to pick.
      grossInput: inPieces || utensilsAsync.hasError || utensils.isEmpty
          ? ''
          : _grossController.text,
      tareWeight: utensil?.weightGrams,
      portions: portions,
      totalKcal: meal.totalKcal,
      ingredientsWeight: inPieces ? null : ingredientsWeight,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            children: [
              CookedMealSummary(
                meal: meal,
                nameController: name,
                onFill: () => unawaited(
                  PreparedMealDetailFlow.open(
                    context: context,
                    ref: ref,
                    meal: meal,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              CookedMealPotSection(
                portions: portions,
                onPortionsChanged: (value) => setState(() => _portions = value),
                inPieces: inPieces,
                onInPiecesChanged: (value) => setState(() => _inPieces = value),
                ingredientsWeight: ingredientsWeight,
                onWeigh: () => setState(() => _weighs = true),
                utensils: utensils,
                utensilsFailed: utensilsAsync.hasError,
                utensilId: utensil?.id,
                onUtensilChanged: (id) => setState(() => _utensilId = id),
                grossController: _grossController,
                result: switch (pot.netWeight) {
                  final grams? => l10n.cookedNetWeight(grams),
                  null when pot.needsUtensil => l10n.cookedNeedsUtensil,
                  null when pot.isTooLight => l10n.cookedTooLight,
                  null => '',
                },
              ),
              const SizedBox(height: AppSpacing.md),
              CookedMealPortionLine(pot: pot, inPieces: inPieces),
              const SizedBox(height: AppSpacing.xxl),
              CookedMealCookbookSwitch(
                value: _toCookbook,
                onChanged: (value) => setState(() => _toCookbook = value),
              ),
            ],
          ),
        ),
        CookedMealSaveBar(
          onSave: isSaving || pot.needsUtensil || pot.isTooLight
              ? null
              : () {
                  _saving = true;
                  unawaited(
                    CookedMealSaveFlow.save(
                          context: context,
                          ref: ref,
                          meal: meal,
                          portions: portions,
                          servedInPieces: inPieces,
                          toCookbook: _toCookbook,
                          tareWeight: pot.weighedTare,
                          netWeight: pot.netWeight,
                          name: name.changedName,
                        )
                        .then((asks) {
                          if (mounted && asks != null) {
                            setState(() => _saved = asks);
                          }
                        })
                        .whenComplete(() => _saving = false),
                  );
                },
          onDiscard: isSaving || _saving || _discarding
              ? null
              : () => unawaited(_discard()),
        ),
      ],
    );
  }
}
