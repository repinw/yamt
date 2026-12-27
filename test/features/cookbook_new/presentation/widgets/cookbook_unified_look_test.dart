import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_meal_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../support/prepared_meal_test_data.dart';

Widget _app(Widget child) => ProviderScope(
  child: MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

PreparedMeal _meal(String id, String name) =>
    preparedMealTestData(id: id, name: name);

void main() {
  group('CookbookMealPicture', () {
    testWidgets('a meal without a photo shows the calm placeholder with its '
        'first letter', (tester) async {
      final meal = _meal('pasta', 'Pasta').copyWith(components: const []);
      await tester.pumpWidget(
        _app(SizedBox(width: 120, child: CookbookMealPicture(meal: meal))),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppImagePlaceholder), findsOneWidget);
      expect(find.text('P'), findsOneWidget);
    });
  });
}
