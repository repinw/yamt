import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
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

/// The head of an eat page above the part that scrolls: the top row, the
/// picture with the name, and the three macros. The head stays in place;
/// [child] scrolls below it.
///
/// A head that would take too much of the page keeps only the top row and the
/// macros; picture and name then scroll with [child].
class EatPageHeader extends StatefulWidget {
  /// Creates the head of [head] above [child].
  const new({
    required this.head,
    required this.topRow,
    required this.child,
    super.key,
  });

  /// What the head shows.
  final EatHead head;

  /// The parts of the top row.
  final EatPageTopRow topRow;

  /// The part of the page that scrolls.
  final Widget child;

  @override
  State<EatPageHeader> createState() => _EatPageHeaderState();
}

class _EatPageHeaderState extends State<EatPageHeader> {
  // Global, so the sizes can be read and the picture keeps its state when it
  // moves into the scrolling part.
  final GlobalKey _topRowKey = GlobalKey();
  final GlobalKey _titleKey = GlobalKey();
  final GlobalKey _macrosKey = GlobalKey();
  var _isTooTall = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final head = widget.head;
    final asRows = eatHeadUsesRows(context);
    final showsEnergy = asRows || _isTooTall;
    final title = KeyedSubtree(
      key: _titleKey,
      child: EatHeadTitle(
        head: head,
        kcal: showsEnergy ? null : eatHeadKcal(l10n, head.facts),
      ),
    );
    final (:close, when: day, :plan) = widget.topRow;
    _fitAfterFrame(MediaQuery.sizeOf(context).height);

    final fixed = Column(
      key: const Key('eat_head'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: _topRowKey,
          child: Padding(
            key: const Key('eat_head_top_row'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs,
              AppSpacing.xxs,
              AppSpacing.xxl,
              AppSpacing.xxs,
            ),
            child: EatTopRowLayout(
              close: close,
              when: day,
              plan: plan,
              whenAtStart: true,
            ),
          ),
        ),
        if (!_isTooTall) title,
        KeyedSubtree(
          key: _macrosKey,
          child: EatHeadMacros(
            facts: head.facts,
            asRows: asRows,
            showsEnergy: showsEnergy,
          ),
        ),
      ],
    );
    final scrolled = SingleChildScrollView(
      key: eatPageScrollKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (_isTooTall) title, widget.child],
      ),
    );

    // Where the keyboard leaves less room than the head takes, such as on a
    // small phone, the head scrolls on its own, so that one line of the page
    // below stays in reach.
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: math.max(
                0,
                constraints.maxHeight - AppSizes.minTapTarget,
              ),
            ),
            child: SingleChildScrollView(child: fixed),
          ),
          Expanded(child: scrolled),
        ],
      ),
    );
  }

  /// Moves picture and name into the scrolling part when the whole head is
  /// taller than its share of the page [height].
  void _fitAfterFrame(double height) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final parts = [_topRowKey, _titleKey, _macrosKey];
      final tall = parts.fold<double>(
        0,
        (sum, key) => sum + (key.currentContext?.size?.height ?? 0),
      );
      final isTooTall = tall > height * AppFoodLabel.headShare;
      if (isTooTall != _isTooTall) setState(() => _isTooTall = isTooTall);
    });
  }
}
