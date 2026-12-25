import 'package:yamt/features/calories/domain/calorie_entry.dart';

/// Whether [entry] counts pieces whose weight nobody knows, such as
/// "2 Stück Eier": each piece stands as an amount of 1 without any value.
bool isUnweighedPieceEntry(CalorieEntry entry) =>
    entry.portionAmount == 1 &&
    entry.totalKcal == 0 &&
    entry.per100Kcal == 0 &&
    entry.per100Protein == 0 &&
    entry.per100Carbs == 0 &&
    entry.per100Fat == 0;
