import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';

void main() {
  group('preparedMealTemplates', () {
    test('emits the stored templates and follows a change', () async {
      final repository = FakePreparedMealTemplateRepository(
        templates: [preparedMealTestData(id: 'a')],
      );
      final container = ProviderContainer(
        overrides: [
          preparedMealTemplateRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        preparedMealTemplatesProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      expect(
        (await container.read(preparedMealTemplatesProvider.future))
            .map((template) => template.id),
        ['a'],
      );

      await repository.save(preparedMealTestData(id: 'b'));
      await Future<void>.delayed(Duration.zero);

      expect(
        container
            .read(preparedMealTemplatesProvider)
            .requireValue
            .map((template) => template.id),
        ['a', 'b'],
      );
    });
  });
}
