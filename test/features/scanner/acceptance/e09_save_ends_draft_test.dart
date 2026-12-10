import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yamt/features/inventory/data/off_selection_feedback_repository.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';

import 'draft_harness.dart';
import 'gateway_harness.dart';

void main() {
  test(
    'E9: a successful save ends the draft; its 2 photos stay on the phone',
    () async {
      final rig = SaveRig();
      await rig.start(photos: 2);
      final photos = (await rig.draft()).filePaths;
      expect(photos, hasLength(2));
      final container = containerWith(
        store: rig.drafts,
        more: [
          ...rig.leafOverrides,
          offSelectionFeedbackRepositoryProvider.overrideWithValue(
            HttpOffSelectionFeedbackRepository(
              client: MockClient((_) async => http.Response('{}', 200)),
              feedbackUri: Uri.parse('https://search.test/feedback'),
            ),
          ),
        ],
      );
      final provider = receiptReviewControllerProvider(rig.receipt);
      container.listen(provider, (_, _) {});

      final saved = await container.read(provider.notifier).saveReceipt();

      expect(saved, isTrue);
      expect(rig.inventory.items, hasLength(5));
      expect(await draftsOf(rig.drafts, 'u1'), isEmpty);
      for (final path in photos) {
        expect(File(path).existsSync(), isTrue, reason: 'photo stays: $path');
      }
    },
  );
}
