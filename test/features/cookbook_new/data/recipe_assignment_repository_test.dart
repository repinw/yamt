import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';

const _lines = ['1 Zwiebel', '200 ml Milch'];
const _steps = ['Die Zwiebel schneiden.', 'Milch dazu.', 'Kochen.'];

Map<String, Object?> _answer({Object? lines, Object? steps}) => {
  'lines':
      lines ??
      [
        {'symbol': 'vegetable'},
        {'symbol': 'milk'},
      ],
  'steps':
      steps ??
      [
        {
          'lines': [
            {'line': 0, 'mention': 'Zwiebel'},
          ],
        },
        {
          'lines': [
            {'line': 1, 'mention': ''},
          ],
        },
        {'lines': <Object?>[]},
      ],
};

Future<RecipeAiAssignment> _load(
  Future<String?> Function(Map<String, Object?> inputs) client, {
  List<String> lines = _lines,
  List<String> steps = _steps,
}) =>
    RecipeAssignmentRepository(templateClient: client)
        .loadAssignment(name: 'Suppe', lines: lines, steps: steps);

Future<RecipeAiAssignment> _loadAnswer(Object? answer) =>
    _load((_) async => answer is String? ? answer : jsonEncode(answer));

Matcher get _formatError => throwsA(isA<FormatException>());

void main() {
  group('RecipeAssignmentRepository.loadAssignment', () {
    test('sends the name, lines, and steps to the template', () async {
      Map<String, Object?>? sent;

      await _load((inputs) async {
        sent = inputs;
        return jsonEncode(_answer());
      });

      expect(sent, {'name': 'Suppe', 'lines': _lines, 'steps': _steps});
    });

    test('reads the step lines, with the key of the recipe', () async {
      final assignment = await _loadAnswer(_answer());

      expect(assignment.isFor(_lines, _steps), isTrue);
      expect(assignment.linesOfStep(0), [
        const RecipeStepLine(line: 0, mention: 'Zwiebel'),
      ]);
      expect(assignment.linesOfStep(1), [
        const RecipeStepLine(line: 1, mention: ''),
      ]);
      expect(assignment.linesOfStep(2), isEmpty);
    });

    test('accepts a recipe without steps', () async {
      final assignment = await _load(
        (_) async => jsonEncode({
          'lines': [
            {'symbol': 'fruit'},
          ],
          'steps': <Object?>[],
        }),
        lines: ['1 Apfel'],
        steps: [],
      );

      expect(assignment.steps, isEmpty);
    });

    group('throws a FormatException for', () {
      test('no answer', () {
        expect(_loadAnswer(null), _formatError);
      });

      test('an empty answer', () {
        expect(_loadAnswer('  '), _formatError);
      });

      test('text that is no JSON', () {
        expect(_loadAnswer('nope'), _formatError);
      });

      test('JSON that is no object', () {
        expect(_loadAnswer('[1]'), _formatError);
      });

      test('steps that are no list', () {
        expect(_loadAnswer(_answer(steps: {'a': 1})), _formatError);
      });

      test('another number of steps than the recipe has', () {
        expect(
          _loadAnswer(
            _answer(
              steps: [
                {'lines': <Object?>[]},
              ],
            ),
          ),
          _formatError,
        );
      });

      test('a step without lines', () {
        expect(_loadAnswer(_answer(steps: [1, 2, 3])), _formatError);
      });

      test('a step line that is not an object with a line and a mention', () {
        for (final bad in <Object?>[
          'x',
          {'line': 0},
          {'mention': 'a'},
          {'line': '0', 'mention': 'a'},
          {'line': 0, 'mention': 1},
        ]) {
          expect(
            _loadAnswer(
              _answer(
                steps: [
                  {
                    'lines': [bad],
                  },
                  {'lines': <Object?>[]},
                  {'lines': <Object?>[]},
                ],
              ),
            ),
            _formatError,
            reason: '$bad',
          );
        }
      });

      test('a line index outside the recipe', () {
        for (final index in [-1, 2]) {
          expect(
            _loadAnswer(
              _answer(
                steps: [
                  {
                    'lines': [
                      {'line': index, 'mention': ''},
                    ],
                  },
                  {'lines': <Object?>[]},
                  {'lines': <Object?>[]},
                ],
              ),
            ),
            _formatError,
            reason: '$index',
          );
        }
      });

      test('a line named twice in one step', () {
        expect(
          _loadAnswer(
            _answer(
              steps: [
                {
                  'lines': [
                    {'line': 0, 'mention': 'a'},
                    {'line': 0, 'mention': 'b'},
                  ],
                },
                {'lines': <Object?>[]},
                {'lines': <Object?>[]},
              ],
            ),
          ),
          _formatError,
        );
      });
    });

    test('lets a failing request through as it is', () {
      expect(
        _load((_) async => throw StateError('offline')),
        throwsA(isA<StateError>()),
      );
    });

    test('the same line in two steps is fine', () async {
      final assignment = await _loadAnswer(
        _answer(
          steps: [
            {
              'lines': [
                {'line': 0, 'mention': 'Zwiebel'},
              ],
            },
            {
              'lines': [
                {'line': 0, 'mention': ''},
              ],
            },
            {'lines': <Object?>[]},
          ],
        ),
      );

      expect(assignment.linesOfStep(1).single.line, 0);
    });
  });
}
