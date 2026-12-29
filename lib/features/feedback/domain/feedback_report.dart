import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yamt/core/domain/date_time_json_converter.dart';

part 'feedback_report.freezed.dart';
part 'feedback_report.g.dart';

/// The most characters a report holds; `firestore.rules` has the same limit.
const feedbackMaxTextLength = 2000;

/// The most pictures a report holds; `firestore.rules` has the same limit.
const feedbackMaxPictures = 3;

/// How far we are with a report.
enum FeedbackStatus {
  /// Sent, not opened by us yet.
  @JsonValue('new')
  sent,

  /// Opened by us.
  read,

  /// Fixed in [FeedbackReport.fixedVersion].
  fixed,
}

/// A Meldung: what a user sent us from the app, with our state and answer.
@freezed
abstract class FeedbackReport with _$FeedbackReport {
  /// Creates a report.
  const factory({
    required String id,
    required String text,

    /// The file names of the pictures in the folder of the report.
    required List<String> pictures,
    @JsonKey(name: 'created_at')
    @DateTimeJsonConverter()
    required DateTime createdAt,
    required FeedbackStatus status,
    String? answer,
    @JsonKey(name: 'fixed_version') String? fixedVersion,

    /// When we last answered or marked it as fixed.
    @JsonKey(name: 'news_at') @DateTimeJsonConverter() DateTime? newsAt,
  }) = _FeedbackReport;

  /// Reads a report document.
  factory fromJson(Map<String, dynamic> json) => _$FeedbackReportFromJson(json);
}

/// What goes along with a report besides text and pictures (K13).
typedef FeedbackContext = ({
  String appVersion,
  String platform,

  /// The pattern of the page's address, such as `/home/recipe/:recipeId`, so
  /// it never holds the id of a recipe or an entry.
  String page,
  String language,
});

/// Whether [text] can be sent.
bool isSendableFeedback(String text) =>
    text.trim().isNotEmpty && text.length <= feedbackMaxTextLength;

/// Whether one of [reports] has an answer or a fix from after [seenAt], the
/// last time the user opened the list; `null` when they never did.
bool hasFeedbackNews(
  Iterable<FeedbackReport> reports, {
  required DateTime? seenAt,
}) => reports.any((report) {
  final newsAt = report.newsAt;
  return newsAt != null && (seenAt == null || newsAt.isAfter(seenAt));
});
