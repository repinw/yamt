/// Share of the kcal target that a day may miss it by, either way, and still
/// be on target (5 %): the budget card then wears its gold foil and the diary
/// calendar counts the day as "im Ziel".
const double _dayTargetBand = 0.05;

/// Whether [kcal] is on [targetKcal], the budget of the day; never without
/// a target.
///
/// The one place that sets this limit, for the budget card and the calendar.
bool hitsDayTarget({required double kcal, required double targetKcal}) =>
    targetKcal > 0 && (kcal - targetKcal).abs() <= targetKcal * _dayTargetBand;
