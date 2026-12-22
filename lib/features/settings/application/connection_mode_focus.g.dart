// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_mode_focus.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Counts the requests to put the keyboard on the chosen connection mode,
/// which takes the focus from the kill switch's row when that row leaves.

@ProviderFor(ConnectionModeFocus)
final connectionModeFocusProvider = ConnectionModeFocusProvider._();

/// Counts the requests to put the keyboard on the chosen connection mode,
/// which takes the focus from the kill switch's row when that row leaves.
final class ConnectionModeFocusProvider
    extends $NotifierProvider<ConnectionModeFocus, int> {
  /// Counts the requests to put the keyboard on the chosen connection mode,
  /// which takes the focus from the kill switch's row when that row leaves.
  ConnectionModeFocusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionModeFocusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionModeFocusHash();

  @$internal
  @override
  ConnectionModeFocus create() => ConnectionModeFocus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$connectionModeFocusHash() =>
    r'59c8fc97946f1baa4daff2a4e9e8b813a3c908b5';

/// Counts the requests to put the keyboard on the chosen connection mode,
/// which takes the focus from the kill switch's row when that row leaves.

abstract class _$ConnectionModeFocus extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
