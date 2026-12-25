import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head_macros.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head_title.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_top_row_layout.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Key of the part of an eat page that scrolls.
const eatPageScrollKey = Key('eat_page_scroll_part');

/// The parts of the top row of an eat page: close, the day and meal control,
/// and "Planen".
typedef EatPageTopRow = ({Widget close, Widget when, Widget? plan});

/// An eat page above its dock: the top row, which stays in place, and below
/// it the part that scrolls: the picture with the name and the three macros
/// of [head], then [child], all moving as one.
///
/// When the keyboard opens for a field outside that part, such as the number
/// in the dock, the page scrolls so that the kcal and the macros stand above
/// the dock, and follows while the dock grows or shrinks, until the user
/// scrolls. It follows again when the keyboard opens anew, not when it only
/// comes back after a menu or dialog above the page closed, and when
/// [startsOver] changes.
class EatPageHeader extends StatefulWidget {
  /// Creates the page of [head] above [child].
  const new({
    required this.head,
    required this.topRow,
    required this.child,
    this.topRowKey,
    this.keyboardInset = 0,
    this.startsOver = 0,
    super.key,
  });

  /// How far the fade above the dock covers the lower edge of this part.
  static const double fadeHeight = AppSpacing.xxxl;

  /// What the head shows, or null on a page without a head.
  final EatHead? head;

  /// The parts of the top row.
  final EatPageTopRow topRow;

  /// The page below the head.
  final Widget child;

  /// Key of the top row, by which its lower edge is found.
  final Key? topRowKey;

  /// How high the keyboard is.
  final double keyboardInset;

  /// Counts how often the amount started over, such as after "Anders teilen".
  final int startsOver;

  @override
  State<EatPageHeader> createState() => _EatPageHeaderState();
}

class _EatPageHeaderState extends State<EatPageHeader> {
  final _scroll = ScrollController();
  final GlobalKey<State<StatefulWidget>> _kcalKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _macrosKey = GlobalKey();
  // Has the focus while a field of this part has it; it takes none itself.
  final _fields = FocusNode();
  var _follows = true;
  // Whether a route above took the keyboard down and it has not come back.
  var _wentDownBelowRoute = false;
  ({double height, double inset})? _seen;

  @override
  void didUpdateWidget(EatPageHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows again as for a keyboard that opens (K150), also for one that
    // is up already.
    if (widget.startsOver != oldWidget.startsOver) {
      _follows = true;
      _seen = null;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final head = widget.head;
    final (:close, when: day, :plan) = widget.topRow;
    return CustomMultiChildLayout(
      delegate: _BelowTopRow(),
      children: [
        LayoutId(
          id: _Part.topRow,
          child: KeyedSubtree(
            key: widget.topRowKey,
            child: Padding(
              key: head == null ? null : const Key('eat_head_top_row'),
              padding: head == null
                  ? const EdgeInsets.fromLTRB(
                      AppSpacing.xs,
                      AppSpacing.xs,
                      AppSpacing.md,
                      0,
                    )
                  : const EdgeInsets.fromLTRB(
                      AppSpacing.xs,
                      AppSpacing.xxs,
                      AppSpacing.xxl,
                      AppSpacing.xxs,
                    ),
              child: EatTopRowLayout(
                close: close,
                when: day,
                plan: plan,
                whenAtStart: head != null,
              ),
            ),
          ),
        ),
        LayoutId(
          id: _Part.scrolled,
          child: head == null
              ? SingleChildScrollView(
                  key: eatPageScrollKey,
                  child: widget.child,
                )
              : _headPart(context, head),
        ),
      ],
    );
  }

  Widget _headPart(BuildContext context, EatHead head) {
    final l10n = AppLocalizations.of(context)!;
    final asRows = eatHeadUsesRows(context);
    final kcal = asRows ? null : eatHeadKcal(l10n, head.facts);
    final route = ModalRoute.of(context);

    final content = Focus(
      focusNode: _fields,
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            key: const Key('eat_head'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EatHeadTitle(
                head: head,
                kcal: kcal,
                pictureKey: kcal == null ? null : _kcalKey,
              ),
              KeyedSubtree(
                key: _macrosKey,
                child: EatHeadMacros(
                  facts: head.facts,
                  asRows: asRows,
                  energyKey: asRows ? _kcalKey : null,
                ),
              ),
            ],
          ),
          widget.child,
        ],
      ),
    );

    return NotificationListener<UserScrollNotification>(
      // A scroll by hand stops the following until the keyboard opens anew.
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.direction != ScrollDirection.idle) {
          _follows = false;
        }
        return false;
      },
      // The height changes with the keyboard and with the dock.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final seen = (
            height: constraints.maxHeight,
            inset: widget.keyboardInset,
          );
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _follow(
              seen,
              asRows: asRows,
              isCurrent: route?.isCurrent ?? true,
            ),
          );
          return SingleChildScrollView(
            key: eatPageScrollKey,
            controller: _scroll,
            child: content,
          );
        },
      ),
    );
  }

  /// Brings the kcal and the macros into sight after the keyboard rose or the
  /// height of this part changed, while the page follows.
  void _follow(
    ({double height, double inset}) now, {
    required bool asRows,
    required bool isCurrent,
  }) {
    if (!mounted || now == _seen) return;
    final before = _seen?.inset ?? 0;
    _seen = now;
    // Only ever set here: a covered page may see the rest of the way down
    // only after the route above closed.
    if (now.inset < before && !isCurrent) _wentDownBelowRoute = true;
    // A keyboard that goes down leaves the page where it is.
    if (now.inset == 0 || now.inset < before) return;
    if (before == 0 && !_wentDownBelowRoute) _follows = true;
    if (now.inset > before && isCurrent) _wentDownBelowRoute = false;
    final macros = _boxOf(_macrosKey);
    if (!_follows || !isCurrent || _fields.hasFocus || macros == null) return;

    final viewport = RenderAbstractViewport.of(macros);
    double topOf(RenderBox box) => viewport.getOffsetToReveal(box, 0).offset;
    final macrosTop = topOf(macros);
    final kcal = _boxOf(_kcalKey);
    // The kcal are the row above the macros, or the strip under the picture.
    final kcalTop = kcal == null
        ? macrosTop
        : topOf(kcal) + (asRows ? 0 : AppFoodLabel.headPictureHeight);
    final position = _scroll.position;
    final room = position.viewportDimension - EatPageHeader.fadeHeight;
    // The very top when the whole head fits, else the macros just above the
    // dock, but never the kcal above the top edge.
    final target = math.max(
      0,
      math.min(macrosTop + macros.size.height - room, kcalTop),
    );
    _scroll.jumpTo(math.min(target.toDouble(), position.maxScrollExtent));
  }

  RenderBox? _boxOf(GlobalKey key) =>
      key.currentContext?.findRenderObject() as RenderBox?;
}

enum _Part { topRow, scrolled }

/// The top row at its own height, and the scrolling part below it down to
/// the bottom. Where the dock leaves less room than the row takes, such as at
/// the largest text on a small phone, that part gets none.
class _BelowTopRow extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final row = layoutChild(
      _Part.topRow,
      BoxConstraints.tightFor(width: size.width),
    );
    positionChild(_Part.topRow, Offset.zero);
    layoutChild(
      _Part.scrolled,
      BoxConstraints.tight(
        Size(size.width, math.max(0, size.height - row.height)),
      ),
    );
    positionChild(_Part.scrolled, Offset(0, row.height));
  }

  @override
  bool shouldRelayout(_BelowTopRow oldDelegate) => false;
}
