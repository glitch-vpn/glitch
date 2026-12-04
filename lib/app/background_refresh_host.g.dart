// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'background_refresh_host.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The interface's side of Android's background job, in the engine the activity
/// owns: the job is enqueued while a subscription exists and cancelled when none
/// does; a run the job asks for (`runDue`) is done here on the one database
/// connection, and `refreshed` says a headless run wrote behind it. Every
/// notice a refresh here records is pushed as it arrives. Watched from the
/// composition root; nothing else reads it, and the channel has this one
/// handler.

@ProviderFor(backgroundRefreshHost)
final backgroundRefreshHostProvider = BackgroundRefreshHostProvider._();

/// The interface's side of Android's background job, in the engine the activity
/// owns: the job is enqueued while a subscription exists and cancelled when none
/// does; a run the job asks for (`runDue`) is done here on the one database
/// connection, and `refreshed` says a headless run wrote behind it. Every
/// notice a refresh here records is pushed as it arrives. Watched from the
/// composition root; nothing else reads it, and the channel has this one
/// handler.

final class BackgroundRefreshHostProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// The interface's side of Android's background job, in the engine the activity
  /// owns: the job is enqueued while a subscription exists and cancelled when none
  /// does; a run the job asks for (`runDue`) is done here on the one database
  /// connection, and `refreshed` says a headless run wrote behind it. Every
  /// notice a refresh here records is pushed as it arrives. Watched from the
  /// composition root; nothing else reads it, and the channel has this one
  /// handler.
  BackgroundRefreshHostProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backgroundRefreshHostProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backgroundRefreshHostHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return backgroundRefreshHost(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$backgroundRefreshHostHash() =>
    r'934abb65848a6125294279164f7f1b172c3fd1c6';
