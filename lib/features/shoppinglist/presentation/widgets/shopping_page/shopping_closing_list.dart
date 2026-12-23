import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// A sliver list whose rows close softly when they go. [ids] name the rows in
/// order; [rowBuilder] builds one, when it scrolls into view. The list scrolls
/// to the row [reveal] names.
class ShoppingClosingList extends StatefulWidget {
  /// Creates the list.
  const new({
    required this.ids,
    required this.rowBuilder,
    this.reveal,
    super.key,
  });

  /// The rows, in order.
  final List<String> ids;

  /// Builds the row of an id.
  final Widget Function(String id) rowBuilder;

  /// A row to bring into sight, once each time it changes and as soon as
  /// [ids] hold it; null for none.
  final String? reveal;

  @override
  State<ShoppingClosingList> createState() => _ShoppingClosingListState();
}

/// The room a row left, closing: its height, and the id of the row it stood
/// before; an empty id is the end.
typedef _Gap = ({String before, double height, Key key});

class _ShoppingClosingListState extends State<ShoppingClosingList> {
  final _rowKeys = <String, GlobalKey>{};
  final _gone = <_Gap>[];

  /// Ends each gap, also one that scrolled out of the list and is not built.
  final _ends = <Key, Timer>{};

  /// The row still to bring into sight.
  String? _unrevealed;

  @override
  void didUpdateWidget(ShoppingClosingList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reveal != oldWidget.reveal) _unrevealed = widget.reveal;
    if (_unrevealed case final id? when widget.ids.contains(id)) {
      _unrevealed = null;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_reveal(id)),
      );
    }
    // Without motion a row is gone at once.
    if (MediaQuery.disableAnimationsOf(context)) {
      _cancelEnds();
      _gone.clear();
      _rowKeys.removeWhere((id, _) => !widget.ids.contains(id));
      return;
    }
    final now = widget.ids.toSet();
    String stayingAfter(String id) =>
        oldWidget.ids
            .skip(oldWidget.ids.indexOf(id) + 1)
            .where(now.contains)
            .firstOrNull ??
        '';
    // A gap whose next row goes too moves on to the one after it. Else it
    // would be gone at once and close again when that row comes back.
    for (final (index, gap) in _gone.indexed) {
      if (gap.before.isEmpty || now.contains(gap.before)) continue;
      _gone[index] = (
        before: stayingAfter(gap.before),
        height: gap.height,
        key: gap.key,
      );
    }
    for (final id in oldWidget.ids) {
      if (now.contains(id)) continue;
      // Only a row that is built has a height to close.
      final box = _rowKeys.remove(id)?.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      _addGap(stayingAfter(id), box.size.height);
    }
  }

  @override
  void dispose() {
    _cancelEnds();
    super.dispose();
  }

  void _addGap(String before, double height) {
    final key = UniqueKey();
    _gone.add((before: before, height: height, key: key));
    _ends[key] = Timer(AppDurations.shoppingFooter, () {
      _ends.remove(key);
      setState(() => _gone.removeWhere((gap) => gap.key == key));
    });
  }

  void _cancelEnds() {
    for (final end in _ends.values) {
      end.cancel();
    }
    _ends.clear();
  }

  /// Scrolls until the row of [id] is in sight; one that is stays.
  Future<void> _reveal(String id) async {
    if (!mounted) return;
    final position = Scrollable.of(context).position;
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : AppDurations.shoppingFooter;
    bool isBuilt(String id) => _rowKeys[id]?.currentContext != null;
    // A row far away is not built. The list goes there in one motion, a
    // little with every frame: a screen in the time of the footer, and never
    // more than one at once, so that it cannot pass the row.
    Duration? last;
    var passed = Duration.zero;
    while (widget.ids.contains(id) && !isBuilt(id)) {
      final screens = still
          ? 1.0
          : min(1, passed.inMicroseconds / duration.inMicroseconds);
      if (screens > 0) {
        final first = widget.ids.indexWhere(isBuilt);
        final direction = widget.ids.indexOf(id) < first ? -1 : 1;
        final way = direction * screens * position.viewportDimension;
        final next = (position.pixels + way).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        );
        if (next == position.pixels) return;
        position.jumpTo(next);
      }
      final now = await _nextFrame();
      if (!mounted) return;
      passed = now - (last ?? now);
      last = now;
    }
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      final row = _rowKeys[id]?.currentContext?.findRenderObject();
      if (row == null) return;
      // Starts about as fast as the way there and ends softly.
      await position.ensureVisible(
        row,
        duration: duration,
        curve: Curves.easeOut,
        alignmentPolicy: policy,
      );
      if (!mounted) return;
    }
  }

  /// The time of the next frame, before it is laid out.
  Future<Duration> _nextFrame() {
    final frame = Completer<Duration>();
    WidgetsBinding.instance.scheduleFrameCallback(frame.complete);
    return frame.future;
  }

  Widget _closing(_Gap gap) => TweenAnimationBuilder<double>(
    key: gap.key,
    tween: Tween(begin: gap.height, end: 0),
    duration: AppDurations.shoppingFooter,
    curve: Curves.easeInOutCubic,
    builder: (_, height, _) => SizedBox(height: height),
  );

  Widget _row(String id) => KeyedSubtree(
    key: ValueKey(id),
    child: KeyedSubtree(
      key: _rowKeys.putIfAbsent(id, GlobalKey.new),
      child: widget.rowBuilder(id),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // The rows and the gaps between them, in order: a row by its id.
    final parts = <Object>[
      for (final id in widget.ids) ...[
        ..._gone.where((gap) => gap.before == id),
        id,
      ],
      ..._gone.where((gap) => gap.before.isEmpty),
    ];
    final places = <Key, int>{
      for (final (index, part) in parts.indexed)
        (part is _Gap ? part.key : ValueKey(part as String)): index,
    };
    return SliverList.builder(
      itemCount: parts.length,
      findChildIndexCallback: (key) => places[key],
      itemBuilder: (_, index) => switch (parts[index]) {
        final _Gap gap => _closing(gap),
        final id => _row(id as String),
      },
    );
  }
}
