// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_clearing.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notices Clear all is hiding while its Undo is on offer. They leave the
/// list at once and are dismissed for good once [undoWindow] has passed, since
/// a dismissal is not taken back in the store.

@ProviderFor(NoticeClearing)
final noticeClearingProvider = NoticeClearingProvider._();

/// The notices Clear all is hiding while its Undo is on offer. They leave the
/// list at once and are dismissed for good once [undoWindow] has passed, since
/// a dismissal is not taken back in the store.
final class NoticeClearingProvider
    extends $NotifierProvider<NoticeClearing, Set<int>> {
  /// The notices Clear all is hiding while its Undo is on offer. They leave the
  /// list at once and are dismissed for good once [undoWindow] has passed, since
  /// a dismissal is not taken back in the store.
  NoticeClearingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeClearingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeClearingHash();

  @$internal
  @override
  NoticeClearing create() => NoticeClearing();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }
}

String _$noticeClearingHash() => r'ff6ad2fddbea1d224f01010affd5c1c1cf8e9a96';

/// The notices Clear all is hiding while its Undo is on offer. They leave the
/// list at once and are dismissed for good once [undoWindow] has passed, since
/// a dismissal is not taken back in the store.

abstract class _$NoticeClearing extends $Notifier<Set<int>> {
  Set<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<int>, Set<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<int>, Set<int>>,
              Set<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
