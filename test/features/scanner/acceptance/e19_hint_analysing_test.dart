import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;

import 'draft_harness.dart';

void main() {
  /// A harness whose clock stands at 10.12., 14:30 and whose analyses wait on
  /// the test.
  Future<DraftHarness> start(
    WidgetTester tester, {
    List<(String, bool)> seeded = const [],
  }) async {
    final h = DraftHarness()
      ..useScriptedAi = true
      ..now = DateTime(2026, 12, 10, 14, 30);
    for (final (id, analysed) in seeded) {
      h.drafts.seed(
        draftOf(
          id: id,
          takenAt: DateTime(2026, 12, 8, 9),
          receipt: analysed ? sampleReceipt(draftId: id) : null,
        ),
      );
    }
    await h.pump(tester);
    return h;
  }

  Future<void> scan(WidgetTester tester, DraftHarness h, String path) async {
    h.cameraResult = [path];
    await h.tapKey(tester, DraftHarness.cameraButtonKey);
  }

  const running = 'Beleg vom 10.12., 14:30 wird analysiert …';

  testWidgets(
    'E19: the analysis runs: loading circle, the text, Verwerfen as the only '
    'action',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h, '/p/a.jpg');
      final id = h.onlyCurrent.id;

      expect(find.byKey(hintKey), findsOneWidget);
      expect(h.rowLoading(id), findsOneWidget);
      expect(h.textInRow(id, running), findsOneWidget);
      expect(find.byKey(discardKey(id)), findsOneWidget);
      expect(find.byKey(resumeKey(id)), findsNothing);
      expect(find.byKey(reanalyzeKey(id)), findsNothing);
      expect(find.text('Fortsetzen'), findsNothing);
      expect(find.text('Erneut analysieren'), findsNothing);
      expect(h.textInRow(id, 'noch nicht analysiert'), findsNothing);
    },
  );

  testWidgets(
    'E19: Verwerfen while it runs asks first; on confirm the analysis stops '
    'and the draft is gone',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h, '/p/a.jpg');
      final id = h.onlyCurrent.id;

      await h.tapKey(tester, discardKey(id));
      // The app asks first; nothing is deleted yet.
      expect(find.byKey(discardConfirmKey), findsOneWidget);
      expect(h.drafts.discarded, isEmpty);
      expect(h.drafts.current(h.uid), hasLength(1));

      await h.tapKey(tester, discardConfirmKey);
      expect(h.drafts.discarded, [id]);
      expect(h.drafts.current(h.uid), isEmpty);
      expect(find.byKey(hintKey), findsNothing);
      expect(h.anyRowLoading, findsNothing);

      // The analysis is stopped: its late result brings nothing back.
      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(h.drafts.current(h.uid), isEmpty);
      expect(find.byKey(hintKey), findsNothing);
    },
  );

  testWidgets(
    'E19: the analysis fails: no loading circle, noch nicht analysiert with '
    'Erneut analysieren and Verwerfen',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h, '/p/a.jpg');
      final id = h.onlyCurrent.id;

      h.aiFails();
      await h.settle(tester);

      expect(h.anyRowLoading, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        h.textInRow(id, 'Beleg vom 10.12., 14:30 noch nicht analysiert'),
        findsOneWidget,
      );
      expect(find.byKey(reanalyzeKey(id)), findsOneWidget);
      expect(find.byKey(discardKey(id)), findsOneWidget);
      expect(find.byKey(resumeKey(id)), findsNothing);
    },
  );

  testWidgets(
    'E19: the analysis succeeds, not saved yet: no loading circle, the hint '
    'as in E6',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h, '/p/a.jpg');
      final id = h.onlyCurrent.id;

      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);

      expect(h.anyRowLoading, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        h.textInRow(id, 'Beleg von REWE, 08.12. noch nicht fertig'),
        findsOneWidget,
      );
      expect(find.byKey(resumeKey(id)), findsOneWidget);
      expect(find.byKey(discardKey(id)), findsOneWidget);
      expect(find.byKey(reanalyzeKey(id)), findsNothing);
    },
  );

  testWidgets(
    'E19: the app is closed while the analysis runs, then opened again: no '
    'loading circle, the hint as after a failure, no bar',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h, '/p/a.jpg');
      final id = h.onlyCurrent.id;
      expect(h.rowLoading(id), findsOneWidget);

      // A fresh app over the same phone storage is a start after the close.
      await h.pump(tester);

      expect(h.anyRowLoading, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        h.textInRow(id, 'Beleg vom 10.12., 14:30 noch nicht analysiert'),
        findsOneWidget,
      );
      expect(find.byKey(reanalyzeKey(id)), findsOneWidget);
      expect(h.bar, findsNothing);
    },
  );

  testWidgets(
    'E19: 2 drafts, one being analysed: the line shows the loading circle; '
    'in the list the analysed entry reads wird analysiert with Verwerfen '
    'only, the other is as in E6',
    (tester) async {
      final h = await start(tester, seeded: [('d-rewe', true)]);
      await scan(tester, h, '/p/a.jpg');
      final fresh = h.drafts.current(h.uid).firstWhere((d) => d.id != 'd-rewe');

      expect(find.text('2 Belege noch nicht fertig'), findsOneWidget);
      expect(h.hintLoading, findsOneWidget);

      await h.tapKey(tester, countLineKey);
      expect(h.textInRow(fresh.id, 'wird analysiert …'), findsOneWidget);
      expect(h.rowLoading(fresh.id), findsOneWidget);
      expect(find.byKey(discardKey(fresh.id)), findsOneWidget);
      expect(find.byKey(resumeKey(fresh.id)), findsNothing);
      expect(find.byKey(reanalyzeKey(fresh.id)), findsNothing);
      expect(
        h.textInRow('d-rewe', 'Beleg von REWE, 08.12. noch nicht fertig'),
        findsOneWidget,
      );
      expect(h.rowLoading('d-rewe'), findsNothing);
      expect(find.byKey(resumeKey('d-rewe')), findsOneWidget);
    },
  );

  testWidgets(
    'E19: 3 drafts, two being analysed: the line shows the loading circle, '
    'both analysed entries read wird analysiert',
    (tester) async {
      final h = await start(tester, seeded: [('d-rewe', true)]);
      await scan(tester, h, '/p/a.jpg');
      await scan(tester, h, '/p/b.jpg');
      final fresh = [
        for (final d in h.drafts.current(h.uid))
          if (d.id != 'd-rewe') d.id,
      ];
      expect(fresh, hasLength(2));

      expect(find.text('3 Belege noch nicht fertig'), findsOneWidget);
      expect(h.hintLoading, findsOneWidget);
      await h.tapKey(tester, countLineKey);
      for (final id in fresh) {
        expect(h.textInRow(id, 'wird analysiert …'), findsOneWidget);
      }
      expect(h.rowLoading('d-rewe'), findsNothing);
    },
  );

  testWidgets(
    'E19: 2 drafts, none being analysed any more: the line shows no loading '
    'circle',
    (tester) async {
      final h = await start(tester, seeded: [('d-rewe', true)]);
      await scan(tester, h, '/p/a.jpg');
      expect(h.hintLoading, findsOneWidget);

      h.aiSucceeds(sampleReceipt(store: 'Edeka'));
      await h.settle(tester);

      expect(find.text('2 Belege noch nicht fertig'), findsOneWidget);
      expect(h.hintLoading, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  testWidgets(
    'E19: the loading circle shows only in the Vorrat hint: not on another '
    'page, not after the analysis ended',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h, '/p/a.jpg');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await h.tapKey(tester, DraftHarness.openSecondKey);
      expect(find.text(DraftHarness.secondPageText), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(h.anyRowLoading, findsNothing);

      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      // The bar reports the end; it has no loading circle either.
      h.expectDoneBar();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await h.tapKey(tester, DraftHarness.secondBackKey);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );
}
