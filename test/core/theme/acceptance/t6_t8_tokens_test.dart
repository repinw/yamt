import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  final layout = sourceOf('lib/core/constants/app_layout_constants.dart');

  test('T6: AppSpacing holds exactly 2, 4, 8, 12, 16, 20, 24, 32', () {
    final values = doubleConstsOf(layout, 'AppSpacing').values.toSet();
    expect(values, {2.0, 4.0, 8.0, 12.0, 16.0, 20.0, 24.0, 32.0});
  });

  test('T6: AppRadius holds exactly 4, 8, 12, 16, 24 and pill', () {
    final values = doubleConstsOf(layout, 'AppRadius').values.toSet();
    expect(values, {4.0, 8.0, 12.0, 16.0, 24.0, 999.0});
  });

  test('T6: 10, 11 and 14 are gone from spacing and radius', () {
    final values = {
      ...doubleConstsOf(layout, 'AppSpacing').values,
      ...doubleConstsOf(layout, 'AppRadius').values,
    };
    expect(values.intersection({10.0, 11.0, 14.0}), isEmpty);
  });

  test('T7: two tint tokens, a weak one at 8 % and a strong one at 16 %', () {
    final tints = doubleConstsOf(
      layout,
      'AppOpacities',
    ).entries.where((e) => e.key.toLowerCase().contains('tint'));
    expect(tints.map((e) => e.value).toList()..sort(), [0.08, 0.16]);
  });

  test('T8: AppSizes holds an icon size 20 and an icon size 24', () {
    final icons = doubleConstsOf(
      sourceOf('lib/core/constants/app_sizes.dart'),
      'AppSizes',
    ).entries.where((e) => e.key.startsWith('icon')).map((e) => e.value);
    expect(icons, containsAll([20.0, 24.0]));
  });
}
