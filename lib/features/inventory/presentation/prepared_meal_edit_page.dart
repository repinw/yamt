import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rows.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_combine_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_combine_pick_page.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_portions_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/prepared_meal_edit_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/prepared_meal_edit_rows_box.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/prepared_meal_image_picker_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the editor of [meal]. Returns what to save, or null when the user
/// closes it.
Future<PreparedMealEditResult?> showPreparedMealEditPage(
  BuildContext context, {
  required PreparedMeal meal,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<PreparedMealEditResult>(
      fullscreenDialog: true,
      builder: (_) => PreparedMealEditPage(meal: meal),
    ),
  );
}

/// Meal editor, drawn like the eat page: picture and name, the ingredients
/// with their amounts, the rows no food fills, more foods from the stock, the
/// portions and the nutrition table of the edited meal.
///
/// Removing an ingredient only takes its food out: its row shows as open
/// and stays on the meal. An open or ignored row's x deletes the row.
/// Once portions are eaten, only the name and the picture can change.
class PreparedMealEditPage extends ConsumerStatefulWidget {
  /// Creates the editor.
  const new({required this.meal, super.key});

  /// Key of the save button.
  static const saveKey = Key('prepared_meal_edit_save');

  /// Key of the link that adds foods from the stock.
  static const addKey = Key('prepared_meal_edit_add');

  /// Key of the x that takes a food of the Vorrat item [itemId] out. A meal
  /// can hold one item as several foods: [occurrence] counts them in the
  /// order of the rows, from 0.
  static ValueKey<String> removeKey(String itemId, {int occurrence = 0}) =>
      ValueKey<String>(
        occurrence == 0
            ? 'prepared_meal_edit_remove_$itemId'
            : 'prepared_meal_edit_remove_$itemId#$occurrence',
      );

  /// The meal.
  final PreparedMeal meal;

  @override
  ConsumerState<PreparedMealEditPage> createState() =>
      _PreparedMealEditPageState();
}

