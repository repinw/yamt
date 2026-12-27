// KI4: old recipes get their pictures one after another, in the order the
// Kochbuch shows them (B41: never cooked recipes, newest added first).
//
// Red for the right reason today: the AI is never asked, `ai.calls` is 0.
import 'package:flutter_test/flutter_test.dart';

import 'ki_harness.dart';

void main() {
  testWidgets('KI4: one call at a time, in list order; recipes with an own '
      'photo are skipped; each row shows its picture', (tester) async {
    final stage = await PictureStage.open(
      recipes: [
        pictureRecipe('old', added: DateTime.utc(2026, 10)),
        pictureRecipe('mid', added: DateTime.utc(2026, 11, 15)),
        pictureRecipe(
          'own',
          added: DateTime.utc(2026, 12, 21),
          imageUrl: ownPhotoUrl,
        ),
        pictureRecipe('new', added: DateTime.utc(2026, 12, 20)),
      ],
    );
    stage.ai.latency = const Duration(milliseconds: 300);

    await stage.start(tester);
    await tester.pump(const Duration(seconds: 3));
    await stage.pumpWork(tester);

    expect(stage.ai.maxInFlight, 1, reason: 'never two calls at once');
    expect(stage.ai.calls, 3, reason: 'one picture for each of three');
    expect(
      [
        for (final prompt in stage.ai.prompts)
          for (final id in ['new', 'mid', 'old'])
            if (prompt.contains('Zutat-$id')) id,
      ],
      ['new', 'mid', 'old'],
      reason: 'in the order of the Kochbuch',
    );
    expect(
      stage.ai.prompts.any((prompt) => prompt.contains('Zutat-own')),
      isFalse,
      reason: 'a recipe with an own photo is skipped',
    );
    await stage.showKochbuch(tester);
    for (final id in ['new', 'mid', 'old']) {
      expect(rowPhotoUrl(id), isNotNull, reason: 'row $id shows its picture');
    }
    expect(rowPhotoUrl('own'), ownPhotoUrl);
    await stage.finish(tester);
  });

  testWidgets('KI4: a new recipe that comes during the backlog takes its '
      'place in list order', (tester) async {
    final stage = await PictureStage.open(
      recipes: [
        pictureRecipe('old', added: DateTime.utc(2026, 10)),
        pictureRecipe('mid', added: DateTime.utc(2026, 11, 15)),
        pictureRecipe('new', added: DateTime.utc(2026, 12, 20)),
      ],
    );
    stage.ai.holdNext();
    await stage.start(tester);
    expect(stage.ai.calls, 1, reason: 'the first of the list is under way');

    await stage.app.templates.save(
      pictureRecipe('newest', added: DateTime.utc(2026, 12, 22)),
    );
    await stage.pumpWork(tester);
    stage.ai.release();
    await tester.pump(const Duration(seconds: 3));
    await stage.pumpWork(tester);

    expect(
      [
        for (final prompt in stage.ai.prompts)
          for (final id in ['newest', 'new', 'mid', 'old'])
            if (RegExp('Zutat-$id\\b').hasMatch(prompt)) id,
      ],
      ['new', 'newest', 'mid', 'old'],
    );
    await stage.finish(tester);
  });
}
