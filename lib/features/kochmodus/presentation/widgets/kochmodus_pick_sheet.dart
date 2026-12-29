import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_list.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_search_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_pick_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_pick_input_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_picker_row.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pick_frame.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pick_list.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_search_actions/product_search_hub_search_actions.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_top_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Welches nimmst du?": which food a line takes, as the search shows foods,
/// the cook's Vorrat first. It pops with what the cook picked, and says what
/// went wrong inside.
class KochmodusPickSheet extends ConsumerStatefulWidget {
  /// Creates the sheet of the line [lineId] of the cooking of [target].
  const new({
    required this.target,
    required this.lineId,
    required this.keep,
    required this.swap,
    super.key,
  });

  /// Key of the list.
  static const listKey = ValueKey<String>('kochmodus-pick-list');

  /// Key of the page "Mit KI schätzen" that opens over the sheet.
  static const aiPageKey = ValueKey<String>('kochmodus-pick-ai-page');

  /// The page that cooks.
  final KochmodusTarget target;

  /// The line the foods are for.
  final String lineId;

  /// Whether the line keeps its foods ("Zweite Packung").
  final bool keep;

  /// Whether the pick replaces the line's food ("Austauschen").
  final bool swap;

  /// Shows the sheet; returns the pick, `null` when the cook closed it.
  static Future<KochmodusPicked?> show(
    BuildContext context, {
    required KochmodusTarget target,
    required String lineId,
    required bool keep,
    required bool swap,
  }) => showModalBottomSheet<KochmodusPicked>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => KochmodusPickSheet(
      target: target,
      lineId: lineId,
      keep: keep,
      swap: swap,
    ),
  );

  @override
  ConsumerState<KochmodusPickSheet> createState() => _KochmodusPickSheetState();
}

class _KochmodusPickSheetState extends ConsumerState<KochmodusPickSheet> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _voice = TextVoiceSearchController();
  late final VoiceSearchService _voiceService;
  bool _busy = false;
  bool _guessing = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _voiceService = ref.read(voiceSearchServiceProvider);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _voice.dispose();
    super.dispose();
  }

  KochmodusPickSearchController get _search =>
      ref.read(kochmodusPickSearchControllerProvider.notifier);

  // The page and the line as they are now; `null` when the line is gone.
  ({KochmodusView view, KochmodusLineView line})? _now() {
    final view = ref
        .read(kochmodusControllerProvider(widget.target).notifier)
        .viewWithoutRest(widget.lineId);
    final line = view?.lines.firstWhereOrNull(
      (line) => line.id == widget.lineId,
    );
    return view == null || line == null ? null : (view: view, line: line);
  }

  // Runs one way of picking; the sheet takes no other tap meanwhile. It
  // closes with the pick, and shows why there is none.
  Future<void> _pick(
    Future<KochmodusPickStep> Function(
      BuildContext context,
      ProductSearchHubRouteArgs args,
    )
    way, {
    bool guessing = false,
  }) async {
    if (_busy) return;
    final gone = AppLocalizations.of(context)!.kochmodusLineGone;
    final now = _now();
    if (now == null) return setState(() => _message = gone);
    setState(() {
      _busy = true;
      _guessing = guessing;
      _message = null;
    });
    final (:view, :line) = now;
    final args = KochmodusPickFlow.args(
      view,
      line,
      need: kochmodusPickNeed(line, keep: widget.keep),
      kept: [
        if (widget.keep)
          for (final take in line.takes) take.itemId,
      ],
    );
    final step = await way(context, args);
    if (!mounted) return;
    final picked = step.picked;
    if (picked != null && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop(picked);
      return;
    }
    setState(() {
      _busy = false;
      _guessing = false;
      _message = step.message;
    });
  }

  Future<void> _takeStock(InventoryItem item, String name) => _pick(
    (context, _) =>
        KochmodusPickInputFlow.stock(context, _search, item: item, name: name),
  );

  Future<void> _scan() => _pick(
    (context, args) => KochmodusPickInputFlow.scan(
      context,
      args,
      search: _search,
      text: _text,
    ),
  );

  Future<void> _estimate() {
    final typed = _text.text.trim();
    return _pick(
      (context, args) => KochmodusPickInputFlow.estimate(
        context,
        args,
        typed: typed,
        swap: widget.swap,
        offline: ref.read(deviceOfflineProvider).value ?? false,
        pageKey: KochmodusPickSheet.aiPageKey,
      ),
      guessing: !(widget.swap && typed.isEmpty),
    );
  }

  void _type(String text) {
    if (_message != null) setState(() => _message = null);
    _search.type(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The page below says that the cooking is gone.
    ref.listen(kochmodusControllerProvider(widget.target), (_, next) {
      if ((next.value?.ended ?? false) &&
          (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop();
      }
    });
    final line = ref.watch(
      kochmodusPickListProvider(
        widget.target,
        widget.lineId,
        keep: widget.keep,
        localeCode: Localizations.localeOf(context).languageCode,
      ).select((content) => content.line),
    );
    final search = ref.watch(kochmodusPickSearchControllerProvider);
    final offline = ref.watch(deviceOfflineProvider).value ?? false;
    final need = line == null
        ? null
        : kochmodusPickNeed(line, keep: widget.keep);

    return KochmodusPickFrame(
      heading: line == null
          ? null
          : need == null || line.roughNeed
          ? line.text
          : l10n.kochmodusPickerFor(kochmodusNeedText(l10n, need), need.name),
      searchBar: ProductSearchHubTopBar(
        hint: l10n.inventorySearchHint,
        controller: _text,
        focusNode: _focus,
        voiceSearchService: _voiceService,
        voiceSearchController: _voice,
        onChanged: _type,
        onClear: () {
          _text.clear();
          _type('');
        },
        onBackPressed: null,
        onScanPressed: () => unawaited(_scan()),
        onVoiceFailure: (message) => setState(() => _message = message),
      ),
      searching: search.isSearching,
      listBuilder: (controller) => IgnorePointer(
        ignoring: _busy,
        child: KochmodusPickList(
          key: KochmodusPickSheet.listKey,
          controller: controller,
          target: widget.target,
          lineId: widget.lineId,
          keep: widget.keep,
          onStock: (item, name) => unawaited(_takeStock(item, name)),
          onFillIn: (item) => unawaited(
            _pick(
              (context, args) => KochmodusPickFlow.fillIn(context, args, item),
            ),
          ),
          onGeneric: (food, name) => unawaited(
            _pick(
              (context, args) => KochmodusPickFlow.plain(
                context,
                args,
                food: food,
                name: name,
              ),
            ),
          ),
          onHit: (hit, name) => unawaited(
            _pick(
              (context, args) =>
                  KochmodusPickFlow.brand(context, args, hit: hit, name: name),
            ),
          ),
        ),
      ),
      message: line == null
          ? l10n.kochmodusLineGone
          : offline && search.query.isNotEmpty
          ? l10n.productSearchHubSearchOfflineState
          : search.failed
          ? l10n.productSearchHubSearchLoadFailed
          : _message,
      guessing: _guessing,
      actions: ProductSearchHubSearchActions(
        onAiPressed: () => unawaited(_estimate()),
        onCreateOwnPressed: () => unawaited(
          _pick(
            (context, args) =>
                KochmodusPickFlow.ownEntry(context, args, query: _text.text),
          ),
        ),
      ),
    );
  }
}
