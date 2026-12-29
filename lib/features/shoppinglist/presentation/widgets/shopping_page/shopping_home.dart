import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_own_additions_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_sheet.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_amount_text.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_home_list.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_panel.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_sizing.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Zuhause": the open entries as small tiles, and the tray under them.
///
/// It makes room for the keyboard itself, so the page must not resize for it.
/// Only the step between two sizes of the tray is animated; its heights follow
/// the keyboard at once, so the tray never bounces. While a sheet is open or
/// closing, the keyboard may only leave.
class ShoppingHome extends ConsumerStatefulWidget {
  /// Creates "Zuhause".
  const new({
    required this.view,
    required this.top,
    required this.suggestions,
    required this.stockImages,
    this.onRetrySuggestions,
    super.key,
  });

  /// What the page shows.
  final ShoppingPageView view;

  /// What scrolls away above the tiles.
  final Widget top;

  /// What the plans need and the stock runs out of.
  final AsyncValue<List<ShoppingSuggestion>> suggestions;

  /// The current image of each Vorrat item by its id.
  final ValueNotifier<Map<String, String>> stockImages;

  /// Loads the suggestions again.
  final VoidCallback? onRetrySuggestions;

  @override
  ConsumerState<ShoppingHome> createState() => _ShoppingHomeState();
}

class _ShoppingHomeState extends ConsumerState<ShoppingHome> {
  final _fieldFocus = FocusNode();
  final _scroll = ScrollController();
  ShoppingTraySize _pickedSize = ShoppingTraySize.normal;

  /// Height of the tray under the finger; null when it is let go.
  double? _pulledHeight;

  /// Room the keyboard takes from the page.
  double _keyboard = 0;

  /// Room the keyboard takes now.
  double _inset = 0;

  /// Whether the keyboard went while the input kept its cursor, as with the
  /// back button of the phone.
  var _keyboardGone = false;

  /// Sheets open over the page.
  var _openSheets = 0;

  /// Whether the keyboard may only leave: from the opening of a sheet until
  /// its keyboard is gone, which would push the tray up behind it.
  var _onlyFalls = false;

