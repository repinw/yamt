import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/progress_page.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_scope_switch.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'tiles_harness.dart';

const String _weight = AppRoutes.homeProgressWeight;
const String _tdee = AppRoutes.homeProgressTdee;
const String _week = AppRoutes.homeProgressWeek;
const String _photos = AppRoutes.homeProgressBeforeAfter;
const String _training = AppRoutes.homeProgressTraining;

ScrollPosition _scroll(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ProgressPage),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

bool _isPicked(WidgetTester tester, Key key) =>
    tester.widget<ChoiceChip>(find.byKey(key)).selected;

Future<void> _pickEarlier(WidgetTester tester, int number) async {
  await tester.tap(find.byKey(ProgressScopeSwitch.goalMenuKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ProgressScopeSwitch.goalEntryKey(number)));
  await tester.pumpAndSettle();
}

final Finder _forecast = find.textContaining('um den');

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F1: all tiles stand above the bar without scrolling', (
    tester,
  ) async {
    await pumpTiles(tester, size: const Size(411, 844));

    Rect box(String path) => tester.getRect(tileOf(path));
    final chips = tester.getRect(find.byType(ProgressScopeSwitch));
    expect(box(_weight).top, greaterThanOrEqualTo(chips.bottom));
    expect(box(_tdee).top, greaterThan(box(_weight).bottom));
    expect(box(_week).top, box(_tdee).top);
    expect(box(_week).left, greaterThan(box(_tdee).right));
    expect(box(_photos).top, greaterThan(box(_tdee).bottom));
    expect(box(_training).top, box(_photos).top);
    expect(box(_weight).left, box(_tdee).left);
    expect(box(_weight).right, box(_week).right);
    expect(_scroll(tester).pixels, 0);
    expect(
      box(_training).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(HomeBottomNavBar)).top),
    );
  });

  testWidgets('F1: a small phone scrolls to the last tile', (tester) async {
    await pumpTiles(tester, size: const Size(360, 640));

    expect(_scroll(tester).maxScrollExtent, greaterThan(0));
    _scroll(tester).jumpTo(_scroll(tester).maxScrollExtent);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(tileOf(_training)).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(HomeBottomNavBar)).top),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('F2: one goal has no button for earlier ones', (tester) async {
    await pumpTiles(tester, settings: tilesSettings(withEarlier: false));

    expect(find.text('Dieses Ziel'), findsOneWidget);
    expect(find.text('Alles'), findsOneWidget);
    expect(find.text('Frühere'), findsNothing);
  });

  testWidgets('F2: the menu lists the ended goals, newest first', (
    tester,
  ) async {
    await pumpTiles(tester);

    await tester.tap(find.byKey(ProgressScopeSwitch.goalMenuKey));
    await tester.pumpAndSettle();

    final newer = find.byKey(ProgressScopeSwitch.goalEntryKey(2));
    final older = find.byKey(ProgressScopeSwitch.goalEntryKey(1));
    expect(find.byKey(ProgressScopeSwitch.goalEntryKey(3)), findsNothing);
    expect(wordsIn(newer, 'Abnehmen auf 82,0 kg'), findsOneWidget);
    expect(wordsIn(newer, 'Aug. bis Sept.'), findsOneWidget);
    expect(wordsIn(older, 'Gewicht halten'), findsOneWidget);
    expect(tester.getTopLeft(newer).dy, lessThan(tester.getTopLeft(older).dy));

    await tester.tap(newer);
    await tester.pumpAndSettle();
    expect(_isPicked(tester, ProgressScopeSwitch.goalMenuKey), isTrue);
    expect(
      _isPicked(tester, ProgressScopeSwitch.chipKey(ProgressScope.goal)),
      isFalse,
    );
  });

  testWidgets('F3: an earlier goal counts for every tile and its page', (
    tester,
  ) async {
    await pumpTiles(tester);
    expect(_forecast, findsOneWidget);

    await _pickEarlier(tester, 2);

    expect(tileOf(_week), findsNothing);
    expect(_forecast, findsNothing);
    expect(
      tester.getSize(tileOf(_tdee)).width,
      tester.getSize(tileOf(_weight)).width,
    );
    expect(wordsIn(tileOf(_tdee), 'am 10. Sept.'), findsOneWidget);
    expect(wordsIn(tileOf(_photos), 'Noch keine Fotos'), findsOneWidget);

    await openTile(tester, _tdee);
    expect(find.text('3. Aug. – 10. Sept.'), findsOneWidget);
    await goBack(tester);
    expect(_isPicked(tester, ProgressScopeSwitch.goalMenuKey), isTrue);
  });

  testWidgets('F3: all goals have no week and no forecast', (tester) async {
    await pumpTiles(tester);

    await tester.tap(
      find.byKey(ProgressScopeSwitch.chipKey(ProgressScope.all)),
    );
    await tester.pumpAndSettle();

    expect(tileOf(_week), findsNothing);
    expect(_forecast, findsNothing);
    expect(tileOf(_training), findsOneWidget);
  });

  for (final (path, title) in [
    (_weight, 'Gewicht'),
    (_tdee, 'Verbrauch'),
    (_week, 'Dieser Abschnitt'),
    (_photos, 'Fotos'),
    (_training, 'Trainingstage'),
  ]) {
    testWidgets('F4: the tile opens „$title“ and both ways back work', (
      tester,
    ) async {
      await pumpTiles(tester, size: const Size(360, 640));
      _scroll(tester).jumpTo(60);
      await tester.pumpAndSettle();

      await openTile(tester, path);
      final place = _scrollOffstage(tester).pixels;
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
      );

      await goBack(tester);
      expect(find.byType(AppBar), findsNothing);
      expect(_scroll(tester).pixels, place);

      await openTile(tester, path);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsNothing);
      expect(_scroll(tester).pixels, place);
    });
  }
}

ScrollPosition _scrollOffstage(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ProgressPage, skipOffstage: false),
            matching: find.byType(Scrollable, skipOffstage: false),
            skipOffstage: false,
          )
          .first,
    )
    .position;
