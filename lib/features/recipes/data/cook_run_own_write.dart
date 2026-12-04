import 'package:yamt/features/recipes/domain/cook_run.dart';

/// A write of this repository, which the local cache may not show yet.
typedef CookRunOwnWrite = ({
  /// The stored documents it replaces. A read that returns one of them ran
  /// before the write was applied; the seal's random nonce makes them unique.
  List<Map<String, dynamic>> replaced,

  /// The stored document it wrote, with its generation.
  Map<String, dynamic> sealed,

  /// The run it wrote.
  CookRun run,

  /// The document `CookRunRepository.create` wrote while it may not have
  /// landed yet: until its commit completes or a read shows a document of
  /// the run, a read of none ran before it. `null` after that.
  Map<String, dynamic>? created,
});
