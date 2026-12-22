import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The switch of the page: the table counts the eaten entries only, or the
/// planned ones too. One segmented control, right-aligned; where its words
/// need more room than the page has, it takes the page's width and they wrap
/// between their words, and shrink if that is not enough, never below their
/// size at text size 100 %. Letters and check mark keep
/// [AppMealView.switchOutlineGap] to the outline, round ends included.
class DiaryMealPlansSwitch extends StatelessWidget {
  /// Creates the switch; [withPlanned] is the picked side.
  const new({required this.withPlanned, required this.onChanged, super.key});

  /// Whether the planned entries count.
  final bool withPlanned;

  /// Called with the side the user picks.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [l10n.diaryBalanceEatenLabel, l10n.diaryMealPageWithPlanned];
    final picked = withPlanned ? 1 : 0;
    // The segments are equally wide; the content of each stands in the middle
    // of its segment, so a side without the mark has no room kept for it.
    return LayoutBuilder(
      builder: (context, box) {
        final fit = _SwitchFit.of(
          context,
          width: box.maxWidth,
          labels: labels,
          picked: picked,
        );
        ButtonSegment<bool> side(Key key, int index) {
          return ButtonSegment(
            value: index == 1,
            label: KeyedSubtree(
              key: key,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: fit.insets[index],
                  vertical: AppSpacing.tight,
                ),
                // Fills the segment, so the key covers it whole.
                child: Align(
                  child: _SwitchSide(
                    label: labels[index],
                    picked: picked == index,
                    textScaler: fit.textScaler,
                  ),
                ),
              ),
            ),
          );
        }

        return Align(
          alignment: Alignment.centerRight,
          child: SegmentedButton<bool>(
            key: DiaryMealPageKeys.switchControl,
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size(0, AppSizes.minTapTarget),
              padding: EdgeInsets.zero,
            ),
            segments: [
              side(DiaryMealPageKeys.switchEaten, 0),
              side(DiaryMealPageKeys.switchWithPlanned, 1),
            ],
            selected: {withPlanned},
            onSelectionChanged: (picked) => onChanged(picked.first),
          ),
        );
      },
    );
  }
}

class _SwitchSide extends StatelessWidget {
  const new({
    required this.label,
    required this.picked,
    required this.textScaler,
  });

  final String label;
  final bool picked;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) {
    // The mark stands left of the words on one line; at a large text the
    // words wrap beside it and are never cut.
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.tight,
      children: [
        if (picked)
          const Icon(
            Icons.check_rounded,
            key: DiaryMealPageKeys.switchSelected,
            size: AppMealView.switchMark,
          ),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            textScaler: textScaler,
          ),
        ),
      ],
    );
  }
}

/// How the words of the switch are set so that they keep their room to the
/// round outline: the text scaler (none for the page's own one) and the room
/// that each side keeps at its left and right.
///
/// The largest text size at which every word stands whole comes first, down
/// to the size at text size 100 %; at each size the fewest lines that work.
class _SwitchFit {
  const new({required this.textScaler, required this.insets});

  /// The room of the segments, from the left, at the right text size.
  factory of(
    BuildContext context, {
    required double width,
    required List<String> labels,
    required int picked,
  }) {
    final style = Theme.of(context).textTheme.labelLarge;
    final page = MediaQuery.textScalerOf(context);
    // The factor the page really sets the label with, at its own font size.
    final fontSize = style?.fontSize ?? 1;
    final full = page.scale(fontSize) / fontSize;
    const xs = AppSpacing.xs;
    var scaler = page;
    for (var eff = full; ; eff -= _sizeStep) {
      final last = eff - _sizeStep <= 1;
      if (eff != full) scaler = TextScaler.linear(math.max(1, eff));
      final lineHeight = measureTextHeight(
        context,
        labels.first,
        style,
        textScaler: scaler,
      );
      for (var lines = 1; lines <= _maxLines; lines += 1) {
        final outline = math.max(
          AppSizes.minTapTarget,
          lines * lineHeight + 2 * AppSpacing.tight,
        );
        final radius = outline / 2;
        final reach = radius - AppMealView.switchOutlineGap - _rounding;
        // How far in from the end the corner of a block of height [height]
        // must stand to keep its room to the round end.
        double inward(double height) =>
            radius -
            math.sqrt(math.max(0, reach * reach - height * height / 4));
        double inset(int side, int sideLines) => math.max(
          xs,
          math.max(
            inward(sideLines * lineHeight),
            side == 0 && picked == 0 ? inward(AppMealView.switchMark) : 0,
          ),
        );
        double mark(int side) =>
            side == picked ? AppMealView.switchMark + AppSpacing.tight : 0;
        final natural = [
          for (final (side, label) in labels.indexed)
            2 * inset(side, 1) +
                mark(side) +
                measureTextWidth(context, label, style, textScaler: scaler),
        ].reduce(math.max);
        final segment = math.min(natural, width / 2);
        final insets = <double>[];
        var tallest = 0;
        for (final (side, label) in labels.indexed) {
          final sideLines = [
            for (var n = 1; n <= lines; n += 1)
              if (textFitsWholeWords(
                context,
                label,
                style,
                maxWidth: segment - 2 * inset(side, n) - mark(side),
                maxLines: n,
                textScaler: scaler,
              ))
                n,
          ].firstOrNull;
          if (sideLines == null) break;
          tallest = math.max(tallest, sideLines);
          insets.add(inset(side, sideLines));
        }
        // The outline is as tall as the tallest side needs, and only that
        // height sets how round its ends are.
        if (insets.length == labels.length && tallest == lines) {
          return _SwitchFit(
            textScaler: eff == full ? null : scaler,
            insets: insets,
          );
        }
      }
      if (last) break;
    }
    return _SwitchFit(
      textScaler: full > 1 ? TextScaler.noScaling : null,
      insets: List.filled(labels.length, xs),
    );
  }

  final TextScaler? textScaler;
  final List<double> insets;

  /// A hair of room against rounding in the measuring.
  static const double _rounding = 0.5;

  /// How much the text scale drops from one try to the next.
  static const double _sizeStep = 0.05;

  static const int _maxLines = 3;
}
