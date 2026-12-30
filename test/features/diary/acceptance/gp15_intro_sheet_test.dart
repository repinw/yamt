// Acceptance test of the sheet that explains the diary once (#1061, GP15 in
// lib/features/diary/CRITERIA.md).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/diary/data/diary_intro_seen_preference.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_intro_sheet.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart' show mealDay;

/// A phone on which nobody has closed the sheet yet, new or updated.
Future<DiaryAcceptanceHarness> _firstTime() async {
  final harness = await mealDay();
  await harness.preferences.setString(
    diaryIntroSeen.forUser('user-1').name,
    '',
  );
  return harness;
}

final Finder _sheet = find.byType(DiaryIntroSheet);

void main() {
  testWidgets('GP15: the first time the sheet shows three rows', (
    tester,
  ) async {
    final harness = await _firstTime();
    await harness.pumpDiary(tester);
    expect(_sheet, findsOneWidget);
    final texts = textUnder(tester, _sheet);
    for (final text in [
      'So geht dein Tagebuch',
      'Geplantes steht oben',
      'Was du planst, landet zuerst im Abschnitt „Geplant“.',
      'Halten und ziehen',
      'So kommt es zu einer Mahlzeit. Das geht auch mit Gegessenem.',
      'Gegessen? Haken antippen',
      'Erst dann zählt es als gegessen.',
      'Verstanden',
    ]) {
      expect(texts, contains(text));
    }
  });

  for (final (name, close) in [
    (
      '"Verstanden"',
      (WidgetTester tester) =>
          tester.tap(find.byKey(DiaryIntroSheet.confirmKey)),
    ),
    (
      'a tap beside it',
      (WidgetTester tester) => tester.tapAt(const Offset(5, 5)),
    ),
    ('back', (WidgetTester tester) => tester.binding.handlePopRoute()),
    (
      'dragging it down',
      (WidgetTester tester) => tester.fling(
        find.byKey(AppSheet.handleKey),
        const Offset(0, 600),
        2000,
      ),
    ),
  ]) {
    testWidgets('GP15: closed by $name it does not come again', (tester) async {
      final harness = await _firstTime();
      await harness.pumpDiary(tester);
      expect(_sheet, findsOneWidget);
      await close(tester);
      await settle(tester);
      expect(_sheet, findsNothing);
      await harness.restart(tester);
      expect(_sheet, findsNothing);
    });
  }

  testWidgets('GP15: it never stands over another page and comes after it', (
    tester,
  ) async {
    final harness = await _firstTime();
    await harness.pumpApp(tester, const _BelowAPage());
    expect(find.text('andere Seite'), findsOneWidget);
    expect(_sheet, findsNothing);
    await harness.pop(tester);
    expect(_sheet, findsOneWidget);
  });

  testWidgets('GP15: it waits until the tiles are no longer edited', (
    tester,
  ) async {
    final harness = await _firstTime();
    await harness.pumpApp(tester, const _BelowAPage());
    final editing = diaryDashboardEditControllerProvider;
    harness.container.read(editing.notifier).start();
    await harness.pop(tester);
    expect(_sheet, findsNothing);
    harness.container.read(editing.notifier).finish();
    await settle(tester);
    expect(_sheet, findsOneWidget);
  });
}

/// The diary with another page over it from its first frame on.
class _BelowAPage extends StatefulWidget {
  const new();

  @override
  State<_BelowAPage> createState() => _BelowAPageState();
}

class _BelowAPageState extends State<_BelowAPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('andere Seite')),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const DiaryWithEditBar();
}
