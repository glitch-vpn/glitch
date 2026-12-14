// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kill_switch_row_focus.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A request to put the keyboard on the kill switch's row. Zero is none; the
/// row that takes it sets it back to zero, so a later visit to Settings does
/// not land there again.

@ProviderFor(KillSwitchRowFocus)
final killSwitchRowFocusProvider = KillSwitchRowFocusProvider._();

/// A request to put the keyboard on the kill switch's row. Zero is none; the
/// row that takes it sets it back to zero, so a later visit to Settings does
/// not land there again.
final class KillSwitchRowFocusProvider
    extends $NotifierProvider<KillSwitchRowFocus, int> {
  /// A request to put the keyboard on the kill switch's row. Zero is none; the
  /// row that takes it sets it back to zero, so a later visit to Settings does
  /// not land there again.
  KillSwitchRowFocusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'killSwitchRowFocusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$killSwitchRowFocusHash();

  @$internal
  @override
  KillSwitchRowFocus create() => KillSwitchRowFocus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$killSwitchRowFocusHash() =>
    r'c13bdb013ed6674a874b6eb1455cc727df0e2ac8';

/// A request to put the keyboard on the kill switch's row. Zero is none; the
/// row that takes it sets it back to zero, so a later visit to Settings does
/// not land there again.

abstract class _$KillSwitchRowFocus extends $Notifier<int> {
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
