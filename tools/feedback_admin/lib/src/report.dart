import 'package:cloud_firestore/cloud_firestore.dart';

/// The state of a Meldung.
enum ReportStatus {
  /// Not opened yet.
  fresh('new', 'Neu'),

  /// Opened.
  read('read', 'Gelesen'),

  /// Fixed in a version.
  fixed('fixed', 'Behoben');

  new(this.stored, this.label);

  /// The value in Firestore.
  final String stored;

  /// The word on the page.
  final String label;
}

/// Which Meldungen the list shows (W2).
enum ReportFilter {
  /// New and read ones.
  open('Offen'),

  /// Fixed ones.
  fixed('Behoben'),

  /// All.
  all('Alle');

  new(this.label);

  /// The word on the button.
  final String label;

  /// Whether the list shows [report].
  bool shows(Report report) => switch (this) {
    open => report.status != ReportStatus.fixed,
    fixed => report.status == ReportStatus.fixed,
    all => true,
  };
}

/// A Meldung that a user sent from the app.
class Report {
  /// Reads the stored [data] of the Meldung [id].
  new fromStored(this.id, Map<String, dynamic> data, {this.isPending = false})
    : uid = data['uid'] as String,
      text = data['text'] as String,
      pictures = (data['pictures'] as List).cast<String>(),
      appVersion = data['app_version'] as String,
      platform = data['platform'] as String,
      page = data['page'] as String,
      language = data['language'] as String,
      sentAt = (data['created_at'] as Timestamp).toDate(),
      status = ReportStatus.values.firstWhere(
        (status) => status.stored == data['status'],
      ),
      answer = data['answer'] as String? ?? '',
      fixedVersion = data['fixed_version'] as String? ?? '';

  /// The id of the Meldung.
  final String id;

  /// The account that sent it.
  final String uid;

  /// What the user wrote.
  final String text;

  /// The file names of the pictures.
  final List<String> pictures;

  /// The version of the app.
  final String appVersion;

  /// The platform, such as `android`.
  final String platform;

  /// The pattern of the page's address, such as `/home/calories`.
  final String page;

  /// The language of the app, such as `de`.
  final String language;

  /// When it arrived.
  final DateTime sentAt;

  /// Its state.
  final ReportStatus status;

  /// Our answer, or empty.
  final String answer;

  /// The version that fixes it, or empty.
  final String fixedVersion;

  /// Whether it holds a change of ours that the server has not taken yet.
  final bool isPending;

  /// The paths of the pictures in Storage.
  List<String> get picturePaths => [
    for (final name in pictures) 'feedback/$uid/$id/$name',
  ];
}
