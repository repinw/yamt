import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';

/// Stands in for the cleanup of the stored shelf choices.
class FakeShoppingShelfChoiceRepository
    implements ShoppingShelfChoiceRepository {
  @override
  Future<void> deleteStoredChoices(AppPreferences preferences) async {}

  /// There is nothing to close.
  Future<void> dispose() async {}
}
