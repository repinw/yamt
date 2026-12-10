import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/app_version.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/app_update/presentation/controllers/app_update_hint_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';

// The stored name and value of the shown version stay as older installs
// wrote them.
void main() {
  final latest = AppVersion.parse('3.6.0');

  late ProviderSubscription<Future<AppUpdateStatus>> statusSub;
  late ProviderSubscription<Future<AppVersion?>> hintSub;

  ProviderContainer containerWith(MemoryAppPreferences preferences) {
    final container = ProviderContainer(
      overrides: [
        appUpdateStatusProvider.overrideWith(
          (ref) => Stream.fromFuture(Future.value(AppUpdateAvailable(latest))),
        ),
        appPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);
    container.listen(appUpdateHintControllerProvider, (_, _) {});
    statusSub = container.listen(appUpdateStatusProvider.future, (_, _) {});
    hintSub = container.listen(
      appUpdateHintControllerProvider.future,
      (_, _) {},
    );
    return container;
  }

  test('a version that an install stored raw is not shown again', () async {
    containerWith(
      MemoryAppPreferences(
        initialStrings: {'app_update_hint_shown_version_v1': '3.6.0'},
      ),
    );

    await statusSub.read();
    expect(await hintSub.read(), isNull);
  });

  test('another stored version still shows the newer one', () async {
    containerWith(
      MemoryAppPreferences(
        initialStrings: {'app_update_hint_shown_version_v1': '3.5.0'},
      ),
    );

    await statusSub.read();
    expect(await hintSub.read(), latest);
  });

  test('markShown stores the version string under the same name', () async {
    final preferences = MemoryAppPreferences();
    final container = containerWith(preferences);
    await statusSub.read();
    await hintSub.read();

    await container
        .read(appUpdateHintControllerProvider.notifier)
        .markShown(latest);

    expect(
      preferences.getStringSync('app_update_hint_shown_version_v1'),
      '3.6.0',
    );
    expect(await preferences.keys(), {'app_update_hint_shown_version_v1'});
  });
}
