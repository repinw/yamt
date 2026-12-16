import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_hint_controller.dart';

void main() {
  test('the hint starts unseen, markSeen keeps it seen for the app run', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(diaryDashboardHintControllerProvider, (_, _) {});

    expect(container.read(diaryDashboardHintControllerProvider), isFalse);

    container.read(diaryDashboardHintControllerProvider.notifier).markSeen();
    expect(container.read(diaryDashboardHintControllerProvider), isTrue);

    container.read(diaryDashboardHintControllerProvider.notifier).markSeen();
    expect(container.read(diaryDashboardHintControllerProvider), isTrue);
  });

  test('a new app run (new container) shows the hint again', () {
    final first = ProviderContainer();
    first.read(diaryDashboardHintControllerProvider.notifier).markSeen();
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    expect(second.read(diaryDashboardHintControllerProvider), isFalse);
  });
}
