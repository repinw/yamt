import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:yamt/features/feedback/presentation/feedback_reports_page.dart';
import 'package:yamt/features/feedback/presentation/picture_marker_page.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_pictures_row.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_thanks.dart';

import '../../test/features/feedback/acceptance/acceptance_harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('from the menu to the list: attach the page, black out, send', (
    tester,
  ) async {
    final app = await FeedbackHarness.pump(tester, size: null);
    await app.openFromMenu();
    await app.type('Scanner geht nicht');
    await app.tap(attachPage);
    await app.tap(find.byKey(FeedbackPicturesRow.previewKey(0)));
    await app.tap(find.text('Schwärzen'));
    await tester.dragFrom(
      tester.getCenter(find.byKey(PictureMarkerPage.canvasKey)),
      const Offset(80, 80),
    );
    await tester.pump();
    await app.tap(find.byKey(PictureMarkerPage.doneKey));
    await app.tap(sendButton);
    await app.waitFor(find.byType(FeedbackThanks));

    await app.tap(find.byKey(FeedbackThanks.reportsKey));
    expect(find.byType(FeedbackReportsPage), findsOneWidget);
    expect(find.text('Scanner geht nicht'), findsOneWidget);
    expect(app.storage.contents, hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
