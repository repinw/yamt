import 'dart:async';

import 'package:collection/collection.dart';
import 'package:feedback_admin/src/report.dart';
import 'package:feedback_admin/src/report_list.dart';
import 'package:feedback_admin/src/report_store.dart';
import 'package:feedback_admin/src/report_view.dart';
import 'package:material_ui/material_ui.dart';

/// From this width on the list and the Meldung stand side by side (W6).
const _wideWidth = 900.0;

/// The Meldungen and the one that is open.
class DeskPage extends StatefulWidget {
  /// Creates the page.
  const new({
    required this.store,
    required this.now,
    required this.onSignOut,
    super.key,
  });

  /// The Meldungen.
  final ReportStore store;

  /// The clock.
  final DateTime Function() now;

  /// Signs out.
  final Future<void> Function() onSignOut;

  @override
  State<DeskPage> createState() => _DeskPageState();
}

class _DeskPageState extends State<DeskPage> {
  late final Stream<List<Report>> _reports = widget.store.watch();
  ReportFilter _filter = ReportFilter.open;
  String? _openId;

  /// Carries a typed answer along when the window changes between narrow and
  /// wide, which puts the Meldung elsewhere in the tree.
  GlobalKey _viewKey = GlobalKey();

  void _open(Report report) {
    if (report.id != _openId) {
      setState(() {
        _openId = report.id;
        _viewKey = GlobalKey();
      });
    }
    unawaited(_markRead(report));
  }

  /// The state in the list stays "Neu" when this fails; the next click tries
  /// again.
  Future<void> _markRead(Report report) async {
    try {
      await widget.store.markRead(report);
    } on Object catch (error) {
      debugPrint('Marking ${report.id} as read failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _reports,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Scaffold(
          body: Center(
            child: Text('Die Meldungen ließen sich nicht laden. Lade neu.'),
          ),
        );
      }
      final reports = snapshot.data;
      if (reports == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final open = reports.firstWhereOrNull((report) => report.id == _openId);
      final list = ReportList(
        reports: reports.where(_filter.shows).toList(),
        filter: _filter,
        openId: open?.id,
        now: widget.now(),
        onFilter: (filter) => setState(() => _filter = filter),
        onOpen: _open,
        onSignOut: () => unawaited(widget.onSignOut()),
      );
      final view = open == null
          ? null
          : ReportView(
              key: _viewKey,
              report: open,
              store: widget.store,
              now: widget.now(),
            );
      if (MediaQuery.sizeOf(context).width >= _wideWidth) {
        return Scaffold(
          body: Row(
            children: [
              SizedBox(width: 440, child: list),
              const VerticalDivider(width: 1),
              Expanded(
                child: view ?? const Center(child: Text('Wähle eine Meldung.')),
              ),
            ],
          ),
        );
      }
      return PopScope(
        canPop: view == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _openId = null);
        },
        child: Scaffold(
          appBar: view == null
              ? null
              : AppBar(
                  leading: BackButton(
                    onPressed: () => setState(() => _openId = null),
                  ),
                  title: const Text('Meldung'),
                ),
          body: SafeArea(child: view ?? list),
        ),
      );
    },
  );
}
