import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_guide_index.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

KochmodusView _view(int guideStep) => buildKochmodusView(
  run: buildCookRun(
    step: CookRunStep.cook,
    pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
    steps: const ['Eins.', 'Zwei.', 'Drei.'],
    lines: [textLine('l', 'Salz')],
  ).copyWith(withGuide: true, guideStep: guideStep),
  saved: true,
  ended: false,
  busy: false,
  reopened: false,
  finished: null,
  tab: null,
  items: const [],
  otherReservations: const {},
  utensils: const [],
  parser: const TemplateIngredientParser(),
);

void main() {
  group('kochmodusGuideIndex', () {
    test('is the guide step of the run', () {
      expect(kochmodusGuideIndex(_view(0)), 0);
      expect(kochmodusGuideIndex(_view(1)), 1);
      expect(kochmodusGuideIndex(_view(2)), 2);
    });

    test('holds a guide step beyond the end at the last step', () {
      expect(kochmodusGuideIndex(_view(3)), 2);
      expect(kochmodusGuideIndex(_view(40)), 2);
    });
  });
}
