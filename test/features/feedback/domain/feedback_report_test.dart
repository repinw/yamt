import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';

void main() {
  test('reads a stored report with its answer', () {
    final report = FeedbackReport.fromJson({
      'id': 'm1',
      'text': 'Der Scanner erkennt die Packung nicht.',
      'pictures': ['a.jpg'],
      'created_at': DateTime(2026, 12, 3),
      'status': 'fixed',
      'answer': 'Danke!',
      'fixed_version': '3.12',
      'news_at': DateTime(2026, 12, 5),
    });

    expect(report.status, FeedbackStatus.fixed);
    expect(report.pictures, ['a.jpg']);
    expect(report.answer, 'Danke!');
    expect(report.fixedVersion, '3.12');
    expect(report.newsAt, DateTime(2026, 12, 5));
  });

  test('K7: a text needs a character other than a space', () {
    const texts = {'': false, '   ': false, 'Scanner geht nicht': true};
    for (final MapEntry(key: text, value: sendable) in texts.entries) {
      expect(isSendableFeedback(text), sendable, reason: '"$text"');
    }
    expect(isSendableFeedback('a' * 2000), isTrue);
    expect(isSendableFeedback('a' * 2001), isFalse);
  });

  group('K19: news since the list was opened', () {
    final opened = DateTime(2026, 12, 10);
    FeedbackReport report({DateTime? newsAt}) => FeedbackReport(
      id: 'm1',
      text: 'x',
      pictures: const [],
      createdAt: DateTime(2026, 12),
      status: FeedbackStatus.read,
      newsAt: newsAt,
    );

    test('only a later answer or fix counts', () {
      expect(hasFeedbackNews([report()], seenAt: opened), isFalse);
      expect(
        hasFeedbackNews([
          report(newsAt: DateTime(2026, 12, 9)),
        ], seenAt: opened),
        isFalse,
      );
      expect(
        hasFeedbackNews([
          report(newsAt: DateTime(2026, 12, 11)),
        ], seenAt: opened),
        isTrue,
      );
    });

    test('any answer counts before the list was ever opened', () {
      final answered = report(newsAt: DateTime(2026, 12, 2));
      expect(hasFeedbackNews([answered], seenAt: null), isTrue);
    });
  });
}