class _PreparedMealEditPageState extends ConsumerState<PreparedMealEditPage>
    with PreparedMealImagePickerStateMixin<PreparedMealEditPage> {
  late final _name = TextEditingController(text: widget.meal.name);
  late int _portions = widget.meal.totalPortions;
  late List<PreparedMealEditRow> _rows;
  late final List<PreparedMealEditRow> _openedRows;
  List<String> _deletedRows = const <String>[];
  // What each removed row's Vorrat item could give a row that joins again.
  Map<String, int> _reach = const {};
  late int _nextRowId = _meal.components.length;
  int? _openId;
  var _imageChanged = false;
  Uint8List? _imageBytes;

  PreparedMeal get _meal => widget.meal;

  /// Whether the editor differs from what it opened with. Spaces around the
  /// name do not count: the save trims it.
  bool get _isDirty =>
      _name.text.trim() != _meal.name ||
      _portions != _meal.totalPortions ||
      // A photo added and removed again leaves the image as it was.
      _imageBytes != null ||
      (_imageChanged && _meal.imageUrl != null) ||
      _deletedRows.isNotEmpty ||
      !_rows.hasSameAmountsAs(_openedRows);

  bool get _isLocked => !_meal.allows(PreparedMealAction.editIngredients);

  @override
  void initState() {
    super.initState();
    final items = ref.read(inventoryItemsProvider).value ?? [];
    _rows = [
      for (final (index, component) in _meal.components.indexed)
        PreparedMealEditRow.ofComponent(
          component,
          index: index,
          available: _available(items, component.inventoryItemId),
        ),
    ];
    _openedRows = _rows;
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final imageRef = maybeLocalImageAssetRef(_meal.imageAssetId);
    final storedBytes = imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).value;
    final imageBytes = _imageChanged ? _imageBytes : storedBytes;
    final nutrition = EatMealNutrition.combine([
      for (final row in _rows) row.food,
    ], grams: _meal.editedWholeWeight(_portions));
    // The rows the meal keeps: removed foods open theirs again. The save
    // pairs the same inputs with the foods the same way.
    final inputs = [for (final row in _rows) row.input];
    final rowsMeal = _meal.withEditedInputs(
      inputItemIds: [for (final input in inputs) input.itemId],
      pinned: [for (final input in inputs) input.componentIndex],
      added: [for (final input in inputs) input.isNewFood],
      deletedRows: _deletedRows,
    );
    final keepsIngredients =
        _rows.isNotEmpty ||
        rowsMeal.hasPendingRecipeIngredients ||
        (_meal.components.isEmpty &&
            !_meal.hasPendingRecipeIngredients &&
            _deletedRows.isEmpty);
    final canSave = _name.text.trim().isNotEmpty && keepsIngredients;

    return AppLeaveGuard(
      isDirty: _isDirty,
      title: l10n.commonDiscardChangesQuestion,
      consequence: l10n.preparedMealEditDiscardConsequence,
      child: EatPageScaffold(
        whenControl: const SizedBox.shrink(),
        kcal: nutrition.total.kcal,
        confirmButtonKey: PreparedMealEditPage.saveKey,
        confirmLabel: l10n.productEditorSaveAction,
        onConfirm: canSave ? _save : null,
        confirmHint: keepsIngredients
            ? null
            : l10n.preparedMealEmptyIngredientsMessage,
        cancelButtonKey: const Key('prepared_meal_edit_close'),
        children: [
          PreparedMealEditHeader(
            nameController: _name,
            imageUrl: _imageChanged ? null : _meal.imageUrl,
            imageBytes: imageBytes,
            collageImageUrls: [for (final row in _rows) row.imageUrl],
            fallbackLetter: inventoryPictureLetter(_name.text),
            icon: ref.watch(
              itemIconsProvider.select(
                (known) => known.shownIcon(_name.text, null),
              ),
            ),
            hasPicture:
                imageBytes != null ||
                (!_imageChanged && _meal.imageUrl != null),
            supportsCamera: supportsPreparedMealCamera,
            onPickImage: _pickImage,
            onClearImage: () => setState(() {
              _imageBytes = null;
              _imageChanged = true;
            }),
          ),
          if (_isLocked)
            Text(
              l10n.preparedMealEditLockedHint,
              key: const Key('prepared_meal_edit_locked_hint'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.muted),
            ),
          PreparedMealEditRowsBox(
            rows: _rows,
            openRowId: _openId,
            isLocked: _isLocked,
            openRows: rowsMeal.pendingRecipeIngredients,
            ignoredRows: rowsMeal.ignoredPendingRecipeIngredients,
            onToggle: (id) =>
                setState(() => _openId = _openId == id ? null : id),
            onRemove: _remove,
            onAmountChanged: _setAmount,
            onDeleteRow: _deleteRow,
            onAdd: _add,
          ),
          if (!_isLocked)
            EatMealPortionsRow(
              portions: _portions,
              onChanged: (portions) => setState(() => _portions = portions),
            ),
          EatMealTable(meal: nutrition, portions: _portions),
        ],
      ),
    );
  }

  void _remove(int rowId) {
    final removed = _rows.firstWhere((row) => row.id == rowId);
    setState(() {
      _openId = null; // The limit of an open row of the same item changes.
      _rows = _rows.withoutRow(rowId);
      _reach = {..._reach, removed.itemId: removed.stockReach};
    });
  }

  void _deleteRow(String row) {
    setState(() => _deletedRows = [..._deletedRows, row]);
  }

  void _setAmount(int rowId, int amount) {
    setState(() => _rows = _rows.withAmountAt(rowId, amount));
  }

  /// Picks more foods from the stock; each joins with its default amount.
  Future<void> _add() async {
    final items = ref.read(inventoryItemsProvider).value ?? [];
    final picked = await showInventoryCombinePickPage(
      context,
      candidates: inventoryMealCandidates(
        items,
        taken: {for (final row in _rows) row.itemId},
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _rows = [
        ..._rows,
        for (final item in picked)
          if (defaultMealFoodAmount(item) case final amount?)
            ?PreparedMealEditRow.ofItem(
              item,
              amount,
              _nextRowId++,
              reach: _reach[item.id],
            ),
      ];
    });
  }

  Future<void> _pickImage(PreparedMealImageSource source) {
    return pickPreparedMealImage(
      source: source,
      onPicked: (bytes) {
        _imageBytes = bytes;
        _imageChanged = true;
      },
    );
  }

  void _save() {
    Navigator.of(context).pop(
      PreparedMealEditResult(
        name: _name.text.trim(),
        imageChanged: _imageChanged,
        imageBytes: _imageBytes,
        totalPortions: _portions,
        items: [for (final row in _rows) row.input],
        deletedRows: _deletedRows,
      ),
    );
  }

  static int _available(List<InventoryItem> items, String itemId) {
    final item = items.firstWhereOrNull((item) => item.id == itemId);
    return item == null ? 0 : consumableInventoryAmount(item) ?? 0;
  }
}
