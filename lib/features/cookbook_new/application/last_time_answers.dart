import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';

part 'last_time_answers.g.dart';

/// What the cook answered at "Wie letztes Mal" of the cooking [cookingId] for
/// other portions than cooked; the next cooking asks anew. It lasts while the
/// recipe page is open, and a cooking started from the page takes it; nothing
/// of it is stored.
@riverpod
class LastTimeAnswersState extends _$LastTimeAnswersState {
  @override
  LastTimeAnswers build(String cookingId) => noLastTimeAnswers;

  /// "Bei 850 g bleiben": the line at [place] keeps its amount.
  void keep(int place) =>
      state = (kept: {...state.kept, place}, original: state.original);

  /// "Original: 500 g": the line at [place] takes the Original's amount.
  void useOriginal(int place) =>
      state = (kept: state.kept, original: {...state.original, place});
}
