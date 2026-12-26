import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';

part 'kochmodus_heard_controller.g.dart';

/// What the cook said or typed last, and the lines that it weighed.
typedef KochmodusHeard = ({String text, bool typed, Set<String> weighed});

/// What was said or typed last while cooking the [KochmodusTarget] on the step
/// [step], `null` without steps. The foot of the page shows it ("Gehört: …"),
/// so it goes when the cook goes to another step or place.
@riverpod
class KochmodusHeardController extends _$KochmodusHeardController {
  @override
  KochmodusHeard? build(KochmodusTarget target, int? step) => null;

  /// The cook said [text], or typed it with [typed].
  void hear(String text, {required bool typed}) =>
      state = (text: text, typed: typed, weighed: const {});

  /// What was heard last weighed the line [lineId].
  void weighed(String lineId) {
    final heard = state;
    if (heard == null) return;
    state = (
      text: heard.text,
      typed: heard.typed,
      weighed: {...heard.weighed, lineId},
    );
  }
}
