import 'dart:async';

import 'package:feedback_admin/src/access.dart';
import 'package:feedback_admin/src/desk_page.dart';
import 'package:feedback_admin/src/report_store.dart';
import 'package:material_ui/material_ui.dart';

/// The web app: the sign-in, or the Meldungen for the developer (W1).
class AdminApp extends StatefulWidget {
  /// Creates the app.
  const new({
    required this.gate,
    required this.store,
    this.now = DateTime.now,
    super.key,
  });

  /// Knows who visits.
  final AccessGate gate;

  /// The Meldungen.
  final ReportStore store;

  /// The clock.
  final DateTime Function() now;

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  late final Stream<Access> _access = widget.gate.watch();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Meldungen',
    debugShowCheckedModeBanner: false,
    locale: const Locale('de'),
    supportedLocales: const [Locale('de')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFD4F53C),
        brightness: Brightness.dark,
      ),
    ),
    home: StreamBuilder(
      stream: _access,
      builder: (context, access) => switch (access.data) {
        _ when access.hasError => const Scaffold(
          body: Center(
            child: Text('Der Zugang ließ sich nicht prüfen. Lade neu.'),
          ),
        ),
        null => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        Access.granted => DeskPage(
          store: widget.store,
          now: widget.now,
          onSignOut: widget.gate.signOut,
        ),
        final closed => _ClosedPage(access: closed, gate: widget.gate),
      },
    ),
  );
}

class _ClosedPage extends StatefulWidget {
  const new({required this.access, required this.gate});

  final Access access;
  final AccessGate gate;

  @override
  State<_ClosedPage> createState() => _ClosedPageState();
}

class _ClosedPageState extends State<_ClosedPage> {
  bool _failed = false;

  Future<void> _change() async {
    setState(() => _failed = false);
    try {
      if (widget.access == Access.denied) {
        await widget.gate.signOut();
      } else {
        await widget.gate.signIn();
      }
    } on Object catch (error) {
      debugPrint('Sign-in or sign-out failed: $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDenied = widget.access == Access.denied;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              isDenied ? 'Kein Zugang' : 'Meldungen',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            FilledButton(
              key: const Key('change_account'),
              onPressed: () => unawaited(_change()),
              child: Text(isDenied ? 'Abmelden' : 'Mit Google anmelden'),
            ),
            if (_failed)
              Text(
                'Das hat nicht geklappt.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
