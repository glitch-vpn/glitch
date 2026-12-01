// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tablet_open_tile.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shelf tile whose servers the tablet's Home lists: a provider's group key
/// or Auto's id, null while the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.

@ProviderFor(TabletOpenTile)
final tabletOpenTileProvider = TabletOpenTileProvider._();

/// The shelf tile whose servers the tablet's Home lists: a provider's group key
/// or Auto's id, null while the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.
final class TabletOpenTileProvider
    extends $NotifierProvider<TabletOpenTile, Object?> {
  /// The shelf tile whose servers the tablet's Home lists: a provider's group key
  /// or Auto's id, null while the page follows the choice in force. It lives
  /// beside the page rather than in it, so a window that turns to the phone's
  /// shell and back finds the tile still open.
  TabletOpenTileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tabletOpenTileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tabletOpenTileHash();

  @$internal
  @override
  TabletOpenTile create() => TabletOpenTile();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Object? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Object?>(value),
    );
  }
}

String _$tabletOpenTileHash() => r'85d7c4fc025828c92bea7e2954424b76b438f231';

/// The shelf tile whose servers the tablet's Home lists: a provider's group key
/// or Auto's id, null while the page follows the choice in force. It lives
/// beside the page rather than in it, so a window that turns to the phone's
/// shell and back finds the tile still open.

abstract class _$TabletOpenTile extends $Notifier<Object?> {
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
