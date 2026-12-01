// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_provider_tile.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The provider whose servers a Home with a list on its page shows (the
/// tablet's, Home with Play's): a provider's group key or Auto's id, null while
/// the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.

@ProviderFor(OpenProviderTile)
final openProviderTileProvider = OpenProviderTileProvider._();

/// The provider whose servers a Home with a list on its page shows (the
/// tablet's, Home with Play's): a provider's group key or Auto's id, null while
/// the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.
final class OpenProviderTileProvider
    extends $NotifierProvider<OpenProviderTile, Object?> {
  /// The provider whose servers a Home with a list on its page shows (the
  /// tablet's, Home with Play's): a provider's group key or Auto's id, null while
  /// the page follows the choice in force. It lives
  /// beside the page rather than in it, so a window that turns to the phone's
  /// shell and back finds the tile still open.
  OpenProviderTileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openProviderTileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openProviderTileHash();

  @$internal
  @override
  OpenProviderTile create() => OpenProviderTile();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Object? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Object?>(value),
    );
  }
}

String _$openProviderTileHash() => r'd6490ec3de6d0af8f9ae073f0128be67dc62abcf';

/// The provider whose servers a Home with a list on its page shows (the
/// tablet's, Home with Play's): a provider's group key or Auto's id, null while
/// the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.

abstract class _$OpenProviderTile extends $Notifier<Object?> {
  Object? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Object?, Object?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Object?, Object?>,
              Object?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
