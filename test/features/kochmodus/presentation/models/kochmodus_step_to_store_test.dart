import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_stored_step.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../recipes/cook_run_fixtures.dart';

void main() {
  CookRun at(CookRunStep step) => buildCookRun(step: step);

  test('a run that is not stored stores nothing', () {
    for (final step in KochmodusStep.values) {
      expect(kochmodusStepToStore(null, step), isNull);
    }
  });

  test('a paused run stores nothing', () {
    for (final step in KochmodusStep.values) {
      expect(kochmodusStepToStore(at(CookRunStep.paused), step), isNull);
    }
  });

  test('a look at "Utensilien" from cooking or portions stores nothing', () {
    expect(
      kochmodusStepToStore(at(CookRunStep.cook), KochmodusStep.pots),
      isNull,
    );
    expect(
      kochmodusStepToStore(at(CookRunStep.portion), KochmodusStep.pots),
      isNull,
    );
  });

  test('before cooking, "Utensilien" is stored as it is', () {
    expect(
      kochmodusStepToStore(at(CookRunStep.pots), KochmodusStep.pots),
      CookRunStep.pots,
    );
    expect(
      kochmodusStepToStore(at(CookRunStep.assign), KochmodusStep.pots),
      CookRunStep.pots,
    );
  });

  test('moving ahead and back from "Portionen" to "Kochen" is stored', () {
    expect(
      kochmodusStepToStore(at(CookRunStep.pots), KochmodusStep.cook),
      CookRunStep.cook,
    );
    expect(
      kochmodusStepToStore(at(CookRunStep.cook), KochmodusStep.portion),
      CookRunStep.portion,
    );
    expect(
      kochmodusStepToStore(at(CookRunStep.portion), KochmodusStep.cook),
      CookRunStep.cook,
    );
  });
}
