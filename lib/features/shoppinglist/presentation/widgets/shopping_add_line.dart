import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_offer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_revert.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_quick_entry.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_view.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_shelf_choices_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_suggestion_views.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_add_hit_rows.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// An entry the line added: its id tells labels with the same text apart.
typedef _Added = ({int id, String label, ShoppingListRevert revert});

enum _Failure { add, takeBack }

/// The open add line: the hits above the input, the entries added since it
/// opened as "+ Bananen" above the input, and a cross that closes it. It
/// stays open after each add. A comma ends an item, Enter ends the last one;
/// each puts the first hit of the search on the list, or the text as typed
/// when nothing is known by that name. The products in [suggestions] are
/// offered as hits.
class ShoppingAddLine extends ConsumerStatefulWidget {
  /// Creates the line.
  const new({
    required this.suggestions,
    required this.hitsMaxHeight,
    required this.onClose,
    super.key,
  });

  /// Products a later feature suggests.
  final List<ShoppingSuggestion> suggestions;

  /// Most height the hits take.
  final double hitsMaxHeight;

  /// Closes the line.
  final VoidCallback onClose;

  @override
  ConsumerState<ShoppingAddLine> createState() => _ShoppingAddLineState();
}

class _ShoppingAddLineState extends ConsumerState<ShoppingAddLine> {
  final _field = TextEditingController();
  final _focus = FocusNode();

  /// What this line added, newest first, each with the way back.
  final _added = <_Added>[];
  var _nextId = 0;
  var _queue = Future<void>.value();
  _Failure? _failure;

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Runs [action] after the ones before it, so fast typing loses none.
  void _enqueue(Future<void> Function() action) => _queue = _queue.then((_) {
    // A line that is closed meanwhile has no one left to tell.
    if (mounted) return action();
  });

  /// Commits every item before the last comma of a typed text and leaves
  /// the rest in the input.
  TextEditingValue _endItems(TextEditingValue value) {
    final parts = value.text.split(',');
    final rest = parts.removeLast().trimLeft();
    parts.forEach(_commit);
    return TextEditingValue(
      text: rest,
      selection: TextSelection.collapsed(offset: rest.length),
    );
  }

  void _commit(String text) {
    final entry = parseShoppingQuickEntry(text);
    if (entry.text.isEmpty) return;
    _enqueue(() async {
      final pick = shoppingAddPick(entry.text, _offerFor(entry.text));
      if (pick != null) {
        await _add(pick.name, pick.brand, entry.quantity, pick.plannedFor);
      }
    });
  }

  void _submit() {
    final text = _field.text;
    _field.clear();
    _commit(text);
    _focus.requestFocus();
  }

  ShoppingAddOffer _offerFor(String text) => shoppingAddOffer(
    text,
    items: ref.read(shoppingAddTargetItemsProvider),
    suggestions: widget.suggestions,
    catalog: shoppingCatalogIn(Localizations.localeOf(context).languageCode),
    choices: ref.read(shoppingShelfChoicesControllerProvider).value ?? const {},
  );

  Future<void> _add(
    String name,
    String? brand,
    int quantity,
    ShoppingPlannedMeal? plannedFor,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final label = quantity > 1
        ? l10n.shoppingListCartEntry(quantity, name)
        : name;
    final revert = await ref
        .read(shoppingListControllerProvider.notifier)
        .addItemWithRevert(
          name: name,
          brand: brand,
          plannedFor: plannedFor,
          quantity: quantity,
          isPrivate: ref.read(shoppingListScopeControllerProvider).addsPrivate,
        );
    if (!mounted) return;
    setState(() {
      _failure = revert == null ? _Failure.add : null;
      if (revert != null) {
        _added.insert(0, (id: _nextId++, label: label, revert: revert));
      }
    });
  }

  /// Takes [added] back, and with it every newer addition to the same entry,
  /// so that no newer change is lost.
  void _takeBack(_Added added) => _enqueue(() async {
    final chain = [
      for (final index in shoppingListRevertChain([
        for (final added in _added) added.revert,
      ], _added.indexOf(added)))
        _added[index],
    ];
    final reverted = await ref
        .read(shoppingListControllerProvider.notifier)
        .revertAll([for (final added in chain) added.revert]);
    if (!mounted) return;
    setState(() {
      _failure = reverted ? null : _Failure.takeBack;
      if (reverted) _added.removeWhere(chain.contains);
    });
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entry = parseShoppingQuickEntry(_field.text);
    final offer = ref.watch(
      shoppingAddOfferForProvider(
        text: entry.text,
        languageCode: Localizations.localeOf(context).languageCode,
        suggestions: ShoppingSuggestionList(widget.suggestions),
      ),
    );
    return Material(
      key: ShoppingListPageKeys.addLine,
      color: theme.colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: widget.hitsMaxHeight),
              child: ShoppingAddHitRows(
                offer: offer,
                typedText: entry.text,
                quantity: entry.quantity,
                onAdd: (name, brand, {plannedFor}) {
                  _field.clear();
                  _enqueue(() => _add(name, brand, entry.quantity, plannedFor));
                  _focus.requestFocus();
                  setState(() {});
                },
              ),
            ),
          ),
          if (_added.isNotEmpty) _addedRow(l10n, theme),
          _inputRow(l10n, entry),
        ],
      ),
    );
  }

  Widget _addedRow(AppLocalizations l10n, ThemeData theme) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xs,
      AppSpacing.lg,
      0,
    ),
    child: Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final added in _added)
          Tooltip(
            message: l10n.shoppingAddTakeBackAction(added.label),
            child: Material(
              key: ShoppingListPageKeys.addSheetAdded(added.id),
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              clipBehavior: Clip.antiAlias,
              child: AppInkWell(
                onTap: () => _takeBack(added),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Text(
                    l10n.shoppingAddedLabel(added.label),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _inputRow(AppLocalizations l10n, ShoppingQuickEntry entry) => Padding(
    // Keyed, so that the input keeps its keyboard when a row comes above it.
    key: const ValueKey('shopping_list_add_line_input'),
    padding: const EdgeInsetsDirectional.only(start: AppSpacing.lg),
    child: Row(
      children: [
        const Icon(Icons.add_rounded),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: TextField(
            key: ShoppingListPageKeys.addSheetField,
            controller: _field,
            focusNode: _focus,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              hintText: l10n.shoppingAddFieldHint,
              helperText: entry.quantity > 1
                  ? l10n.shoppingAddQuantityHint(entry.quantity)
                  : null,
              errorText: switch (_failure) {
                _Failure.add => l10n.shoppingListAddFailedError,
                _Failure.takeBack => l10n.shoppingAddTakeBackFailed,
                null => null,
              },
            ),
            inputFormatters: [
              TextInputFormatter.withFunction(
                (_, value) =>
                    value.text.contains(',') ? _endItems(value) : value,
              ),
            ],
            onChanged: (_) => setState(() => _failure = null),
            onEditingComplete: _submit,
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: widget.onClose,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    ),
  );
}
