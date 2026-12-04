import 'dart:async';
import 'dart:convert';
import 'dart:math';

/// Stands in for the AI's recipe assignment template
/// (`recipe-assignment-template`): it answers [request] after a real
/// asynchronous gap with one symbol per ingredient line and the lines each
/// step uses, counts the calls, keeps the inputs, and can hold its answers
/// back like a slow AI call.
///
/// The input is `{name, lines, steps}`. The answer is
/// `{"lines": [{"symbol": "<name>"}],
///   "steps": [{"lines": [{"line": <int>, "mention": "<string>"}]}]}`.
/// Without [answer] it gives every line the symbol `other` and no step a
/// line.
class FakeRecipeAssignmentClient {
  /// Answers nothing when [noAnswer], like an AI that gives no text.
  new({this.noAnswer = false});

  /// Whether the answers are empty.
  bool noAnswer;

  /// What the next requests throw instead of answering; `null` answers.
  Exception? failure;

  /// Builds the answer of a request from its inputs; `null` gives the
  /// default answer.
  Map<String, Object?> Function(Map<String, Object?> inputs)? answer;

  /// How many requests were made.
  int calls = 0;

  /// The inputs of every request, in order.
  final List<Map<String, Object?>> inputs = [];

  /// The most requests that were running at the same moment.
  int mostRunning = 0;

  int _running = 0;
  Completer<void>? _held;

  /// Holds back the answers until [release].
  void hold() => _held ??= Completer<void>();

  /// Lets the answers go.
  void release() {
    _held?.complete();
    _held = null;
  }

  /// Answers one request; goes to `recipeAssignmentTemplateClientProvider`.
  Future<String?> request(Map<String, Object?> inputs) async {
    calls += 1;
    this.inputs.add(inputs);
    _running += 1;
    mostRunning = max(mostRunning, _running);
    await _held?.future;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    _running -= 1;
    if (failure case final failure?) {
      throw failure;
    }
    if (noAnswer) {
      return null;
    }
    final custom = answer;
    if (custom != null) {
      return jsonEncode(custom(inputs));
    }
    final lines = inputs['lines']! as List<Object?>;
    final steps = inputs['steps']! as List<Object?>;
    return jsonEncode({
      'lines': [
        for (final _ in lines) {'symbol': 'other'},
      ],
      'steps': [
        for (final _ in steps) {'lines': <Object?>[]},
      ],
    });
  }
}
