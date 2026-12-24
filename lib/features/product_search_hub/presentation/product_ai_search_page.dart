import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_add_quick_eat_config.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_chip.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'food_estimate_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'food_estimate_photo_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'food_estimate_result_page.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_ai_search_result.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'food_estimate_photo_input.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// AI food creation: photos and/or a description go to the AI, and the
/// estimate opens on the eat page.
class ManualProductAiSearchPage extends ConsumerStatefulWidget {
  /// Creates the page.
  const new({
    required this.item,
    super.key,
    this.initialPrompt = '',
    this.quickEatConfig = InventoryManualAddQuickEatConfig.standard,
    this.initialAction = InventoryReceiptManualProductAction.addToInventory,
    this.offersEatInstead = false,
    this.reestimates = false,
    this.onResult,
  });

  /// Key of the analyze button.
  static const analyzeKey = Key('food_estimate_analyze_button');

  /// Key of the description field.
  static const descriptionKey = Key('food_estimate_description_field');

  /// Key of the button that dictates the description.
  static const voiceKey = Key('food_estimate_voice_button');

  /// Base item to build from.
  final InventoryItem item;

  /// Quick-eat settings.
  final InventoryManualAddQuickEatConfig quickEatConfig;

  /// Initial description.
  final String initialPrompt;

  /// Whether the result is logged or goes to the Vorrat.
  final InventoryReceiptManualProductAction initialAction;

  /// Whether the Vorrat estimate offers to eat the food instead, or to plan
  /// it from the Vorrat.
  final bool offersEatInstead;

  /// Whether [item], a stored AI food, is estimated again: the page starts
  /// from its description and photos, and the result takes it over (#763).
  final bool reestimates;

  /// Receives the chosen food in place of popping the page's route, when the
  /// page is the content of another route.
  final ValueChanged<ManualProductAiSearchResult>? onResult;

  @override
  ConsumerState<ManualProductAiSearchPage> createState() =>
      _ManualProductAiSearchPageState();
}

