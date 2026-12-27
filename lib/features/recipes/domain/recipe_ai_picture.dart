import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:yamt/core/domain/date_time_json_converter.dart';
import 'package:yamt/core/domain/local_day_window.dart';

part 'recipe_ai_picture.g.dart';

const _maxTries = 3;
const _tryTimeout = Duration(minutes: 10);

/// What a household keeps about the AI picture of a recipe: how often making
/// one was tried, and its address once it is made.
///
/// Every try costs money, so it counts when it starts. A try that never ends,
/// as after a crash, is a failed one.
@immutable
@JsonSerializable(
  fieldRename: FieldRename.snake,
  disallowUnrecognizedKeys: true,
)
class RecipeAiPicture {
  /// Creates the record.
  const new({required this.tries, required this.startedAt, this.url});

  /// Reads a record. Anything unknown in it is an error.
  factory fromJson(Map<String, dynamic> json) =>
      _$RecipeAiPictureFromJson(json);

  /// How often a picture was started.
  @JsonKey(required: true)
  final int tries;

  /// When the last try started.
  @JsonKey(required: true)
  @DateTimeJsonConverter()
  final DateTime startedAt;

  /// The address of the picture; `null` while none was made.
  @JsonKey(includeIfNull: false)
  final String? url;

  /// The stored form.
  Map<String, dynamic> toJson() => _$RecipeAiPictureToJson(this);

  /// Whether another picture may be paid for at [now]: none is made yet, there
  /// were fewer than three tries, and the last one is at least ten minutes old
  /// and of an earlier local day.
  bool mayTry(DateTime now) =>
      url == null &&
      tries < _maxTries &&
      now.difference(startedAt) >= _tryTimeout &&
      localDaysBetween(startedAt.toLocal(), now.toLocal()) > 0;
}

/// The answer to asking for a try at the AI picture of a recipe.
sealed class RecipeAiPictureClaim {
  const new();
}

/// The try is counted; the caller may pay for one picture now.
final class RecipeAiPictureClaimed extends RecipeAiPictureClaim {
  /// Creates the answer.
  const new();
}

/// The picture is made already.
final class RecipeAiPictureMade extends RecipeAiPictureClaim {
  /// Creates the answer.
  const new(this.url);

  /// The address of the picture.
  final String url;
}

/// No picture may be made now.
final class RecipeAiPictureRefused extends RecipeAiPictureClaim {
  /// Creates the answer.
  const new();
}
