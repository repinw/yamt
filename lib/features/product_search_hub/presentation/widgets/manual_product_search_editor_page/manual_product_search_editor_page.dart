import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_add_quick_eat_config.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_editor_page/'
    'manual_product_search_editor_actions.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_editor_page/'
    'manual_product_search_editor_form_view.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_editor_page/'
    'manual_product_search_editor_support.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Full manual product editor for product details and nutrition input.
class InventoryReceiptManualProductEditorPage extends ConsumerStatefulWidget {
  /// Creates a manual product editor page.
  const new({
    required this.config,
    required this.showEatImmediatelyOption,
    required this.initialAction,
    this.quickEatConfig = InventoryManualAddQuickEatConfig.standard,
    this.showActionSelector = true,
    this.initialRecentItem,
    this.initialInfoMessage,
    this.isEdit = false,
    this.isReopened = false,
    super.key,
  });

  /// Product search configuration.
  final InventoryReceiptManualProductConfig config;

  /// Quick-eat settings.
  final InventoryManualAddQuickEatConfig quickEatConfig;

  /// Whether the user can complete the flow as an immediate eat action.
  final bool showEatImmediatelyOption;

  /// Initially selected save action.
  final InventoryReceiptManualProductAction initialAction;

  /// Whether the form should show the action selector.
  final bool showActionSelector;

  /// Optional recent item to apply after mount.
  final InventoryItem? initialRecentItem;

  /// Optional message shown when the editor opens.
  final String? initialInfoMessage;

  /// Whether the editor changes a food the user already has or picked,
  /// instead of creating one. Its button then says "Änderungen speichern"
  /// once something changed, and "Fertig" before, which only closes.
  final bool isEdit;

  /// Whether the form comes back after its food's page was closed. What the
  /// user entered before is then input to lose, so leaving always asks (K55).
  final bool isReopened;

  @override
  ConsumerState<InventoryReceiptManualProductEditorPage> createState() =>
      _InventoryReceiptManualProductEditorPageState();
}

class _InventoryReceiptManualProductEditorPageState
    extends ConsumerState<InventoryReceiptManualProductEditorPage> {
  bool _didBindProviderState = false;
  bool _didScheduleInitialRecentItem = false;
  late InventoryReceiptManualProductAction _selectedAction =
      widget.initialAction;
  late bool _showActionSelector = widget.showActionSelector;

  InventoryReceiptManualProductControllerProvider get _provider =>
      inventoryReceiptManualProductControllerProvider(widget.config);

  ManualProductPhotoControllerProvider get _photoProvider =>
      manualProductPhotoControllerProvider(widget.config);

  InventoryReceiptManualProductController get _controller =>
      ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    if (widget.quickEatConfig.quickEatOnly) {
      _selectedAction = InventoryReceiptManualProductAction.eatNow;
    }
    scheduleEditorInitialInfoMessage(
      message: widget.initialInfoMessage,
      isMounted: () => mounted,
      context: context,
      actionBuilder: () => buildEditorInitialInfoAction(
        context: context,
        onTakeNutritionTablePhoto: _onTakeNutritionTablePhoto,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didBindProviderState) {
      return;
    }
    _didBindProviderState = true;
    if (!_didScheduleInitialRecentItem) {
      _didScheduleInitialRecentItem = true;
      scheduleEditorInitialRecentItem(
        recentItem: widget.initialRecentItem,
        isMounted: () => mounted,
        onApplyRecentItem: _controller.openWithRecentItem,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(_provider);
    final photoState = ref.watch(_photoProvider);
    // An edit without changes has nothing to save; its button only closes.
    final isDone = widget.isEdit && !state.isChanged && !photoState.hasPhoto;
    final canSave =
        isDone ||
        (!photoState.isBusy &&
            canSaveManualProduct(
              state: state,
              selectedAction: _selectedAction,
            ));

    return AppLeaveGuard(
      isDirty: widget.isReopened || state.isChanged || photoState.hasPhoto,
      title: widget.isEdit
          ? l10n.commonDiscardChangesQuestion
          : l10n.productEditorDiscardNewQuestion,
      consequence: widget.isEdit
          ? l10n.productEditorDiscardChangesConsequence
          : l10n.productEditorDiscardNewConsequence,
      child: ManualProductSearchEditorFormView(
        state: state,
        controller: ref.watch(_provider.notifier),
        quickEatConfig: widget.quickEatConfig,
        selectedAction: _selectedAction,
        showActionSelector: _showActionSelector,
        showEatImmediatelyOption: widget.showEatImmediatelyOption,
        imageUrl: normalizeProductImageUrl(
          widget.config.item.imageUrl ?? state.matchedProduct?.imageUrl,
        ),
        photoState: photoState,
        canSave: canSave,
        onScanBarcode: () => unawaited(_openBarcodeScanner()),
        onTakeFrontPhoto: _onTakeFrontPhoto,
        onTakeNutritionTablePhoto: _onTakeNutritionTablePhoto,
        onNoBarcodeChanged: (value) =>
            _controller.updateHasNoBarcode(value: value),
        onActionChanged: (action) => setState(() => _selectedAction = action),
        onSave: isDone ? _closePage : _onSave,
        confirmLabel: !widget.isEdit
            ? (widget.quickEatConfig.replaces
                  ? l10n.productSearchReplaceAction
                  : null)
            : isDone
            ? l10n.productEditorDoneAction
            : l10n.productEditorSaveChangesAction,
      ),
    );
  }

  void _onTakeFrontPhoto() {
    unawaited(
      takeEditorFrontPhoto(
        photos: ref.read(_photoProvider.notifier),
        context: context,
        onShowSnackBar: _showSnackBar,
      ),
    );
  }

  void _onTakeNutritionTablePhoto() {
    unawaited(
      takeEditorNutritionTablePhoto(
        photos: ref.read(_photoProvider.notifier),
        context: context,
        onShowSnackBar: _showSnackBar,
      ),
    );
  }

  void _onSave() {
    // The upload can fail after the page closed, so the snack bar goes to
    // the app's messenger.
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    unawaited(
      executeEditorSave(
        ref: ref,
        config: widget.config,
        controller: _controller,
        selectedAction: _selectedAction,
        isMounted: () => mounted,
        onPhotosNotSaved: () => messenger.showAppSnackBar(
          l10n.productEditorPhotosNotSaved,
          tone: AppSnackBarTone.error,
        ),
        onPhotosQueued: () => messenger.showAppSnackBar(
          l10n.photoUploadQueued,
          tone: AppSnackBarTone.info,
        ),
        onClosePage: _closePage,
      ),
    );
  }

  Future<void> _openBarcodeScanner() => launchEditorBarcodeScanner(
    context: context,
    quickEatConfig: widget.quickEatConfig,
    config: widget.config,
    controller: _controller,
    showEatImmediatelyOption: widget.showEatImmediatelyOption,
    onApplyAction: _apply,
    onShowSnackBar: _showSnackBar,
    onClosePage: _closePage,
  );

  void _apply(InventoryReceiptManualProductAction action, VoidCallback apply) {
    if (mounted) {
      setState(() {
        _selectedAction = action;
        _showActionSelector = false;
      });
      apply();
    }
  }

  void _showSnackBar(String message, {AppSnackBarAction? action}) =>
      showEditorSnackBar(
        context,
        message,
        tone: AppSnackBarTone.error,
        action: action,
      );

  void _closePage<T extends Object?>([T? result]) =>
      popManualProductSearchPage(context, result);
}
