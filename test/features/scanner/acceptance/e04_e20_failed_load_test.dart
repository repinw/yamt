import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/l10n/app_localizations_de.dart';

import 'draft_harness.dart';

void main() {
  final message = AppLocalizationsDe().receiptReviewProcessingFailed;

  void expectErrorShown(WidgetTester tester, DraftHarness h) {
    expect(find.byType(AppSnackBarView), findsOneWidget);
    expect(find.text(message), findsOneWidget);
    expect(h.anyRowLoading, findsNothing);
    expect(h.hintLoading, findsNothing);
    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'E4: Erneut analysieren in the hint: the draft cannot be loaded: the cook '
    'sees the error message, no loading circle stays, nothing escapes',
    (tester) async {
      final h = DraftHarness();
      h.drafts.seed(draftOf());
      await h.pump(tester);
      h.drafts.failLoad = true;

      await h.tapKey(tester, reanalyzeKey('d1'));

      expectErrorShown(tester, h);
      expect(h.drafts.current('u1'), hasLength(1));
      expect(find.byKey(reanalyzeKey('d1')), findsOneWidget);
    },
  );

  testWidgets(
    'E4/E20: Erneut analysieren in the bar: the draft cannot be loaded: the '
    'cook sees the error message, no loading circle stays, nothing escapes',
    (tester) async {
      final h = DraftHarness()..useScriptedAi = true;
      await h.pump(tester);
      h.cameraResult = ['/p/rewe.jpg'];
      await h.tapKey(tester, DraftHarness.cameraButtonKey);
      h.aiFails();
      await h.settle(tester);
      h.expectFailedBar();
      h.drafts.failLoad = true;

      await h.tapBarPrimary(tester);

      expectErrorShown(tester, h);
      expect(h.drafts.current('u1'), hasLength(1));
    },
  );
}
