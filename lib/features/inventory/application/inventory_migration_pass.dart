import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';

/// One pass of an owner. It ends when [over], and only writes while
/// [writing]; it is [abandoned] when its ref is disposed before it writes.
class _Pass {
  new(this.ref);

  final Ref ref;
  late final Future<void> done;
  bool writing = false;
  bool over = false;

  bool get abandoned => !writing && !ref.mounted;
}

/// The pass that runs per owner (a repository), so that a rebuild of its
/// controller does not start a second one.
final _passes = Expando<_Pass>('InventoryMigrationPass');

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Runs [migrate]
/// once for [owner] at a time, when [hasWork] says there is work and the
/// update status says that this app is not below the minimum version (an
/// older app must not rewrite what a newer one migrated). The status is only
/// asked when there is work. A failure is logged under [name]. [ref] is
/// checked after every wait. A call while a pass is live gets that pass; a
/// pass whose ref is disposed before it writes is over and never writes, so a
/// new call starts its own.
Future<void> runInventoryMigrationPass(
  Ref ref,
  Object owner, {
  required String name,
  required Future<bool> Function() hasWork,
  required Future<void> Function() migrate,
}) {
  final running = _passes[owner];
  if (running != null && !running.over && !running.abandoned) {
    return running.done;
  }
  final pass = _Pass(ref);
  _passes[owner] = pass;
  return pass.done = _run(pass, name, hasWork, migrate);
}

Future<void> _run(
  _Pass pass,
  String name,
  Future<bool> Function() hasWork,
  Future<void> Function() migrate,
) async {
  final ref = pass.ref;
  try {
    if (!await hasWork() || !ref.mounted) return;
    final status = await _updateStatus(ref);
    if (status == null || status is AppUpdateRequired) return;
    if (!ref.mounted) return;
    pass.writing = true;
    await migrate();
  } on Object catch (error, stackTrace) {
    log(
      'Old stored items stay unmigrated.',
      name: name,
      error: error,
      stackTrace: stackTrace,
    );
  } finally {
    pass.over = true;
  }
}

/// The update status, once it has a value; its error when it fails; null when
/// [ref] is disposed first. The provider lives until then.
Future<AppUpdateStatus?> _updateStatus(Ref ref) {
  final done = Completer<AppUpdateStatus?>();
  ref.onDispose(() {
    if (!done.isCompleted) done.complete();
  });
  final subscription = ref.listen(appUpdateStatusProvider, (_, next) {
    if (done.isCompleted) return;
    switch (next) {
      case AsyncData(:final value):
        done.complete(value);
      case AsyncError(:final error, :final stackTrace):
        done.completeError(error, stackTrace);
      case AsyncLoading():
    }
  }, fireImmediately: true);
  return done.future.whenComplete(subscription.close);
}
