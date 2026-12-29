import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Gives the pictures of all food rows below it one width, that of the widest
/// kcal, so that the macro columns of a day line up.
class DiaryPictureWidth extends StatelessWidget {
  /// Measures the rows of [sections] for [child].
  const new({required this.sections, required this.child, super.key});

  /// The meal times whose rows [child] shows.
  final Iterable<DiaryMealSection> sections;

  /// The rows.
  final Widget child;

  /// The width of a row's picture; without a shared one that of its own
  /// [kcal].
  static double of(BuildContext context, String? kcal) =>
      context.dependOnInheritedWidgetOfExactType<_PictureWidth>()?.width ??
      _widthFor(context, [?kcal]);

  static double _widthFor(BuildContext context, Iterable<String> kcal) =>
      AppKcalPicture.widthFor(
        context,
        kcal,
        barHeight: AppFoodLabel.rowKcalBar,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _PictureWidth(
      width: _widthFor(context, [
        for (final section in sections) ...[
          for (final group in section.entryGroups) ...[
            ?diaryEntryKcal(l10n, group.combined),
            for (final entry in group.entries) ...[
              ?diaryEntryKcal(l10n, entry),
              if (entry.combinedFoods case final foods?)
                for (final food in foods) appKcalText(l10n, food.totalKcal),
            ],
          ],
          for (final plan in section.plannedEntries)
            ?diaryEntryKcal(l10n, plan),
        ],
      ]),
      child: child,
    );
  }
}

class _PictureWidth extends InheritedWidget {
  const new({required this.width, required super.child});

  final double width;

  @override
  bool updateShouldNotify(_PictureWidth oldWidget) => width != oldWidget.width;
}

/// The kcal of [entry] for the bar at its picture; null while they are not
/// known.
String? diaryEntryKcal(AppLocalizations l10n, DiaryMealEntry entry) =>
    entry.nutritionPending
    ? null
    : appKcalText(l10n, entry.totalKcal, estimated: entry.nutritionEstimated);
