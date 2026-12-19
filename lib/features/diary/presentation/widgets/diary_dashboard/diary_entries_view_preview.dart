import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

/// A tiny drawing of the food list in one of its views, for the view choice.
class DiaryEntriesViewPreview extends StatelessWidget {
  /// Creates the drawing of the view with the mode id [view].
  const new({required this.view, super.key});

  /// Mode id of the view, one of the food list's four views.
  final String view;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return switch (view) {
      DiaryTileModes.bars => const _Bars(),
      DiaryTileModes.list => _List(line: colors.outline),
      DiaryTileModes.pictures => _Pictures(
        line: colors.outline,
        accent: colors.primary,
        second: colors.onSurfaceVariant,
        ring: colors.surface,
      ),
      _ => _Table(line: colors.outline),
    };
  }
}

Widget _box(
  Color color, {
  double? width,
  double? height,
  double radius = AppRadius.xs,
}) => DecoratedBox(
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
  ),
  child: SizedBox(width: width, height: height),
);

class _Bars extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _box(
          colors.primary,
          height: AppMealView.previewBar,
          radius: AppRadius.pill,
        ),
        _box(
          FoodLabelColors.of(context).over,
          height: AppMealView.previewBar,
          radius: AppRadius.pill,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: 0.4,
            child: _box(
              colors.primary,
              height: AppMealView.previewBar,
              radius: AppRadius.pill,
            ),
          ),
        ),
      ],
    );
  }
}

class _List extends StatelessWidget {
  const new({required this.line});

  final Color line;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (var i = 0; i < 4; i++)
        Row(
          spacing: AppSpacing.tight,
          children: [
            _box(line, width: AppSpacing.xs, height: AppSpacing.xs),
            Expanded(child: _box(line, height: AppSpacing.tight)),
          ],
        ),
    ],
  );
}

class _Pictures extends StatelessWidget {
  const new({
    required this.line,
    required this.accent,
    required this.second,
    required this.ring,
  });

  final Color line;
  final Color accent;
  final Color second;
  final Color ring;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < 2; i++)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.tight,
          children: [
            _box(accent, width: AppSpacing.xxxxl, height: AppSpacing.xxs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _box(
                  line,
                  width: AppMealView.previewThumb,
                  height: AppMealView.previewThumb,
                ),
                Transform.translate(
                  offset: const Offset(-AppSpacing.tight, 0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: ring),
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: _box(
                      second,
                      width: AppMealView.previewThumb,
                      height: AppMealView.previewThumb,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
    ],
  );
}

class _Table extends StatelessWidget {
  const new({required this.line});

  final Color line;

  @override
  Widget build(BuildContext context) {
    final accents = MetricAccentColors.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 4; i++)
          Row(
            spacing: AppSpacing.tight,
            children: [
              Expanded(child: _box(line, height: AppSpacing.tight)),
              for (final color in [accents.protein, accents.carbs, accents.fat])
                _box(
                  color,
                  width: AppMealView.previewDot,
                  height: AppMealView.previewDot,
                  radius: AppRadius.pill,
                ),
            ],
          ),
      ],
    );
  }
}
