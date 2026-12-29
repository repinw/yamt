import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/health/application/manual_health_weight_entries_controller.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/application/progress_intake_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/models/progress_chart_window.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_progress_photo_repository.dart';
import '../../calories/support/fake_calories_repositories.dart';
import 'tiles_harness.dart';

const List<String> _pages = [
  AppRoutes.homeProgressWeight,
  AppRoutes.homeProgressTdee,
  AppRoutes.homeProgressWeek,
  AppRoutes.homeProgressBeforeAfter,
  AppRoutes.homeProgressTraining,
];
const _failed = 'Dieser Bereich konnte nicht geladen werden.';

Iterable<RenderParagraph> _paragraphs(WidgetTester tester) =>
    tester.renderObjectList<RenderParagraph>(
      find.byWidgetPredicate((widget) => widget is RichText),
    );

/// Fails when a word breaks inside, is cut, or runs out of the screen.
void _expectWholeWords(WidgetTester tester, String where) {
  expect(tester.takeException(), isNull, reason: where);
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  for (final paragraph in _paragraphs(tester)) {
    final text = paragraph.text.toPlainText();
    expect(paragraph.didExceedMaxLines, isFalse, reason: '$where: $text');
    for (final word in RegExp(r'\S+').allMatches(text)) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      final reason = '$where: „${word[0]}“ in „$text“';
      // A number and its small unit differ in height, not in line.
      final bottom = boxes.map((box) => box.bottom).toSet();
      final height = paragraph.getFullHeightForCaret(
        TextPosition(offset: word.start),
      );
      expect(
        bottom.every((other) => (other - bottom.first).abs() < height / 2),
        isTrue,
        reason: reason,
      );
      for (final box in boxes) {
        final left = paragraph.localToGlobal(Offset(box.left, 0)).dx;
        final right = paragraph.localToGlobal(Offset(box.right, 0)).dx;
        expect(left, greaterThanOrEqualTo(-.5), reason: reason);
        expect(right, lessThanOrEqualTo(width + .5), reason: reason);
        expect(
          box.right,
          lessThanOrEqualTo(paragraph.size.width + 1),
          reason: reason,
        );
      }
    }
  }
}

/// Pumps 20 frames and fails when a loading state shows in one of them.
Future<void> _expectCalm(WidgetTester tester) async {
  for (var frame = 0; frame < 20; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(ProgressSectionLoading), findsNothing);
  }
  await tester.pumpAndSettle();
}

ProviderContainer _container(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(ProgressPage, skipOffstage: false)),
);

