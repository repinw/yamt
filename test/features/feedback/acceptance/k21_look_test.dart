import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_pictures_row.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_shake_question.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_thanks.dart';

import 'acceptance_harness.dart';

void main() {
  for (final locale in ['de', 'en']) {
    for (final brightness in Brightness.values) {
      testWidgets('K21: every surface fits in $locale, ${brightness.name}, '
          'with large text', (tester) async {
        final semantics = tester.ensureSemantics();
        const small = Size(360, 640);
        final app = await FeedbackHarness.pump(
          tester,
          locale: locale,
          brightness: brightness,
          textScale: 2,
          size: small,
          // A plain page: the pages of the harness are garish on purpose.
          location: AppRoutes.homeSettings,
        );
        // An overflow fails the test by itself.
        // The guidelines need the whole surface, without a clipped edge.
        Future<void> check(String surface) async {
          tester.view.physicalSize = const Size(360, 2400);
          await app.settle();
          await expectLater(
            tester,
            meetsGuideline(androidTapTargetGuideline),
            reason: surface,
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: surface,
          );
          await expectLater(
            tester,
            meetsGuideline(textContrastGuideline),
            reason: surface,
          );
          tester.view.physicalSize = small;
          await app.settle();
        }

        await app.seed('m1', status: 'read', reply: {'answer': 'Danke!'});
        await app.shake();
        await check('question');
        await app.tap(find.byKey(FeedbackShakeQuestion.acceptKey));
        await app.attach(pictureOf(Colors.white));
        await check('sheet');
        await app.tap(find.byKey(FeedbackPicturesRow.previewKey(0)));
        await check('marking');
        await tester.binding.handlePopRoute();
        await app.settle();
        await app.type('x');
        await app.tap(sendButton);
        await app.waitFor(find.byType(FeedbackThanks));
        await check('thanks');
        await app.tap(find.byKey(FeedbackThanks.doneKey));
        app.router.push(AppRoutes.homeFeedback).ignore();
        await app.settle();
        await check('list');
        semantics.dispose();
      });
    }
  }
}
