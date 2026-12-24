import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_page_place.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../recipes/cook_run_fixtures.dart';

// K33: the place of the shared cooking that one page shows. What another
// member stores takes the page only forward, and not at all once the cook
// moved by hand.
void main() {
  CookRun stored(CookRunStep step, {int guide = 0}) => buildCookRun(
    step: step,
    steps: const ['a', 'b', 'c', 'd', 'e', 'f'],
  ).guideTo(guide);

  group('follow', () {
    test('takes the stored place the first time', () {
      final place = KochmodusPagePlace()
        ..follow(stored(CookRunStep.cook, guide: 3));

      expect(place.step, KochmodusStep.cook);
      expect(place.guide, 3);
      expect(place.moved, isFalse);
    });

    test('goes forward in the guide', () {
      final place = KochmodusPagePlace()
        ..follow(stored(CookRunStep.cook, guide: 2))
        ..follow(stored(CookRunStep.cook, guide: 5));

      expect(place.step, KochmodusStep.cook);
      expect(place.guide, 5);
    });

    test('goes forward to a later tab', () {
      final place = KochmodusPagePlace()
        ..follow(stored(CookRunStep.cook, guide: 2))
        ..follow(stored(CookRunStep.portion, guide: 2));

      expect(place.step, KochmodusStep.portion);
    });

    test('does not go back in the guide', () {
      final place = KochmodusPagePlace()
        ..follow(stored(CookRunStep.cook, guide: 4))
        ..follow(stored(CookRunStep.cook, guide: 1));

      expect(place.guide, 4);
    });

    test('does not go back to an earlier tab: the page stays on its step', () {
      final place = KochmodusPagePlace()
        ..follow(stored(CookRunStep.cook, guide: 3))
        ..follow(stored(CookRunStep.pots, guide: 3));

      expect(place.step, KochmodusStep.cook);
      expect(place.guide, 3);
    });

    test('does not follow once the cook moved by hand', () {
      final place = KochmodusPagePlace()
        ..follow(stored(CookRunStep.cook, guide: 2))
        ..move(KochmodusStep.cook, stored(CookRunStep.cook), guide: 2)
        ..follow(stored(CookRunStep.portion, guide: 5));

      expect(place.step, KochmodusStep.cook);
      expect(place.guide, 2);
    });
  });

  group('move', () {
    test('shows the place at once and marks the page as moved', () {
      final place = KochmodusPagePlace()
        ..follow(stored(CookRunStep.cook, guide: 3))
        ..move(KochmodusStep.pots, stored(CookRunStep.cook, guide: 3));

      expect(place.step, KochmodusStep.pots);
      expect(place.guide, 3);
      expect(place.moved, isTrue);
    });

    test('stores nothing for a cooking that is not stored yet', () {
      final edit = KochmodusPagePlace().move(KochmodusStep.cook, null);

      expect(edit, isNull);
    });

    test('a look at Utensilien or Bereitlegen from a step stores no step '
        'back (K38, 2026-12-24)', () {
      final edit = KochmodusPagePlace().move(
        KochmodusStep.pots,
        stored(CookRunStep.cook, guide: 3),
      );

      final run = stored(CookRunStep.cook, guide: 3);
      expect((edit?.call(run) ?? run).step, CookRunStep.cook);
      expect((edit?.call(run) ?? run).guideStep, 3);
    });

    test('a cooking stored at the pots stays there (K38)', () {
      final edit = KochmodusPagePlace().move(
        KochmodusStep.pots,
        stored(CookRunStep.pots),
      );

      final run = stored(CookRunStep.pots);
      expect((edit?.call(run) ?? run).step, CookRunStep.pots);
    });

    test('stores the step of the guide', () {
      final edit = KochmodusPagePlace().move(
        KochmodusStep.cook,
        stored(CookRunStep.cook),
        guide: 4,
      );

      expect(edit!(stored(CookRunStep.cook)).guideStep, 4);
    });

    test('stores a guide step even where the cooking is not stored yet', () {
      final edit = KochmodusPagePlace().move(null, null, guide: 2);

      expect(edit, isNotNull);
    });

    test('runs the change it is given before the move', () {
      final edit = KochmodusPagePlace().move(
        KochmodusStep.portion,
        stored(CookRunStep.cook),
        also: (run) => run.guideTo(1),
      );

      final run = edit!(stored(CookRunStep.cook, guide: 5));

      expect(run.guideStep, 1);
      expect(run.step, CookRunStep.portion);
    });

    test('does not store a tab of a paused run', () {
      final edit = KochmodusPagePlace().move(
        KochmodusStep.cook,
        stored(CookRunStep.paused),
        guide: 1,
      );

      expect(edit!(stored(CookRunStep.paused)).step, CookRunStep.paused);
    });
  });

  group('advance', () {
    test('without a tab it does nothing', () {
      final place = KochmodusPagePlace()..follow(stored(CookRunStep.cook));

      place.advance(null)();

      expect(place.step, KochmodusStep.cook);
      expect(place.moved, isFalse);
    });

    test('opens the tab once the change is stored', () {
      final place = KochmodusPagePlace()..follow(stored(CookRunStep.cook));

      final open = place.advance(KochmodusStep.portion);
      expect(place.step, KochmodusStep.cook, reason: 'not before the write');
      open();

      expect(place.step, KochmodusStep.portion);
      expect(place.moved, isTrue);
    });

    test('does not open it when the cook opened another place meanwhile', () {
      final place = KochmodusPagePlace()..follow(stored(CookRunStep.cook));

      final open = place.advance(KochmodusStep.portion);
      place.move(KochmodusStep.pots, stored(CookRunStep.cook));
      open();

      expect(place.step, KochmodusStep.pots);
    });
  });
}
