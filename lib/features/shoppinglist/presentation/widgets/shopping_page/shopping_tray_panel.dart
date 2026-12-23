import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_tray_fold.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_typed_entry.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_typed_offers.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_tray_lists.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_import_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_tray_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_grid.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_heading.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_input.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_sizing.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The tray of "Zuhause": the input, and under it what goes on the list with
/// one tap.
class ShoppingTrayPanel extends ConsumerStatefulWidget {
  /// Creates the tray.
  const new({
    required this.suggestions,
    required this.stockImages,
    required this.fieldFocus,
    required this.size,
    required this.leastContentHeight,
    required this.overPage,
    required this.onPull,
    required this.onPullEnd,
    required this.onToggleSize,
    this.onRetrySuggestions,
    super.key,
  });

  /// What the plans need and the stock runs out of.
  final AsyncValue<List<ShoppingSuggestion>> suggestions;

  /// The current image of each Vorrat item by its id.
  final ValueNotifier<Map<String, String>> stockImages;

  /// Focus of the input.
  final FocusNode fieldFocus;

  /// How far the tray is pulled up.
  final ShoppingTraySize size;

  /// Height the content keeps when the tray is lower.
  final double leastContentHeight;

  /// Opens the sheets.
  final ShoppingOverPage overPage;

  /// Called with how far the finger moved down, and whether on the tiles.
  final void Function(double down, {required bool onTiles}) onPull;

  /// Called with the speed at the end of a pull.
  final ValueChanged<double> onPullEnd;

  /// Called on a tap on the handle.
  final VoidCallback onToggleSize;

  /// Loads the suggestions again.
  final VoidCallback? onRetrySuggestions;

  @override
  ConsumerState<ShoppingTrayPanel> createState() => _ShoppingTrayPanelState();
}

class _ShoppingTrayPanelState extends ConsumerState<ShoppingTrayPanel> {
  final _field = TextEditingController();
  ShoppingTraySource _source = ShoppingTraySource.recent;
  var _showsAll = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  ShoppingTypedOffers _offers(String text) => ref.read(
    shoppingTrayOffersProvider(
      text,
      languageCode: Localizations.localeOf(context).languageCode,
      suggestions: shoppingSuggestionsOf(widget.suggestions),
    ),
  );

  /// The first of [all] while the tray is folded.
  List<T> _folded<T>(List<T> all) =>
      shownShoppingTrayTiles(all, isUnfolded: _showsAll);

  /// Puts what OK takes of [text] on the list.
  void _commit(String text) {
    final offers = _offers(text);
    final first = offers.tiles.firstOrNull;
    if (first == null) return;
    ShoppingTrayFlow.add(
      context,
      ref,
      name: first.name,
      brand: first.brand,
      note: offers.note,
      plannedFor: first.plannedFor,
      stock: first.stock,
      quantity: offers.quantity,
    );
  }

  void _onChanged(String text) {
    final (:ended, :rest) = splitShoppingTypedItems(text);
    if (ended.isNotEmpty) {
      ended.forEach(_commit);
      _field.value = TextEditingValue(
        text: rest,
        selection: TextSelection.collapsed(offset: rest.length),
      );
    }
    setState(() {});
  }

  void _submit() {
    final text = _field.text;
    if (text.trim().isEmpty) {
      widget.fieldFocus.unfocus();
      return;
    }
    setState(_field.clear);
    _commit(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = _field.text.trim();
    final isTyping = text.isNotEmpty;
    final failed = widget.suggestions.hasError;
    final suggested = shoppingSuggestionsOf(widget.suggestions);
    final lists = ref.watch(shoppingTrayListsProvider(suggested));
    final tiles = ShoppingTrayTiles(
      context: context,
      ref: ref,
      stockImages: widget.stockImages,
      overPage: widget.overPage,
      addsPrivate: ref.watch(
        shoppingListScopeControllerProvider.select(
          (scope) => scope.addsPrivate,
        ),
      ),
      now: ref.watch(clockProvider)(),
    );
    final offers = isTyping
        ? ref.watch(
            shoppingTrayOffersProvider(
              text,
              languageCode: Localizations.localeOf(context).languageCode,
              suggestions: suggested,
            ),
          )
        : null;
    // Only the tiles that show are made; [count] tells how many there are.
    final (count, shown) = offers != null
        ? (
            offers.tiles.length,
            tiles.typed(offers, onPicked: () => setState(_field.clear)),
          )
        : switch (_source) {
            ShoppingTraySource.recent => (
              lists.recent.length,
              tiles.recent(_folded(lists.recent)),
            ),
            ShoppingTraySource.favorites => (
              lists.favorites.length,
              tiles.favorites(_folded(lists.favorites)),
            ),
            ShoppingTraySource.stock => (
              lists.runningOut.length,
              tiles.runningOut(_folded(lists.runningOut)),
            ),
          };
    final canFold = !isTyping && count > shoppingTrayFoldedCount;
    return ShoppingTray(
      size: widget.size,
      leastContentHeight: widget.leastContentHeight,
      onPull: (down) => widget.onPull(down, onTiles: false),
      onPullEnd: widget.onPullEnd,
      onToggleSize: widget.onToggleSize,
      input: ShoppingTrayInput(
        controller: _field,
        focusNode: widget.fieldFocus,
        isTyping: isTyping,
        onChanged: _onChanged,
        onSubmit: _submit,
        onImport: () =>
            unawaited(widget.overPage(() => showShoppingListImport(context))),
      ),
      heading: ShoppingTrayHeading(
        source: _source,
        typedItem: offers == null ? null : _typedItem(l10n, offers, text),
        moreLabel: !canFold
            ? null
            : _showsAll
            ? l10n.shoppingTrayShowLess
            : l10n.shoppingTrayShowAll(count),
        onSource: (source) => setState(() {
          _source = source;
          _showsAll = false;
        }),
        onMore: () => setState(() => _showsAll = !_showsAll),
      ),
      content: ShoppingTrayGrid(
        // Other tiles start at the top again.
        key: ValueKey((isTyping, _source, _showsAll)),
        tiles: shown,
        // "Geht aus" says nothing until the suggestions are there.
        emptyText:
            isTyping ||
                _source == ShoppingTraySource.stock &&
                    (failed || !widget.suggestions.hasValue)
            ? null
            : switch (_source) {
                ShoppingTraySource.recent => l10n.shoppingTrayRecentEmpty,
                ShoppingTraySource.favorites => l10n.shoppingTrayFavoritesEmpty,
                ShoppingTraySource.stock => l10n.shoppingTrayRunningOutEmpty,
              },
        // What failed to load shows where it would stand.
        onRetry: !isTyping && failed && _source != ShoppingTraySource.favorites
            ? widget.onRetrySuggestions
            : null,
        onPull: (down) => widget.onPull(down, onTiles: true),
        onPullEnd: widget.onPullEnd,
      ),
    );
  }

  /// "2× Milch" or "Hackfleisch · 500 g": what OK puts on the list.
  String _typedItem(
    AppLocalizations l10n,
    ShoppingTypedOffers offers,
    String text,
  ) {
    final name = offers.tiles.firstOrNull?.name ?? text;
    return [
      if (offers.quantity > 1)
        l10n.shoppingListQuantityOfName(offers.quantity, name)
      else
        name,
      ?offers.note,
    ].join(l10n.shoppingDetailSeparator);
  }
}
