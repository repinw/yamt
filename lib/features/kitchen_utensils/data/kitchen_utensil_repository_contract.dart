import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

/// Repository for household-shared kitchen utensils.
abstract interface class KitchenUtensilRepository {
  /// Watches all utensils.
  Stream<List<KitchenUtensil>> watchAll();

  /// Reads all utensils once.
  Future<List<KitchenUtensil>> readAll();

  /// Saves one utensil.
  Future<bool> save(KitchenUtensil utensil);

  /// Changes the utensil [utensilId] in a transaction: [change] gets it as the
  /// server holds it. Returns whether it was written; one that is gone stays
  /// gone. Throws when the transaction fails, as it does offline; nothing is
  /// queued then.
  Future<bool> update(
    String utensilId,
    KitchenUtensil Function(KitchenUtensil current) change,
  );

  /// Deletes one utensil.
  Future<bool> delete(String utensilId);
}
