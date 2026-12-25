import 'dart:convert';
import 'dart:developer' show log;

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';

part 'recipe_assignment_repository.g.dart';

/// Firebase AI server prompt template that tells which ingredient lines each
/// step of a recipe uses.
///
/// The prompt, model, and output schema live on the server, so they can
/// change without an app release.
const recipeAssignmentTemplateId = 'recipe-assignment-template';

const _requestTimeout = Duration(seconds: 60);
const _logName = 'RecipeAssignmentRepository';

/// Runs [recipeAssignmentTemplateId] with template [inputs] and returns the
/// response text.
typedef RecipeAssignmentTemplateClient = Future<String?> Function(
  Map<String, Object?> inputs,
);

/// Recipe assignment template client.
@riverpod
RecipeAssignmentTemplateClient recipeAssignmentTemplateClient(Ref ref) {
  final model = FirebaseAI.googleAI().templateGenerativeModel();
  return (inputs) async {
    final response = await model
        .generateContent(recipeAssignmentTemplateId, inputs: inputs)
        .timeout(_requestTimeout);
    return response.text;
  };
}

/// Recipe assignment repository.
@riverpod
RecipeAssignmentRepository recipeAssignmentRepository(Ref ref) =>
    RecipeAssignmentRepository(
      templateClient: ref.watch(recipeAssignmentTemplateClientProvider),
    );

/// Asks Firebase AI for the ingredient lines each step of a recipe uses.
class RecipeAssignmentRepository {
  /// Creates the repository.
  new({required this._templateClient});

  final RecipeAssignmentTemplateClient _templateClient;

  /// Assigns the recipe [name] with the ingredient [lines] and the [steps].
  /// The result carries the [recipeAssignmentKey] of [lines] and [steps].
  /// A line named more than once in one step counts once, at its first
  /// mention. Throws when the request fails; a [FormatException] says the
  /// answer cannot be used, as when it has another shape, does not give one
  /// entry per step, or names a line the recipe does not have.
  Future<RecipeAiAssignment> loadAssignment({
    required String name,
    required List<String> lines,
    required List<String> steps,
  }) async {
    final text = await _templateClient({
      'name': name,
      'lines': lines,
      'steps': steps,
    });
    if (kDebugMode) {
      log(
        'Raw recipe assignment response:\n${text ?? '<null>'}',
        name: _logName,
      );
    }
    if (text == null || text.trim().isEmpty) {
      throw const FormatException('Empty recipe assignment response');
    }
    final json = switch (jsonDecode(text)) {
      final Map<String, dynamic> map => map,
      final other => throw FormatException('Bad recipe assignment: $other'),
    };
    final answeredSteps = _list(json['steps'], 'steps');
    if (answeredSteps.length != steps.length) {
      throw const FormatException(
        'Recipe assignment does not match the recipe',
      );
    }

    return RecipeAiAssignment(
      key: recipeAssignmentKey(lines, steps),
      steps: [for (final step in answeredSteps) _step(step, lines.length)],
    );
  }

  static List<dynamic> _list(Object? value, String what) => switch (value) {
    final List<dynamic> list => list,
    final other => throw FormatException('Bad recipe assignment $what: $other'),
  };

  static RecipeStepAssignment _step(Object? json, int lineCount) {
    final used = switch (json) {
      {'lines': final List<dynamic> list} => list,
      _ => throw FormatException('Bad recipe assignment step: $json'),
    };
    final stepLines = [
      for (final line in used)
        switch (line) {
          {'line': final int index, 'mention': final String mention}
              when index >= 0 && index < lineCount =>
            RecipeStepLine(line: index, mention: mention),
          _ => throw FormatException('Bad recipe assignment step line: $line'),
        },
    ];
    final named = <int>{};
    return RecipeStepAssignment(
      lines: [
        for (final line in stepLines)
          if (named.add(line.line)) line,
      ],
    );
  }
}