class _ManualProductAiSearchPageState
    extends ConsumerState<ManualProductAiSearchPage> {
  // A stored AI food starts from its description and photos (#763).
  late final SavedFoodEstimate? _saved = widget.reestimates
      ? widget.item.productSnapshot.aiEstimate
      : null;
  late final String _openedText = widget.initialPrompt.isEmpty
      ? _saved?.description ?? ''
      : widget.initialPrompt;
  late final int _openedStoredPhotos =
      _saved?.photoUrls.take(foodEstimateMaxPhotos).length ?? 0;
  late final _description = TextEditingController(text: _openedText)
    ..addListener(() => setState(() {}));
  final _voice = TextVoiceSearchController();
  late final VoiceSearchService _voiceService;

  @override
  void initState() {
    super.initState();
    _voiceService = ref.read(voiceSearchServiceProvider);
    if (_saved case final saved?) {
      // Riverpod refuses changes while the page mounts.
      unawaited(
        Future.microtask(
          () => ref
              .read(foodEstimateControllerProvider.notifier)
              .loadStoredPhotos(saved.photoUrls),
        ),
      );
    }
  }

  @override
  void dispose() {
    _voice.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Whether the page holds a description, a photo added, or a stored photo
  /// removed that differs from what it opened with.
  bool _isDirty(FoodEstimateState state) {
    if (_description.text.trim() != _openedText.trim()) return true;
    if (state.isLoadingPhotos) return false;
    final stored =
        state.photos.where((photo) => photo.address != null).length +
        state.keptAddresses.length;
    return state.photos.any((photo) => photo.address == null) ||
        stored != _openedStoredPhotos;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(foodEstimateControllerProvider);
    final isLoading = state.estimate.isLoading;
    final hasInput =
        state.photos.isNotEmpty || _description.text.trim().isNotEmpty;
    final error = state.estimate.error;

    return AppLeaveGuard(
      isDirty: _isDirty(state),
      title: l10n.foodEstimateDiscardQuestion,
      consequence: l10n.foodEstimateDiscardConsequence,
      child: EatPageScaffold(
        whenControl: const SizedBox.shrink(),
        kcal: null,
        confirmLabel: isLoading
            ? l10n.foodEstimateAnalyzing
            : l10n.foodEstimateAnalyze,
        confirmButtonKey: ManualProductAiSearchPage.analyzeKey,
        onConfirm: hasInput && !isLoading && !state.isLoadingPhotos
            ? () => unawaited(_analyze())
            : null,
        cancelButtonKey: const Key('food_estimate_close_button'),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                l10n.foodEstimateHeadline,
                style: textTheme.displaySmall?.copyWith(color: colors.ink),
              ),
              Text(
                l10n.foodEstimateHint,
                style: textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
            ],
          ),
          FoodEstimatePhotoInput(
            photos: [for (final photo in state.photos) photo.bytes],
            canAddPhoto: state.canAddPhoto,
            onCamera: isLoading ? null : () => _addPhotos(fromCamera: true),
            onGallery: isLoading || !state.canAddPhoto
                ? null
                : () => _addPhotos(fromCamera: false),
            onRemove: (index) => ref
                .read(foodEstimateControllerProvider.notifier)
                .removePhoto(index),
          ),
          TextVoiceSearchBar(
            controller: _description,
            fieldKey: ManualProductAiSearchPage.descriptionKey,
            voiceButtonKey: ManualProductAiSearchPage.voiceKey,
            label: l10n.foodEstimateDescriptionLabel,
            hintText: l10n.foodEstimateDescriptionHint,
            enabled: !isLoading,
            voiceSearchService: _voiceService,
            voiceSearchController: _voice,
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final phrase in [
                l10n.foodEstimateChipLargePortion,
                l10n.foodEstimateChipRestaurant,
                l10n.foodEstimateChipHomemade,
                l10n.foodEstimateChipHalfEaten,
              ])
                EatChip(
                  label: phrase,
                  isSelected: false,
                  onPressed: () => _appendPhrase(phrase),
                ),
            ],
          ),
          if (error != null)
            Text(
              switch (error) {
                FoodEstimateNotFoodException() => l10n.foodEstimateNotFood,
                FoodEstimateUnclearException() => l10n.foodEstimateUnclear,
                _ => l10n.foodEstimateFailed,
              },
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }

  void _appendPhrase(String phrase) {
    final text = _description.text.trim();
    _description.text = text.isEmpty ? phrase : '$text, $phrase';
  }

  void _addPhotos({required bool fromCamera}) {
    unawaited(
      ref
          .read(foodEstimateControllerProvider.notifier)
          .addPhotos(fromCamera: fromCamera),
    );
  }

  Future<void> _analyze() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await _voice.stopVoiceSearchIfNeeded();
    if (!mounted) return;
    final description = _description.text;
    final estimate = await ref
        .read(foodEstimateControllerProvider.notifier)
        .analyze(description);
    if (estimate == null || !mounted) return;

    final quickEat = widget.quickEatConfig;
    final loggedAt = quickEat.preselectedLoggedAt ?? ref.read(clockProvider)();
    final photos = ref.read(foodEstimateControllerProvider).photos;
    final result = await Navigator.of(context, rootNavigator: true)
        .push<ManualProductAiSearchResult>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => FoodEstimateResultPage(
              estimate: estimate,
              baseItem: widget.item,
              eatsNow:
                  quickEat.quickEatOnly ||
                  widget.initialAction ==
                      InventoryReceiptManualProductAction.eatNow,
              description: description,
              offersEatInstead: widget.offersEatInstead,
              initialLoggedAt: loggedAt,
              initialMealType:
                  quickEat.preselectedMealType ??
                  MealType.defaultForDateTime(loggedAt),
              imageBytes: photos.isEmpty ? null : photos.first.bytes,
              takesOver: _saved != null,
              collects: quickEat.collects,
              replaces: quickEat.replaces,
              offersMore: quickEat.offersMore,
            ),
          ),
        );
    if (result == null || !mounted) return;
    final saved = await withSavedFoodPhotos(context, ref, result);
    if (!mounted) return;
    final onResult = widget.onResult;
    if (onResult != null) {
      onResult(saved);
      return;
    }
    popManualProductSearchPage(context, saved);
  }
}
