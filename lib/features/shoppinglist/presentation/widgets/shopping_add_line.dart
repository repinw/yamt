import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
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
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_added_row.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// An entry the line added: its id tells labels with the same text apart.
enum _Failure { add, takeBack }

/// A comma that ends an item. One between two digits is part of a number
/// ("1,5 l Milch"), and one right after a digit at the end waits for the next
/// letter to tell.
final _itemEnd = RegExp(r',(?<!\d,)|(?<=\d),(?!\d|$)');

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
  final _added = <ShoppingAddedEntry>[];
  var _nextId = 0;
  var _queue = Future<void>.value();
  _Failure? _failure;

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Runs [action] after the ones before it, so fast typing loses none. The
  /// queue goes on after an action that failed.
  void _enqueue(Future<void> Function() action) => _queue = _queue
      .then((_) => action())
      .catchError((Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'shopping add line',
          ),
        );
      });

  /// Commits every item before the last comma of a typed text and leaves
  /// the rest in the input.
  TextEditingValue _endItems(TextEditingValue value) {
    final parts = value.text.split(_itemEnd);
    final rest = parts.removeLast().trimLeft();
    parts.forEach(_commit);
    return TextEditingValue(
      text: rest,
      selection: TextSelection.collapsed(offset: rest.length),
    );
  }

  void _commit(String text) {
    final entry = parseShoppingQuickEntry(text);
    final pick = shoppingAddPick(entry.text, _offerFor(entry.text));
    if (pick == null) return;
    _enqueueAdd(pick.name, pick.brand, entry.quantity, pick.plannedFor);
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

  /// Puts the product on the list after the adds before it. What it needs
  /// is taken now, so that it also finishes when the line is closed first.
  void _enqueueAdd(
    String name,
    String? brand,
    int quantity,
    ShoppingPlannedMeal? plannedFor,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final label = quantity > 1
        ? l10n.shoppingListCartEntry(quantity, name)
        : name;
    final controller = ref.read(shoppingListControllerProvider.notifier);
    final isPrivate = ref.read(shoppingListScopeControllerProvider).addsPrivate;
    _enqueue(() async {
      final revert = await controller.addItemWithRevert(
        name: name,
        brand: brand,
        plannedFor: plannedFor,
        quantity: quantity,
        isPrivate: isPrivate,
      );
      if (!mounted) return;
      setState(() {
        _failure = revert == null ? _Failure.add : null;
        if (revert != null) {
          _added.insert(0, (id: _nextId++, label: label, revert: revert));
        }
      });
    });
  }

  /// Takes [added] back, and with it every newer addition to the same entry,
  /// so that no newer change is lost.
  void _takeBack(ShoppingAddedEntry added) {
    final controller = ref.read(shoppingListControllerProvider.notifier);
    _enqueue(() async {
      // A line that is closed meanwhile has no one left to tell.
      if (!mounted) return;
      final index = _added.indexOf(added);
      // Taken back already, with an older addition that included it.
      if (index < 0) return;
      final chain = [
        for (final at in shoppingListRevertChain([
          for (final added in _added) added.revert,
        ], index))
          _added[at],
      ];
      final reverted = await controller.revertAll([
        for (final added in chain) added.revert,
      ]);
      if (!mounted) return;
      setState(() {
        _failure = reverted ? null : _Failure.takeBack;
        if (reverted) _added.removeWhere(chain.contains);
      });
    });
  }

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
                  _enqueueAdd(name, brand, entry.quantity, plannedFor);
                  _focus.requestFocus();
                  setState(() {});
                },
              ),
            ),
          ),
          if (_added.isNotEmpty)
            ShoppingAddedRow(added: _added, onTakeBack: _takeBack),
          _inputRow(l10n, entry),
        ],
      ),
    );
  }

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
                    _itemEnd.hasMatch(value.text) ? _endItems(value) : value,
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
