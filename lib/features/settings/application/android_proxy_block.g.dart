// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'android_proxy_block.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether Android's «Block connections without VPN» holds a proxy's traffic:
/// the app's network reports blocked, or the last VPN session saw lockdown on.
/// A block that lifts takes that memory with it, until a tunnel answers again.

@ProviderFor(AndroidProxyBlock)
final androidProxyBlockProvider = AndroidProxyBlockProvider._();

/// Whether Android's «Block connections without VPN» holds a proxy's traffic:
/// the app's network reports blocked, or the last VPN session saw lockdown on.
/// A block that lifts takes that memory with it, until a tunnel answers again.
final class AndroidProxyBlockProvider
    extends $NotifierProvider<AndroidProxyBlock, bool> {
  /// Whether Android's «Block connections without VPN» holds a proxy's traffic:
  /// the app's network reports blocked, or the last VPN session saw lockdown on.
  /// A block that lifts takes that memory with it, until a tunnel answers again.
  AndroidProxyBlockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'androidProxyBlockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$androidProxyBlockHash();

  @$internal
  @override
  AndroidProxyBlock create() => AndroidProxyBlock();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$androidProxyBlockHash() => r'1a75dc252f73f318ac9abfa9986d8264598703d2';

/// Whether Android's «Block connections without VPN» holds a proxy's traffic:
/// the app's network reports blocked, or the last VPN session saw lockdown on.
/// A block that lifts takes that memory with it, until a tunnel answers again.

abstract class _$AndroidProxyBlock extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
