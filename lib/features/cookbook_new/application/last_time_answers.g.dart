// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_time_answers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the cook answered at "Wie letztes Mal" of the cooking [cookingId] for
/// other portions than cooked; the next cooking asks anew. It lasts while the
/// recipe page is open, and a cooking started from the page takes it; nothing
/// of it is stored.

@ProviderFor(LastTimeAnswersState)
final lastTimeAnswersStateProvider = LastTimeAnswersStateFamily._();

/// What the cook answered at "Wie letztes Mal" of the cooking [cookingId] for
/// other portions than cooked; the next cooking asks anew. It lasts while the
/// recipe page is open, and a cooking started from the page takes it; nothing
/// of it is stored.
final class LastTimeAnswersStateProvider
    extends $NotifierProvider<LastTimeAnswersState, LastTimeAnswers> {
  /// What the cook answered at "Wie letztes Mal" of the cooking [cookingId] for
  /// other portions than cooked; the next cooking asks anew. It lasts while the
  /// recipe page is open, and a cooking started from the page takes it; nothing
  /// of it is stored.
  LastTimeAnswersStateProvider._({
    required LastTimeAnswersStateFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'lastTimeAnswersStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lastTimeAnswersStateHash();

  @override
  String toString() {
    return r'lastTimeAnswersStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LastTimeAnswersState create() => LastTimeAnswersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LastTimeAnswers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LastTimeAnswers>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LastTimeAnswersStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lastTimeAnswersStateHash() =>
    r'1bb58d7b1bf975a42304055054432c48c7b6234f';

/// What the cook answered at "Wie letztes Mal" of the cooking [cookingId] for
/// other portions than cooked; the next cooking asks anew. It lasts while the
/// recipe page is open, and a cooking started from the page takes it; nothing
/// of it is stored.

final class LastTimeAnswersStateFamily extends $Family
    with
        $ClassFamilyOverride<
          LastTimeAnswersState,
          LastTimeAnswers,
          LastTimeAnswers,
          LastTimeAnswers,
          String
        > {
  LastTimeAnswersStateFamily._()
    : super(
        retry: null,
        name: r'lastTimeAnswersStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the cook answered at "Wie letztes Mal" of the cooking [cookingId] for
  /// other portions than cooked; the next cooking asks anew. It lasts while the
  /// recipe page is open, and a cooking started from the page takes it; nothing
  /// of it is stored.

  LastTimeAnswersStateProvider call(String cookingId) =>
      LastTimeAnswersStateProvider._(argument: cookingId, from: this);

  @override
  String toString() => r'lastTimeAnswersStateProvider';
}

/// What the cook answered at "Wie letztes Mal" of the cooking [cookingId] for
/// other portions than cooked; the next cooking asks anew. It lasts while the
/// recipe page is open, and a cooking started from the page takes it; nothing
/// of it is stored.

abstract class _$LastTimeAnswersState extends $Notifier<LastTimeAnswers> {
  late final _$args = ref.$arg as String;
  String get cookingId => _$args;

  LastTimeAnswers build(String cookingId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LastTimeAnswers, LastTimeAnswers>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LastTimeAnswers, LastTimeAnswers>,
              LastTimeAnswers,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