/// Lets the diary answer slowly, so a reload takes a few frames.
void _slow(FakeCalorieLogRepository log) =>
    log.onReadEntriesInRange = (start, end) async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      return [
        for (final entry in log.entries)
          if (!entry.loggedAt.isBefore(start) && entry.loggedAt.isBefore(end))
            entry,
      ];
    };

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F18: nutrients have their full names in one order', (
    tester,
  ) async {
    await pumpTiles(tester);
    const names = ['Fett', 'Kohlenhydrate', 'Eiweiß'];
    void expectNames(String where) {
      final all = [
        for (final paragraph in _paragraphs(tester))
          paragraph.text.toPlainText(),
      ];
      final shown = [
        for (final text in all)
          for (final name in names)
            if (text == name || text.startsWith('$name ')) name,
      ];
      expect(shown.length % 3, 0, reason: where);
      for (final (index, name) in shown.indexed) {
        expect(name, names[index % 3], reason: where);
      }
      for (final text in all) {
        expect(
          RegExp(r'(^|\s)(F|K|E|KH)(\s|$)').hasMatch(text),
          isFalse,
          reason: '$where: $text',
        );
      }
      expect(
        shown.isEmpty,
        where == AppRoutes.homeProgressWeight ||
            where == AppRoutes.homeProgressBeforeAfter,
        reason: where,
      );
    }

    expectNames('start');
    for (final path in _pages) {
      await openTile(tester, path);
      expectNames(path);
      await goBack(tester);
    }
  });

  for (final width in [360.0, 411.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      for (final dark in [false, true]) {
        testWidgets('F19: whole words at $scale on $width dp, dark: $dark', (
          tester,
        ) async {
          await pumpTiles(
            tester,
            size: Size(width, 2600),
            textScale: scale,
            dark: dark,
          );
          _expectWholeWords(tester, 'start');
          for (final path in _pages) {
            await openTile(tester, path);
            _expectWholeWords(tester, path);
            await goBack(tester);
          }
        });
      }
    }
  }

  testWidgets('F19: the largest text puts all tiles in one column', (
    tester,
  ) async {
    await pumpTiles(tester, size: const Size(360, 2600), textScale: 2);

    expect({
      for (final path in _pages) tester.getTopLeft(tileOf(path)).dx,
    }, hasLength(1));
  });

  testWidgets('F20: a saved weight shows without a loading state', (
    tester,
  ) async {
    await pumpTiles(tester);
    await openTile(tester, AppRoutes.homeProgressWeight);
    await tester.tap(
      find.byKey(ProgressChartPeriod.rangeKey(ProgressChartRange.fourWeeks)),
    );
    await tester.pumpAndSettle();
    expect(find.text('75,3 kg'), findsNothing);

    unawaited(
      _container(tester)
          .read(manualHealthWeightEntriesControllerProvider.notifier)
          .saveEntry(day: DateTime(2026, 12, 29), weightKg: 75.3),
    );
    await _expectCalm(tester);

    expect(find.text('75,3 kg'), findsOneWidget);
    expect(find.text('2. Dez. – 29. Dez.'), findsOneWidget);
  });

  testWidgets('F20: a new meal shows without a loading state', (tester) async {
    final log = FakeCalorieLogRepository(initialEntries: tilesEntries());
    await pumpTiles(tester, log: log);
    await openTile(tester, AppRoutes.homeProgressWeek);
    expect(find.textContaining('1.480', findRichText: true), findsOneWidget);
    _slow(log);

    await log.saveEntry(tilesEntry(DateTime(2026, 12, 29), 1600));
    // The diary marks its change like this after every save.
    _container(tester)
        .read(calorieOverviewRevisionProvider.notifier)
        .markChanged();
    await _expectCalm(tester);

    expect(find.textContaining('1.600', findRichText: true), findsOneWidget);
  });

  testWidgets('F20: a new photo shows without a loading state', (tester) async {
    final photos = FakeProgressPhotoRepository(photos: tilesPhotos());
    await pumpTiles(tester, photos: photos);
    await openTile(tester, AppRoutes.homeProgressBeforeAfter);

    unawaited(
      photos.savePhoto(
        day: DateTime(2026, 12, 29),
        pose: ProgressPhotoPose.front,
        imageBytes: Uint8List(1),
        weightKg: 77.1,
      ),
    );
    await _expectCalm(tester);

    expect(find.text('77,1 kg'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('F20: a failed part says so, the others work', (tester) async {
    await pumpTiles(
      tester,
      photos: FakeProgressPhotoRepository()
        ..watchError = Exception('no photos'),
      overrides: [
        progressIntakeProvider(ProgressScope.goal)
            .overrideWith((ref) async => throw Exception('no diary')),
      ],
    );
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();

    for (final (path, fails) in [
      (AppRoutes.homeProgressWeight, false),
      (AppRoutes.homeProgressTdee, false),
      (AppRoutes.homeProgressWeek, true),
      (AppRoutes.homeProgressBeforeAfter, true),
      (AppRoutes.homeProgressTraining, true),
    ]) {
      expect(
        wordsIn(tileOf(path), _failed),
        fails ? findsOneWidget : findsNothing,
        reason: path,
      );
      await openTile(tester, path);
      expect(
        find.text(_failed),
        fails ? findsOneWidget : findsNothing,
        reason: path,
      );
      await goBack(tester);
    }
  });
}
