import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_section.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_photo_tile.dart';
import 'package:yamt/l10n/app_localizations_de.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_progress_photo_repository.dart';
import '../../../helpers/progress_photo_harness.dart';
import 'acceptance_harness.dart';

FakeProgressPhotoRepository _examples() =>
    FakeProgressPhotoRepository(photos: progressPhotoExamples());

Finder _inButton(Key key, String label) =>
    find.descendant(of: find.byKey(key), matching: find.text(label));

int _lines(WidgetTester tester, Finder label) {
  final paragraph = tester.renderObject<RenderParagraph>(label);
  return paragraph
      .getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: paragraph.text.toPlainText().length,
        ),
      )
      .length;
}

Future<void> _pumpAt320(WidgetTester tester, double textScale) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpPhotoArea(tester, photos: _examples());
  // 320 dp wide at the test pixel ratio of 3.
  tester.view.physicalSize = const Size(960, 4000);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K5: the add button says Foto hinzufügen', (tester) async {
    await pumpPhotoArea(tester, photos: _examples());

    expect(
      _inButton(ProgressPhotoSection.addKey, 'Foto hinzufügen'),
      findsOneWidget,
    );
  });

  testWidgets('K6: no add button in a past goal, Alle Fotos and Vergleichen '
      'stay', (tester) async {
    await pumpPhotoArea(
      tester,
      scope: const ProgressPastGoalScope(1),
      twoGoals: true,
      photos: _examples(),
    );

    expect(find.byKey(ProgressPhotoSection.addKey), findsNothing);
    expect(
      _inButton(ProgressPhotoSection.allKey, 'Alle Fotos'),
      findsOneWidget,
    );
    expect(
      _inButton(ProgressPhotoSection.compareKey, 'Vergleichen'),
      findsOneWidget,
    );
  });

  testWidgets('K7: with large text the add button stands on its own line', (
    tester,
  ) async {
    await _pumpAt320(tester, 1.3);

    for (final (key, label) in [
      (ProgressPhotoSection.allKey, 'Alle Fotos'),
      (ProgressPhotoSection.compareKey, 'Vergleichen'),
      (ProgressPhotoSection.addKey, 'Foto hinzufügen'),
    ]) {
      expect(_lines(tester, _inButton(key, label)), 1, reason: label);
    }
    final all = tester.getRect(find.byKey(ProgressPhotoSection.allKey));
    final compare = tester.getRect(find.byKey(ProgressPhotoSection.compareKey));
    final add = tester.getRect(find.byKey(ProgressPhotoSection.addKey));
    expect(add.top, greaterThanOrEqualTo(compare.bottom));
    expect(all.top, greaterThanOrEqualTo(add.bottom));
  });

  testWidgets('K7: with normal text both buttons stand on one line, Alle '
      'Fotos below', (tester) async {
    await _pumpAt320(tester, 1);

    final all = tester.getRect(find.byKey(ProgressPhotoSection.allKey));
    final compare = tester.getRect(find.byKey(ProgressPhotoSection.compareKey));
    final add = tester.getRect(find.byKey(ProgressPhotoSection.addKey));
    expect((add.center.dy - compare.center.dy).abs(), lessThan(8));
    expect(all.top, greaterThanOrEqualTo(add.bottom));
  });

  testWidgets('K8: no photo of the pose: both tiles show a hint, no bare '
      'dash', (tester) async {
    await pumpPhotoArea(tester, photos: _examples());

    await choosePose(tester, ProgressPhotoPose.back);

    expect(find.byKey(ProgressPhotoTile.emptyHintKey), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(ProgressPhotoTile),
        matching: find.text('–'),
      ),
      findsNothing,
    );
  });

  testWidgets('K8: one photo of the pose: only the Nachher tile shows the '
      'hint', (tester) async {
    await pumpPhotoArea(tester, photos: _examples());

    await choosePose(tester, ProgressPhotoPose.side);

    final hint = find.byKey(ProgressPhotoTile.emptyHintKey);
    expect(hint, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ProgressPhotoTile),
        matching: find.text('–'),
      ),
      findsNothing,
    );
    final after = find.ancestor(
      of: hint,
      matching: find.byType(ProgressPhotoTile),
    );
    expect(
      find.descendant(
        of: after,
        matching: find.text(AppLocalizationsDe().progressPhotosAfter),
      ),
      findsOneWidget,
    );
  });

  // Rows of the K9 table: photos of the chosen pose in the scope.
  final rows =
      <
        ({
          String name,
          ProgressScope scope,
          bool twoGoals,
          ProgressPhotoPose pose,
          bool enabled,
        })
      >[
        (
          name: '0 photos',
          scope: ProgressScope.all,
          twoGoals: false,
          pose: ProgressPhotoPose.back,
          enabled: false,
        ),
        (
          name: '1 photo',
          scope: ProgressScope.all,
          twoGoals: false,
          pose: ProgressPhotoPose.side,
          enabled: false,
        ),
        (
          name: '1 photo in a past goal',
          scope: const ProgressPastGoalScope(1),
          twoGoals: true,
          pose: ProgressPhotoPose.front,
          enabled: false,
        ),
        (
          name: '2 photos',
          scope: ProgressScope.goal,
          twoGoals: false,
          pose: ProgressPhotoPose.front,
          enabled: true,
        ),
        (
          name: '3 photos',
          scope: ProgressScope.all,
          twoGoals: false,
          pose: ProgressPhotoPose.front,
          enabled: true,
        ),
        (
          name: '1 photo, 2 of another pose',
          scope: ProgressScope.goal,
          twoGoals: false,
          pose: ProgressPhotoPose.side,
          enabled: false,
        ),
      ];
  for (final row in rows) {
    testWidgets('K9: Vergleichen with ${row.name} is '
        '${row.enabled ? 'enabled' : 'disabled'}', (tester) async {
      await pumpPhotoArea(
        tester,
        scope: row.scope,
        twoGoals: row.twoGoals,
        photos: _examples(),
      );

      await choosePose(tester, row.pose);

      final compare = tester.widget<FilledButton>(
        find.byKey(ProgressPhotoSection.compareKey),
      );
      expect(compare.onPressed != null, row.enabled);
    });
  }
}
