// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_assignments_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Asks the AI for the symbols and the step assignment of every saved recipe
/// and Vorlage that lacks them: those saved by any flow, those from before
/// the assignment existed, and those the AI did not answer for earlier. One
/// ask runs at a time.
///
/// Each recipe and its lines and steps are tried once while this controller
/// lives, which is until the next app start. The first failure that is not
/// an unusable answer stops the sweep for this app run, since the next
/// recipe would fail too.
///
/// The sweep waits for the update status and stays off while the app needs an
/// update (see `architecture/hygiene.md`); [assignSaved], which the cook's own
/// save asks for, does not wait.
///
/// The state holds the id of every saved recipe that [assignSaved] could not
/// assign, in the order it happened; the listener tells the cook.

@ProviderFor(RecipeAssignmentsController)
final recipeAssignmentsControllerProvider =
    RecipeAssignmentsControllerProvider._();

/// Asks the AI for the symbols and the step assignment of every saved recipe
/// and Vorlage that lacks them: those saved by any flow, those from before
/// the assignment existed, and those the AI did not answer for earlier. One
/// ask runs at a time.
///
/// Each recipe and its lines and steps are tried once while this controller
/// lives, which is until the next app start. The first failure that is not
/// an unusable answer stops the sweep for this app run, since the next
/// recipe would fail too.
///
/// The sweep waits for the update status and stays off while the app needs an
/// update (see `architecture/hygiene.md`); [assignSaved], which the cook's own
/// save asks for, does not wait.
///
/// The state holds the id of every saved recipe that [assignSaved] could not
/// assign, in the order it happened; the listener tells the cook.
final class RecipeAssignmentsControllerProvider
    extends $NotifierProvider<RecipeAssignmentsController, List<String>> {
  /// Asks the AI for the symbols and the step assignment of every saved recipe
  /// and Vorlage that lacks them: those saved by any flow, those from before
  /// the assignment existed, and those the AI did not answer for earlier. One
  /// ask runs at a time.
  ///
  /// Each recipe and its lines and steps are tried once while this controller
  /// lives, which is until the next app start. The first failure that is not
  /// an unusable answer stops the sweep for this app run, since the next
  /// recipe would fail too.
  ///
  /// The sweep waits for the update status and stays off while the app needs an
  /// update (see `architecture/hygiene.md`); [assignSaved], which the cook's own
  /// save asks for, does not wait.
  ///
  /// The state holds the id of every saved recipe that [assignSaved] could not
  /// assign, in the order it happened; the listener tells the cook.
  RecipeAssignmentsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAssignmentsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAssignmentsControllerHash();

  @$internal
  @override
  RecipeAssignmentsController create() => RecipeAssignmentsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$recipeAssignmentsControllerHash() =>
    r'a48fb3ff1c91b2a6ee01801c7b95c9ea543e4925';

/// Asks the AI for the symbols and the step assignment of every saved recipe
/// and Vorlage that lacks them: those saved by any flow, those from before
/// the assignment existed, and those the AI did not answer for earlier. One
/// ask runs at a time.
///
/// Each recipe and its lines and steps are tried once while this controller
/// lives, which is until the next app start. The first failure that is not
/// an unusable answer stops the sweep for this app run, since the next
/// recipe would fail too.
///
/// The sweep waits for the update status and stays off while the app needs an
/// update (see `architecture/hygiene.md`); [assignSaved], which the cook's own
/// save asks for, does not wait.
///
/// The state holds the id of every saved recipe that [assignSaved] could not
/// assign, in the order it happened; the listener tells the cook.

abstract class _$RecipeAssignmentsController extends $Notifier<List<String>> {
  List<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
