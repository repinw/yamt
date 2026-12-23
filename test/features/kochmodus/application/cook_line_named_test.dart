import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_line_named.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';

// K51: the one line whose food is called exactly the said name.
void main() {
  CookRunLine line(String id, String text, {LineSettlement? settlement}) =>
      textLine(id, text, settlement: settlement ?? const LineIgnored());

  String? idOf(String name, List<CookRunLine> lines) =>
      cookLineNamed(name, lines)?.id;

  test('K51: "Salz" names "1 Prise Salz"', () {
    expect(idOf('Salz', [line('a', '1 Prise Salz')]), 'a');
  });

  test('K51: the name is not case sensitive, either way', () {
    final lines = [line('a', '1 Prise Salz')];
    expect(idOf('salz', lines), 'a');
    expect(idOf('SALZ', lines), 'a');
    expect(idOf('Salz', [line('b', '1 prise SALZ')]), 'b');
  });

  test('K51: "Salz" is not "Meersalz"', () {
    expect(idOf('Salz', [line('a', '1 TL Meersalz')]), isNull);
  });

  test('K51: "Salz" is not the line "Salz, Pfeffer"', () {
    expect(idOf('Salz', [line('a', 'Salz, Pfeffer')]), isNull);
  });

  test('K51: "Salz" next to "Meersalz" finds only "Salz"', () {
    final lines = [line('a', '1 TL Meersalz'), line('b', '1 Prise Salz')];
    expect(idOf('Salz', lines), 'b');
  });

  test('K51: two lines of one name name none', () {
    final lines = [line('a', '1 Prise Salz'), line('b', '1 TL Salz')];
    expect(idOf('Salz', lines), isNull);
  });

  test('K51: a name with several words must match all of them', () {
    final lines = [line('a', '2 EL Olivenöl'), line('b', '100 g rote Linsen')];
    expect(idOf('rote Linsen', lines), 'b');
    expect(idOf('Linsen', lines), isNull);
  });

  test('K51: a line on the shopping list is found by its name too', () {
    final lines = [line('a', '1 Prise Salz', settlement: const LineShopping())];
    expect(idOf('Salz', lines), 'a');
  });

  test('K51: no line, no result', () {
    expect(idOf('Zimt', [line('a', '1 Prise Salz')]), isNull);
    expect(idOf('Zimt', const []), isNull);
  });
}
