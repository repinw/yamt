import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/day_target_hit.dart';

void main() {
  test('KA1: a day is im Ziel within 5 % of its target, over or under', () {
    bool hits(double kcal) => hitsDayTarget(kcal: kcal, targetKcal: 2000);

    expect(hits(1900), isTrue);
    expect(hits(2000), isTrue);
    expect(hits(2100), isTrue);
    expect(hits(1899), isFalse);
    expect(hits(2101), isFalse);
  });

  test('KA1: the edge of an uneven target still hits', () {
    expect(hitsDayTarget(kcal: 2310, targetKcal: 2200), isTrue);
    expect(hitsDayTarget(kcal: 2090, targetKcal: 2200), isTrue);
  });

  test('KA1: a day without a target never hits', () {
    expect(hitsDayTarget(kcal: 0, targetKcal: 0), isFalse);
  });
}
