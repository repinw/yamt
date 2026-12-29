import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/home_shell_menu_button.dart';
import 'package:yamt/features/feedback/presentation/feedback_reports_page.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_news_point.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_pictures_row.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_sheet_fields.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_thanks.dart';
import 'package:yamt/features/home/presentation/widgets/home_menu_panel.dart';

import '../../../helpers/failing_firestore.dart';
import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';

final Finder _link = find.byKey(FeedbackSheetFields.reportsKey);
final Finder _point = find.byKey(FeedbackNewsPoint.pointKey);

void main() {
  testWidgets('K15: shows that it works, sends once, and thanks', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.type('Scanner geht nicht');
    await app.attach(pictureOf(tagebuchColor));
    final upload = Completer<void>();
    app.storage.uploadGates.add(upload.future);

    await app.tap(sendButton);
    expect(
      find.descendant(
        of: sendButton,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    await tester.tap(sendButton, warnIfMissed: false);
    await app.settle();
    upload.complete();
    await app.waitFor(find.byType(FeedbackThanks));

    expect(find.text('Danke dir!'), findsOneWidget);
    expect(
      find.text(
        'Wir lesen jede Meldung. Unsere Antwort findest du im „Verlauf“.',
      ),
      findsOneWidget,
    );
    expect(find.text('Fertig'), findsOneWidget);
    final sent = (await app.stored()).single;
    expect(sent['pictures'], hasLength(1));
    final picture = app.storage.contents.values.single;
    expect(img.decodeJpg(picture), isNotNull);

    await app.tap(find.text('Verlauf ansehen'));
    expect(find.byType(FeedbackReportsPage), findsOneWidget);
    expect(find.text('Scanner geht nicht'), findsOneWidget);
  });

  testWidgets('K16: a failure shows in the sheet, and a second try creates '
      'one Meldung', (tester) async {
    final app = await FeedbackHarness.pump(tester);
    await app.openByShaking();
    await app.type('Scanner geht nicht');
    await app.attach(pictureOf(tagebuchColor));
    app.firestore.failure = unavailable();
    await app.tap(sendButton);
    await app.waitFor(find.byKey(AppSheet.errorKey));

    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Scanner geht nicht'), findsOneWidget);
    expect(find.byKey(FeedbackPicturesRow.previewKey(0)), findsOneWidget);
    expect(isOn(tester, sendButton), isTrue);
    app.firestore.failure = null;
    expect(await app.stored(), isEmpty);

    await app.tap(sendButton);
    await app.waitFor(find.byType(FeedbackThanks));
    expect(await app.stored(), hasLength(1));
    expect(app.storage.files, hasLength(1), reason: 'the first try is gone');
    // Both tries belong to one Meldung, also if the first one had arrived.
    final folders = {
      for (final path in app.storage.uploads)
        path.substring(0, path.lastIndexOf('/')),
    };
    expect(app.storage.uploads, hasLength(2));
    expect(folders, hasLength(1));

    await app.tap(find.byKey(FeedbackThanks.doneKey));
    await app.openByShaking();
    await app.type('Noch etwas');
    await app.tap(sendButton);
    await app.waitFor(find.byType(FeedbackThanks));
    expect(await app.stored(), hasLength(2), reason: 'a new Meldung');
  });

  testWidgets('K17: the button shows when the list cannot be loaded', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester);
    await app.seed('m1');
    await app.firestore.doc('feedback/m1').update({'status': 'Fixed'});
    await app.openByShaking();
    await app.tap(_link);
    expect(find.byType(FeedbackReportsPage), findsOneWidget);
    expect(find.text('Erneut versuchen'), findsOneWidget);
  });

  testWidgets(
    'K17: the button shows only after a Meldung, and keeps the text',
    (tester) async {
      final app = await FeedbackHarness.pump(tester);
      await app.seed('foreign', uid: 'bob');
      await app.openByShaking();
      expect(_link, findsNothing);

      await app.seed('m1');
      await app.settle();
      expect(find.text('Verlauf'), findsOneWidget);
      final field = tester.getRect(textField);
      final button = tester.getRect(_link);
      expect(button.bottom, lessThan(field.top), reason: 'first in the sheet');
      expect(button.width, field.width);
      expect(button.height, greaterThanOrEqualTo(48));
      final arrow = tester.getRect(
        find.descendant(
          of: _link,
          matching: find.byIcon(Icons.chevron_right_rounded),
        ),
      );
      expect(button.right - arrow.right, lessThan(48), reason: 'at the end');
      expect(
        find.descendant(
          of: _link,
          matching: find.byIcon(Icons.history_rounded),
        ),
        findsOneWidget,
      );
      await app.type('halb fertig');
      await app.tap(_link);
      expect(find.byType(FeedbackReportsPage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await app.settle();
      expect(find.text('halb fertig'), findsOneWidget);
    },
  );

  testWidgets('K18: the list shows the own Meldungen, newest first', (
    tester,
  ) async {
    final server = FailingFirestore();
    final app = await FeedbackHarness.pump(tester, firestore: server);
    await app.seed('a', day: 3);
    await app.seed('b', day: 9, status: 'read');
    await app.seed(
      'c',
      day: 5,
      status: 'fixed',
      reply: {'fixed_version': '3.12', 'answer': 'Danke, ist drin.'},
    );
    await app.seed('foreign', uid: 'bob', day: 12);
    app.router.push(AppRoutes.homeFeedback).ignore();
    await app.settle();

    double top(String id) =>
        tester.getTopLeft(find.byKey(FeedbackReportsPage.reportKey(id))).dy;
    expect(top('b'), lessThan(top('c')));
    expect(top('c'), lessThan(top('a')));
    expect(find.byKey(FeedbackReportsPage.reportKey('foreign')), findsNothing);
    Finder inCard(String id, String text) => find.descendant(
      of: find.byKey(FeedbackReportsPage.reportKey(id)),
      matching: find.text(text),
    );
    expect(inCard('a', 'Gesendet'), findsOneWidget);
    expect(inCard('b', 'Gelesen'), findsOneWidget);
    expect(inCard('c', 'Behoben in 3.12'), findsOneWidget);
    expect(inCard('c', 'Text c'), findsOneWidget);
    expect(inCard('c', 'Wir: Danke, ist drin.'), findsOneWidget);
    expect(inCard('c', '5. Dez. 2026'), findsOneWidget);
    expect(
      tester.getTopLeft(inCard('c', 'Wir: Danke, ist drin.')).dy,
      greaterThan(tester.getTopLeft(inCard('c', '5. Dez. 2026')).dy),
    );
    expect(find.textContaining('Wir:'), findsOneWidget);
  });

  testWidgets('K19: a point shows a new answer or a fix, until the list was '
      'opened', (tester) async {
    final phone = MemoryAppPreferences();
    final app = await FeedbackHarness.pump(tester, preferences: phone);
    final entry = find.byKey(HomeMenuPanel.feedbackTileKey);
    final entryPoint = find.descendant(of: entry, matching: _point);

    Future<void> expectPoint({required bool shows, String? reason}) async {
      await app.settle();
      await app.tap(find.byKey(HomeShellMenuButton.buttonKey));
      expect(entryPoint, shows ? findsOneWidget : findsNothing, reason: reason);
      await app.tap(entry);
      expect(
        find.descendant(of: _link, matching: _point),
        shows ? findsOneWidget : findsNothing,
        reason: reason,
      );
      await app.tap(find.byKey(AppSheet.closeKey));
    }

    await app.seed('m1');
    await expectPoint(shows: false, reason: 'only sent');
    await app.seed('m1', status: 'read');
    await expectPoint(shows: false, reason: 'only read');
    await app.seed(
      'm1',
      status: 'read',
      reply: {'answer': 'Danke!', 'news_at': DateTime(2026, 12, 5)},
    );
    await expectPoint(shows: true, reason: 'new answer');

    app.router.push(AppRoutes.homeFeedback).ignore();
    await app.settle();
    app.router.pop();
    await expectPoint(shows: false, reason: 'the list was opened');

    await app.seed(
      'm1',
      status: 'read',
      reply: {'answer': 'Doch anders.', 'news_at': DateTime(2026, 12, 6)},
    );
    await expectPoint(shows: true, reason: 'answer changed');

    app.router.push(AppRoutes.homeFeedback).ignore();
    await app.settle();
    app.router.pop();
    await expectPoint(shows: false, reason: 'the list was opened again');

    await app.seed(
      'm1',
      status: 'fixed',
      reply: {
        'answer': 'Doch anders.',
        'fixed_version': '3.12',
        'news_at': DateTime(2026, 12, 8),
      },
    );
    await expectPoint(shows: true, reason: 'fixed');
  });

  testWidgets('K20: another account on this phone sees no Meldung of mine', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester, uid: 'bob');
    await app.seed('m1');
    app.router.push(AppRoutes.homeFeedback).ignore();
    await app.settle();

    expect(find.byKey(FeedbackReportsPage.reportKey('m1')), findsNothing);
    expect(find.text('Du hast uns noch nichts geschrieben.'), findsOneWidget);
  });
}
