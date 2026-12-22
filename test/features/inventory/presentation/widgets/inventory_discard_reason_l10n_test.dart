import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_discard_reason.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_discard_reason_l10n.dart';
import 'package:yamt/l10n/app_localizations_de.dart';
import 'package:yamt/l10n/app_localizations_en.dart';

void main() {
  test('every reason has a German and an English label', () {
    final german = AppLocalizationsDe();
    final english = AppLocalizationsEn();

    expect(InventoryDiscardReason.values.map((r) => r.localizedLabel(german)), [
      'Abgelaufen',
      'Verdorben',
      'Zu viel gekocht',
      'Sonstiges',
    ]);
    expect(
      InventoryDiscardReason.values.map((r) => r.localizedLabel(english)),
      ['Expired', 'Spoiled', 'Cooked too much', 'Other'],
    );
  });
}
