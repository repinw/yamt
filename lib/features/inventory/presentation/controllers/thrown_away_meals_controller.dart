import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'thrown_away_meals_controller.g.dart';

/// Ids of the Vorrat meals that this device throws away whole. Their pages
/// close without reporting them as gone, because the throw-away says what
/// happened. The delete commits in the background, so a page usually hears of
/// it only after the save has returned. A mark ends once a page has closed on
/// it: should the meal come back, for example because the server rejected the
/// delete, a later removal by someone else is reported.
@Riverpod(keepAlive: true)
class ThrownAwayMealsController extends _$ThrownAwayMealsController {
  @override
  Set<String> build() => const {};

  /// Marks [mealId] before it is deleted.
  void add(String mealId) => state = {...state, mealId};

  /// Takes the mark back.
  void remove(String mealId) => state = {...state}..remove(mealId);
}
