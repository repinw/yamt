import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/diary/presentation/widgets/progress_photo_frame.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_day.dart';
import 'package:yamt/features/progress/presentation/progress_before_after_page.dart';
import 'package:yamt/features/progress/presentation/progress_training_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_bar.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_progress_photo_repository.dart';
import 'tiles_harness.dart';
import 'trends_examples.dart';

const _counted =
    'Gegessen am Tag im Schnitt, seit 11. Sept.: 3 Trainingstage und '
    '2 normale Tage.';

ProgressPhoto _photo(String id, int day, ProgressPhotoPose pose, double kg) =>
    ProgressPhoto(
      id: id,
      day: DateTime(2026, 12, day),
      pose: pose,
      weightKg: kg,
    );

List<String> _shown(WidgetTester tester, Finder within) => [
  for (final frame in tester.widgetList<ProgressPhotoFrame>(
    find.descendant(of: within, matching: find.byType(ProgressPhotoFrame)),
  ))
    frame.photoId,
];

ProgressDay _day(int day, {required bool isTraining}) => ProgressDay(
  day: DateTime(2026, 11, day),
  eatenKcal: isTraining ? 2440 : 2120,
  fatGrams: isTraining ? 80 : 76,
  carbsGrams: isTraining ? 272 : 202,
  proteinGrams: isTraining ? 158 : 157,
  goalKcal: 2200,
  proteinGoalGrams: 0,
  carbsGoalGrams: 0,
  fatGoalGrams: 0,
  isTrainingDay: isTraining,
  isPauseDay: false,
  hasEntries: true,
  isFuture: false,
);

void main() {
  setUpAll(loadAppFonts);
  const photosPath = AppRoutes.homeProgressBeforeAfter;
  const trainingPath = AppRoutes.homeProgressTraining;

  testWidgets('F13: the page shows the change, both photos, and all', (
    tester,
  ) async {
    await pumpTiles(tester);
    await openTile(tester, photosPath);

    final page = find.byType(ProgressBeforeAfterPage);
    for (final words in [
      '−4,9 kg',
      'in 15 Wochen',
      'Vorne',
      'Seitlich',
      'Hinten',
      'Vorher',
      '12. Sept.',
      '82,4 kg',
      'Nachher',
      '27. Dez.',
      '77,5 kg',
      'Vergleichen',
      'Foto hinzufügen',
      'Alle Fotos',
      '2',
    ]) {
      expect(wordsIn(page, words), findsOneWidget, reason: words);
    }
    expect(_shown(tester, page), ['before', 'after']);
  });

  testWidgets('F13: the tile shows the first pose with two photos', (
    tester,
  ) async {
    await pumpTiles(
      tester,
      photos: FakeProgressPhotoRepository(
        photos: [
          _photo('front', 1, ProgressPhotoPose.front, 79),
          _photo('side1', 1, ProgressPhotoPose.side, 79),
          _photo('side2', 27, ProgressPhotoPose.side, 77.6),
        ],
      ),
    );

    expect(_shown(tester, tileOf(photosPath)), ['side1', 'side2']);
    expect(wordsIn(tileOf(photosPath), '−1,4 kg, 3 Wochen'), findsOneWidget);
  });

  testWidgets('F13: the tile with one photo and with none', (tester) async {
    await pumpTiles(
      tester,
      photos: FakeProgressPhotoRepository(
        photos: [_photo('only', 1, ProgressPhotoPose.back, 79)],
      ),
    );
    expect(_shown(tester, tileOf(photosPath)), ['only']);

    await tester.pumpWidget(const SizedBox());
    await pumpTiles(tester, photos: FakeProgressPhotoRepository());
    expect(wordsIn(tileOf(photosPath), 'Noch keine Fotos'), findsOneWidget);
  });

  testWidgets('F14: training days against normal days', (tester) async {
    await pumpTiles(
      tester,
      overrides: [
        weekOverride([
          for (var day = 1; day <= 5; day++) _day(day, isTraining: day <= 3),
        ]),
      ],
    );
    final tile = tileOf(trainingPath);
    for (final words in ['+320 kcal', '+4 g', '+70 g', '+1 g']) {
      expect(wordsIn(tile, words), findsOneWidget, reason: words);
    }

    await openTile(tester, trainingPath);

    final page = find.byType(ProgressTrainingPage);
    for (final words in [
      '+320 kcal',
      'an Trainingstagen',
      'gegen normale Tage',
      '2.440 kcal',
      '2.120 kcal',
      '80 g',
      '76 g',
      '272 g',
      '202 g',
      '158 g',
      '157 g',
      _counted,
    ]) {
      expect(wordsIn(page, words), findsOneWidget, reason: words);
    }
    expect(wordsIn(page, 'Training'), findsNWidgets(4));
    expect(wordsIn(page, 'Normal'), findsNWidgets(4));
    expect(
      find.descendant(of: page, matching: find.byType(ProgressDetailBar)),
      findsNWidgets(8),
    );
  });

  for (final (isTraining, hint) in [
    (true, 'Noch keine normalen Tage mit Essen im Tagebuch.'),
    (false, 'Noch keine Trainingstage mit Essen im Tagebuch.'),
  ]) {
    testWidgets('F14: one kind of days only says „$hint“', (tester) async {
      await pumpTiles(
        tester,
        overrides: [
          weekOverride([_day(1, isTraining: isTraining)]),
        ],
      );
      expect(wordsIn(tileOf(trainingPath), hint), findsOneWidget);

      await openTile(tester, trainingPath);
      final page = find.byType(ProgressTrainingPage);
      expect(wordsIn(page, hint), findsOneWidget);
      expect(
        find.descendant(of: page, matching: find.byType(ProgressDetailBar)),
        findsNothing,
      );
    });
  }
}
