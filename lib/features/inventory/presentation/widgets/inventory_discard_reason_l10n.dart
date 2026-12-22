import 'package:yamt/features/inventory/domain/inventory_discard_reason.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Defines inventory discard reason l10n extension.
extension InventoryDiscardReasonL10n on InventoryDiscardReason {
  /// Localized label.
  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      InventoryDiscardReason.expired => l10n.inventoryDiscardReasonExpired,
      InventoryDiscardReason.spoiled => l10n.inventoryDiscardReasonSpoiled,
      InventoryDiscardReason.cookedTooMuch =>
        l10n.inventoryDiscardReasonCookedTooMuch,
      InventoryDiscardReason.other => l10n.inventoryDiscardReasonOther,
    };
  }
}
