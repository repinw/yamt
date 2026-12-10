// Shared setup of the load error tests E2 to E4 (CRITERIA.md "Ladefehler
// sichtbar"): the harness' fixed TDEE override is dropped, so the real offsets
// provider reads the entries since the run's start from the log repository.
import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:yamt/features/calories/domain/calorie_entry.dart';

import 'acceptance_harness.dart';

/// The account of the test; the real daily TDEE provider runs (the
/// harness' fixed offsets are dropped), fed by the entries since the run's
/// start.
class TdeeLoadHarness extends DiaryAcceptanceHarness {
  /// Creates the account on the run's Thursday. Without
  /// [entriesSinceRunStart] the test sets `log.onWatchEntriesFrom` itself.
  new({Stream<List<CalorieEntry>>? entriesSinceRunStart})
    : super(now: morningOf(runDay(3))) {
    if (entriesSinceRunStart != null) {
      log.onWatchEntriesFrom = (_) => entriesSinceRunStart;
    }
  }

  @override
  List<Override> overrides() {
    final all = super.overrides();
    return all.sublist(0, all.length - 1);
  }
}
