import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// Room the field keeps beside its digits for the cursor.
const double _cursorRoom = 3;

/// Lines a hint that is a whole phrase may take with large text.
const _phraseHintLines = 4;

/// The decoration of a number field that shows [unit] one space behind the
/// number, on its baseline, also while the field is empty or not focused
/// (criterion F11). `suffixText` alone stands at the right end of the field.
///
/// [controller] and [style] are those of the field. With [centered] number
/// and unit stand in the middle as one group, else at the start. A number too
/// long for the field scrolls, and the unit stays whole. A field with a
/// `suffixIcon` gives the icon's width as [trailingWidth].
///
/// The empty field shows [hintText] with the unit behind it, as in "– g". A
/// hint that is a whole phrase ([isHintPhrase]) stands alone.
InputDecoration appUnitFieldDecoration({
  required TextEditingController controller,
  required String unit,
  TextStyle? style,
  String? hintText,
  bool centered = false,
  bool isHintPhrase = false,
  double trailingWidth = 0,
}) {
  Widget affix({required bool isLeading}) => _UnitAffix(
    controller: controller,
    unit: unit,
    style: style,
    hint: hintText == null || isHintPhrase ? hintText : '$hintText $unit',
    centered: centered,
    isLeading: isLeading,
    // The room measured by the affix holds the padding at the end already,
    // which a suffix icon takes the place of.
    reserved: math.max<double>(0, trailingWidth - AppSpacing.md),
  );
  return InputDecoration(
    filled: true,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    // The hidden hint would wrap into the narrow room of a short number and
    // make the field higher.
    maintainHintSize: false,
    hintText: isHintPhrase ? hintText : null,
    // Without this the field cuts the phrase after its one line of input.
    hintMaxLines: isHintPhrase ? _phraseHintLines : null,
    hint: hintText == null || isHintPhrase
        ? null
        : _UnitHint(hintText: hintText, unit: unit, style: style),
    prefix: centered ? affix(isLeading: true) : null,
    suffix: affix(isLeading: false),
  );
}

/// The width of a number field in which [longest] and [unit] show whole at
/// any text size, at least [minWidth]. [sidePadding] and [style] are those of
/// the field.
double appUnitFieldWidth(
  BuildContext context, {
  required String longest,
  required String unit,
  double minWidth = 0,
  double sidePadding = AppSpacing.md,
  TextStyle? style,
}) => appFieldWidth(
  context,
  longest: '$longest $unit',
  minWidth: minWidth,
  sidePadding: sidePadding,
  style: style,
);

/// The width of a field in which [longest] shows whole at any text size, at
/// least [minWidth]. [sidePadding] and [style] are those of the field.
double appFieldWidth(
  BuildContext context, {
  required String longest,
  double minWidth = 0,
  double sidePadding = AppSpacing.md,
  TextStyle? style,
}) {
  final text = measureTextWidth(context, longest, _fieldStyle(context, style));
  // The padding and gap of the field at both sides, and the cursor.
  final frame = 2 * (sidePadding + AppSpacing.tight) + AppSpacing.tight;
  return math.max(minWidth, text + frame);
}

/// The style the field sets its text in.
TextStyle _fieldStyle(BuildContext context, TextStyle? style) =>
    Theme.of(context).textTheme.bodyLarge!.merge(style);

/// The hint with the unit in it, so that both wrap as one text.
class _UnitHint extends StatelessWidget {
  const new({required this.hintText, required this.unit, required this.style});

  final String hintText;
  final String unit;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: hintText,
      children: [TextSpan(text: ' $unit')],
    ),
    style: _fieldStyle(
      context,
      style,
    ).copyWith(color: FoodLabelColors.of(context).muted),
  );
}

/// The room before or after the input: it takes what the number and the unit
/// leave free, so the input between is only as wide as the number.
class _UnitAffix extends StatelessWidget {
  const new({
    required this.controller,
    required this.unit,
    required this.style,
    required this.hint,
    required this.centered,
    required this.isLeading,
    required this.reserved,
  });

  final TextEditingController controller;
  final String unit;
  final TextStyle? style;

  /// All that the empty field shows in place of the number and unit.
  final String? hint;
  final bool centered;
  final bool isLeading;
  final double reserved;

  @override
  Widget build(BuildContext context) {
    final text = _fieldStyle(context, style);
    double width(String value) => measureTextWidth(context, value, text);

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final showsHint = value.text.isEmpty && hint != null;
        final shown = showsHint ? hint! : value.text;
        final unitWidth = showsHint ? 0.0 : width(unit);
        // Without a number or a hint the unit starts where the first digit
        // will.
        final isBare = shown.isEmpty;
        final space = isBare || showsHint
            ? 0.0
            : math.max<double>(0, width('0 0') - width('00') - _cursorRoom);
        final input = width(shown).ceilToDouble() + _cursorRoom;
        // A centred bare unit stands as if one digit stood before it.
        final ahead = isBare ? width('0 0') - width('0') - _cursorRoom : 0.0;
        final taken = isLeading
            ? input + space + unitWidth + ahead
            : input - (centered ? ahead : 0);
        return _FreeRoom(
          taken: reserved + taken,
          share: centered ? 0.5 : 1,
          child: isLeading || showsHint
              ? const SizedBox.shrink()
              : Transform.translate(
                  // Over the room of the cursor, which has nothing to follow.
                  offset: Offset(isBare ? -_cursorRoom : 0, 0),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: space),
                    child: Text(
                      unit,
                      style: text.copyWith(
                        color: FoodLabelColors.of(context).muted,
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

/// As wide as its child plus [share] of the width that the child and [taken]
/// leave of the widest it may be.
class _FreeRoom extends SingleChildRenderObjectWidget {
  const new({required this.taken, required this.share, required super.child});

  final double taken;
  final double share;

  @override
  _RenderFreeRoom createRenderObject(BuildContext context) =>
      _RenderFreeRoom(taken, share);

  @override
  void updateRenderObject(BuildContext context, _RenderFreeRoom renderObject) =>
      renderObject.update(taken, share);
}

class _RenderFreeRoom extends RenderShiftedBox {
  new(this._taken, this._share) : super(null);

  double _taken;
  double _share;

  void update(double taken, double share) {
    if (taken == _taken && share == _share) return;
    _taken = taken;
    _share = share;
    markNeedsLayout();
  }

  Size _sizeFor(BoxConstraints constraints, Size childSize) {
    final free = constraints.maxWidth - childSize.width - _taken;
    final extra = free.isFinite ? math.max<double>(0, free) * _share : 0.0;
    return constraints.constrain(
      Size(childSize.width + extra, childSize.height),
    );
  }

  @override
  void performLayout() {
    final child = this.child!
      ..layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(constraints, child.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(constraints, child!.getDryLayout(constraints.loosen()));

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child!.getDryBaseline(constraints.loosen(), baseline);
}
