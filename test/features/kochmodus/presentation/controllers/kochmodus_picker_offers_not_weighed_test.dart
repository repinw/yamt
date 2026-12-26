import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_picker_offers.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

// P28 (PR review 2026-12-27), the picker "Welches nimmst du?": jar of 10 g;
// another cooking has a take of 10 g on it. A "nicht gewogen" take of that
// cooking gives way: my line, "nicht gewogen" too and needing 6 g, finds the
// whole 10 g, as an open line does. A firm take of 10 g still holds it.

InventoryItem _jar() => stockItem('jar', 10).copyWith(name: 'Paprikapulver');

// [firm] is what other cookings hold firmly, [all] what they hold together
// with their "nicht gewogen" takes.
KochmodusView _view(
  CookRun run, {
  Map<String, int> firm = const {},
  Map<String, int>? all,
}) => buildKochmodusView(
  run: run,
  saved: true,
  ended: false,
  busy: false,
  reopened: false,
  finished: null,
  tab: null,
  items: [_jar()],
  otherReservations: firm,
  allReservations: all ?? firm,
  utensils: const [],
  parser: const TemplateIngredientParser(),
);

CookRun _mine({required bool notWeighed}) {
  final run = buildCookRun(
    lines: [
      textLine('a', '6 g Paprikapulver', settlement: assigned({'jar': 6})),
    ],
  );
  return notWeighed ? run.withEstimateNotWeighed('a') : run;
}

void main() {
  test('the other cooking\'s "nicht gewogen" 10 g, my line "nicht gewogen" '
      'needing 6 g: 10 available, not held', () {
    final view = _view(_mine(notWeighed: true), all: const {'jar': 10});

    final offer = kochmodusOffers(view, 'a').single;
    expect(offer.available, 10);
    expect(offer.held, isFalse);
    expect(kochmodusHeldItemIds(view, 'a'), isNot(contains('jar')));
  });

  test('the same for an open line: 10 available, not held', () {
    final open = buildCookRun(lines: [textLine('a', '6 g Paprikapulver')]);
    final view = _view(open, all: const {'jar': 10});

    final offer = kochmodusOffers(view, 'a').single;
    expect(offer.available, 10);
    expect(offer.held, isFalse);
  });

  test('counter-case: a firm take of 10 g by the other cooking: 0 available, '
      'held', () {
    final view = _view(_mine(notWeighed: true), firm: const {'jar': 10});

    final offer = kochmodusOffers(view, 'a').single;
    expect(offer.available, 0);
    expect(offer.held, isTrue);
    expect(kochmodusHeldItemIds(view, 'a'), {'jar'});
  });
}
