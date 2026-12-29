import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/feedback/data/feedback_repository.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';
import 'package:yamt/features/feedback/presentation/controllers/feedback_send_controller.dart';

import '../../../../helpers/failing_firestore.dart';
import '../../../../helpers/fake_firebase_storage.dart';

const FeedbackContext _context = (
  appVersion: '3.12.0',
  platform: 'android',
  page: '/home/inventory',
  language: 'de',
);

void main() {
  test('goes from loading to an error and, on a retry, to data', () async {
    final firestore = FailingFirestore();
    final container = ProviderContainer(
      overrides: [
        feedbackRepositoryProvider.overrideWithValue(
          FeedbackRepository(
            firestore: firestore,
            storage: FakeFirebaseStorage(),
            uid: 'ada',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final states = <AsyncValue<void>>[];
    container.listen(
      feedbackSendControllerProvider,
      (_, next) => states.add(next),
    );
    final controller = container.read(feedbackSendControllerProvider.notifier);
    Future<bool> send() =>
        controller.send(text: 'x', pictures: const [], context: _context);

    firestore.failure = unavailable();
    expect(await send(), isFalse);
    firestore.failure = null;
    final retry = send();
    expect(await send(), isFalse, reason: 'one is running');
    expect(await retry, isTrue);

    expect(states, [
      isA<AsyncLoading<void>>(),
      isA<AsyncError<void>>(),
      isA<AsyncLoading<void>>(),
      isA<AsyncData<void>>(),
    ]);
  });
}
