// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ai_assignment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeAiAssignment _$RecipeAiAssignmentFromJson(Map<String, dynamic> json) =>
    RecipeAiAssignment(
      key: json['key'] as String,
      lines: (json['lines'] as List<dynamic>)
          .map((e) => RecipeLineSymbol.fromJson(e as Map<String, dynamic>))
          .toList(),
      steps: (json['steps'] as List<dynamic>)
          .map((e) => RecipeStepAssignment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RecipeAiAssignmentToJson(RecipeAiAssignment instance) =>
    <String, dynamic>{
      'key': instance.key,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'steps': instance.steps.map((e) => e.toJson()).toList(),
    };

RecipeLineSymbol _$RecipeLineSymbolFromJson(Map<String, dynamic> json) =>
    RecipeLineSymbol(symbol: json['symbol'] as String);

Map<String, dynamic> _$RecipeLineSymbolToJson(RecipeLineSymbol instance) =>
    <String, dynamic>{'symbol': instance.symbol};

RecipeStepAssignment _$RecipeStepAssignmentFromJson(
  Map<String, dynamic> json,
) => RecipeStepAssignment(
  lines: (json['lines'] as List<dynamic>)
      .map((e) => RecipeStepLine.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$RecipeStepAssignmentToJson(
  RecipeStepAssignment instance,
) => <String, dynamic>{'lines': instance.lines.map((e) => e.toJson()).toList()};

RecipeStepLine _$RecipeStepLineFromJson(Map<String, dynamic> json) =>
    RecipeStepLine(
      line: (json['line'] as num).toInt(),
      mention: json['mention'] as String,
    );

Map<String, dynamic> _$RecipeStepLineToJson(RecipeStepLine instance) =>
    <String, dynamic>{'line': instance.line, 'mention': instance.mention};