  @override
  void initState() {
    super.initState();
    // A new cursor counts again, also with a keyboard that takes no room.
    _fieldFocus.addListener(() => _keyboardGone = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final now = MediaQuery.viewInsetsOf(context).bottom;
    // Only a keyboard that comes or goes says something.
    if (now > 0 || _inset > 0) _keyboardGone = now == 0;
    _inset = now;
    _keyboard = _onlyFalls ? math.min(_keyboard, now) : now;
    if (_openSheets == 0 && now == 0) _onlyFalls = false;
  }

  @override
  void dispose() {
    _fieldFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Opens a sheet without the page moving under it. The input itself gives
  /// the focus up: its scope would hand it back when the sheet closes.
  Future<void> _overPage(Future<void> Function() open) async {
    _fieldFocus.unfocus();
    _openSheets++;
    _onlyFalls = true;
    await open();
    if (!mounted) return;
    if (--_openSheets > 0) return;
    if (MediaQuery.viewInsetsOf(context).bottom == 0) _onlyFalls = false;
  }

  /// Shows the newest entry, which stands last, once the list is laid out.
  void _showNewest() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(end);
    } else {
      _scroll.animateTo(
        end,
        duration: AppDurations.shoppingFooter,
        curve: Curves.easeOutCubic,
      );
    }
  });

  /// The size of the tray; a compact one opens while the user types, to show
  /// the hits.
  ShoppingTraySize get _size =>
      _pickedSize == ShoppingTraySize.compact &&
          _fieldFocus.hasFocus &&
          !_keyboardGone
      ? ShoppingTraySize.normal
      : _pickedSize;

  ShoppingTrayHeights _heights(double room) => ShoppingTrayHeights.fromRoom(
    room,
    compactContent: shoppingTrayCompactHeight(context),
  );

  void _pull(double down, double room, {required bool onTiles}) {
    final heights = _heights(room);
    final height = _pulledHeight ?? heights.of(_size);
    // Only the handle makes the tray compact: a pull on the tiles that went
    // too far would take them away.
    final least = onTiles ? heights.normal : heights.compact;
    setState(
      () => _pulledHeight = (height - down).clamp(
        math.min(least, height),
        heights.large,
      ),
    );
  }

  void _endPull(double speed, double room) {
    final height = _pulledHeight;
    if (height == null) return;
    final next = _heights(room).settle(height, speed);
    // The keyboard would hold a compact tray open.
    if (next == ShoppingTraySize.compact) _fieldFocus.unfocus();
    setState(() {
      _pulledHeight = null;
      _pickedSize = next;
    });
  }

  void _toggleSize() => setState(
    () => _pickedSize = _size == ShoppingTraySize.normal
        ? ShoppingTraySize.large
        : ShoppingTraySize.normal,
  );

  List<ShoppingTileData> _entryTiles({required bool marksPrivate}) {
    final l10n = AppLocalizations.of(context)!;
    return [
      for (final item in widget.view.atHome.entries)
        _entryTile(l10n, item, marksPrivate: marksPrivate),
    ];
  }

  ShoppingTileData _entryTile(
    AppLocalizations l10n,
    ShoppingListItem item, {
    required bool marksPrivate,
  }) => ShoppingTileData(
    id: item.id,
    testKey: ShoppingListPageKeys.tile(item.name),
    item: item,
    hint: l10n.shoppingTileEditHint,
    onTap: () => unawaited(
      _overPage(
        () => showShoppingListEntrySheet(
          context,
          item.id,
          stockImages: widget.stockImages,
        ),
      ),
    ),
    imageUrl: shoppingItemImage(item, widget.stockImages.value),
    line: shoppingAmountText(l10n, item),
    lineKind: ShoppingTileLine.amount,
    isPrivate: marksPrivate && item.isPrivate,
  );

  @override
  Widget build(BuildContext context) {
    ref.listen(shoppingOwnAdditionsControllerProvider, (_, _) => _showNewest());
    final marksPrivate =
        ref.watch(shoppingListIsSharedProvider) &&
        widget.view.scope == ShoppingListScope.both;
    return Padding(
      padding: EdgeInsets.only(bottom: _keyboard),
      child: ListenableBuilder(
        listenable: _fieldFocus,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) =>
              _page(context, box, marksPrivate: marksPrivate),
        ),
      ),
    );
  }

  Widget _page(
    BuildContext context,
    BoxConstraints box, {
    required bool marksPrivate,
  }) {
    final room = box.maxHeight;
    final heights = _heights(room);
    final pulled = _pulledHeight;
    // Only the step between the sizes is animated. The heights follow the
    // keyboard at once: a height that ran after it made the tray bounce.
    return TweenAnimationBuilder<double>(
      tween: Tween(
        end: pulled == null ? _size.index.toDouble() : heights.stepOf(pulled),
      ),
      duration: pulled != null || MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppDurations.shoppingFooter,
      curve: Curves.easeOutCubic,
      onEnd: () {
        if (_size == ShoppingTraySize.large && _pulledHeight == null) {
          _showNewest();
        }
      },
      builder: (context, step, tray) => Column(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: widget.stockImages,
              builder: (context, _, _) => ShoppingHomeList(
                top: widget.top,
                tiles: _entryTiles(marksPrivate: marksPrivate),
                controller: _scroll,
              ),
            ),
          ),
          AppSnackBarFloor(
            surface: Theme.of(context).colorScheme.surfaceContainerLow,
            enabled: _keyboard > 0,
            child: SizedBox(
              height: math.min(room, heights.atStep(step)),
              child: tray,
            ),
          ),
        ],
      ),
      child: ValueListenableBuilder(
        valueListenable: widget.stockImages,
        builder: (context, _, _) => ShoppingTrayPanel(
          suggestions: widget.suggestions,
          stockImages: widget.stockImages,
          fieldFocus: _fieldFocus,
          size: _size,
          leastContentHeight: heights.normal,
          overPage: _overPage,
          onPull: (down, {required onTiles}) =>
              _pull(down, room, onTiles: onTiles),
          onPullEnd: (speed) => _endPull(speed, room),
          onToggleSize: _toggleSize,
          onRetrySuggestions: widget.onRetrySuggestions,
        ),
      ),
    );
  }
}
