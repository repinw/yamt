import 'dart:async';

import 'package:feedback_admin/src/report.dart';
import 'package:feedback_admin/src/report_store.dart';
import 'package:material_ui/material_ui.dart';

/// The longest answer and version that the rules take. They count no more
/// characters than `String.length` does.
const _maxAnswer = 2000;
const _maxVersion = 32;

/// The state and the answer of a Meldung (W5).
class ReportReply extends StatefulWidget {
  /// Creates the form for [report].
  const new({required this.report, required this.store, super.key});

  /// The Meldung.
  final Report report;

  /// Writes the changes.
  final ReportStore store;

  @override
  State<ReportReply> createState() => _ReportReplyState();
}

class _ReportReplyState extends State<ReportReply> {
  late final _answer = TextEditingController(text: widget.report.answer);
  late final _version = TextEditingController(text: widget.report.fixedVersion);
  late bool _isFixed = widget.report.status == ReportStatus.fixed;

  /// What the server holds. A change of ours that it may still refuse does not
  /// count, or a refusal would look like a change from elsewhere.
  late Report _stored;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _stored = widget.report;
  }

  /// Takes over what changed on the server, but never over a draft.
  @override
  void didUpdateWidget(ReportReply oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = _stored;
    final now = widget.report;
    if (now.isPending) return;
    _stored = now;
    // From new to read is our own doing and leaves a chosen "Behoben" alone.
    final isFixed = now.status == ReportStatus.fixed;
    if ((before.status == ReportStatus.fixed) != isFixed) _isFixed = isFixed;
    if (before.answer != now.answer && _answer.text.trim() == before.answer) {
      _answer.text = now.answer;
    }
    if (before.fixedVersion != now.fixedVersion &&
        _version.text.trim() == before.fixedVersion) {
      _version.text = now.fixedVersion;
    }
  }

  @override
  void dispose() {
    _answer.dispose();
    _version.dispose();
    super.dispose();
  }

  Future<void> _save(Future<void> Function() write) async {
    final wasFixed = _stored.status == ReportStatus.fixed;
    setState(() {
      _busy = true;
      _error = null;
    });
    // Without a connection the change waits in the browser, and so does this.
    final slow = Timer(const Duration(seconds: 15), () {
      if (!mounted) return;
      setState(
        () => _error =
            'Noch keine Verbindung. Lass die Seite offen, dann wird es '
            'gespeichert, sobald du wieder online bist.',
      );
    });
    try {
      await write();
      _error = null;
    } on Object catch (error) {
      debugPrint('Saving failed: $error');
      _error = 'Das Speichern hat nicht geklappt. Versuche es noch einmal.';
      _isFixed = _isFixed || wasFixed;
    } finally {
      slow.cancel();
    }
    if (mounted) setState(() => _busy = false);
  }

  void _setFixed({required bool isFixed}) {
    setState(() => _isFixed = isFixed);
    if (!isFixed && widget.report.status == ReportStatus.fixed) {
      unawaited(_save(() => widget.store.reopen(widget.report)));
    }
  }

  String? _tooLong(String text, int max) => text.length <= max
      ? null
      : 'Zu lang: ${text.length} von höchstens $max Zeichen.';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_answer, _version]),
    builder: (context, _) {
      final report = widget.report;
      final version = _version.text.trim();
      final answer = _answer.text.trim();
      final canFix =
          !_busy &&
          version.isNotEmpty &&
          version.length <= _maxVersion &&
          (report.status != ReportStatus.fixed ||
              version != report.fixedVersion);
      final canAnswer =
          !_busy && answer.length <= _maxAnswer && answer != report.answer;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          SegmentedButton<bool>(
            key: const Key('state'),
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Gelesen')),
              ButtonSegment(value: true, label: Text('Behoben')),
            ],
            selected: {_isFixed},
            onSelectionChanged: _busy
                ? null
                : (choice) => _setFixed(isFixed: choice.single),
          ),
          if (_isFixed) ...[
            TextField(
              key: const Key('version'),
              controller: _version,
              decoration: InputDecoration(
                labelText: 'Behoben in Version',
                errorText: _tooLong(version, _maxVersion),
              ),
            ),
            OutlinedButton(
              key: const Key('save_version'),
              onPressed: canFix
                  ? () => unawaited(
                      _save(() => widget.store.markFixed(report, version)),
                    )
                  : null,
              child: const Text('Als behoben speichern'),
            ),
          ],
          TextField(
            key: const Key('answer'),
            controller: _answer,
            minLines: 4,
            maxLines: 12,
            decoration: InputDecoration(
              labelText: 'Antwort, erscheint im „Verlauf“ der App',
              errorText: _tooLong(answer, _maxAnswer),
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
          ),
          FilledButton(
            key: const Key('save_answer'),
            onPressed: canAnswer
                ? () => unawaited(
                    _save(() => widget.store.saveAnswer(report, _answer.text)),
                  )
                : null,
            child: const Text('Antwort speichern'),
          ),
          if (_error case final error?)
            Text(
              error,
              key: const Key('save_error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      );
    },
  );
}
