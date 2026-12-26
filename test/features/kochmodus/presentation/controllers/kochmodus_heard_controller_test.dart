// The page remembers what was said or typed last ("Gehört: …") and the lines
// that it weighed; it forgets them when the cook goes to another step (K56,
// K85).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_heard_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';

void main() {
  late ProviderContainer container;
  const target = KochmodusTarget.run('run-1');

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Listening keeps the state alive, as the page does.
    for (final step in [0, 1, null]) {
      container.listen(
        kochmodusHeardControllerProvider(target, step),
        (_, _) {},
      );
    }
  });

  KochmodusHeard? heard(int? step) =>
      container.read(kochmodusHeardControllerProvider(target, step));

  KochmodusHeardController at(int step) =>
      container.read(kochmodusHeardControllerProvider(target, step).notifier);

  test('nothing is heard at first', () {
    expect(heard(0), isNull);
  });

  test('a said text is heard, not typed, and weighed no line yet', () {
    at(0).hear('200 g Reis', typed: false);

    expect(heard(0)!.text, '200 g Reis');
    expect(heard(0)!.typed, isFalse);
    expect(heard(0)!.weighed, isEmpty);
  });

  test('a typed text is heard as typed', () {
    at(0).hear('3 EL Mayo', typed: true);

    expect(heard(0)!.typed, isTrue);
    expect(heard(0)!.text, '3 EL Mayo');
  });

  test('the lines it weighed are collected', () {
    at(0).hear('200 g Reis', typed: false);
    at(0).weighed('line-1');
    at(0).weighed('line-2');

    expect(heard(0)!.weighed, {'line-1', 'line-2'});
    expect(heard(0)!.text, '200 g Reis');
  });

  test('a weighed line without anything heard stays nothing', () {
    at(0).weighed('line-1');

    expect(heard(0), isNull);
  });

  test('a new text forgets the lines of the old one', () {
    at(0).hear('200 g Reis', typed: false);
    at(0).weighed('line-1');

    at(0).hear('Salz', typed: false);

    expect(heard(0)!.weighed, isEmpty);
  });

  test('another step has heard nothing', () {
    at(0).hear('200 g Reis', typed: false);

    expect(heard(1), isNull);
    expect(heard(null), isNull);
  });
}
