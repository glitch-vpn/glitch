// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'background_refresh_host.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The interface's side of the notices' push, on every platform: every notice
/// a refresh here records is pushed as it arrives, or as the update the person
/// asked for ends, which on a desktop is only the toast the window raises for it
/// (`PlatformNoticePusher.postsToSystem`).
///
/// On Android it is also the interface's side of the background job, in the
/// engine the activity owns: the job is enqueued while a subscription exists
/// and cancelled when none does; a run the job asks for (`runDue`) is done here
/// on the one database connection, and `refreshed` says a headless run wrote
/// behind it. Watched from the composition root; nothing else reads it, and the
/// channel has this one handler.

@ProviderFor(refreshAndPushHost)
final refreshAndPushHostProvider = RefreshAndPushHostProvider._();

/// The interface's side of the notices' push, on every platform: every notice
/// a refresh here records is pushed as it arrives, or as the update the person
/// asked for ends, which on a desktop is only the toast the window raises for it
/// (`PlatformNoticePusher.postsToSystem`).
///
/// On Android it is also the interface's side of the background job, in the
/// engine the activity owns: the job is enqueued while a subscription exists
/// and cancelled when none does; a run the job asks for (`runDue`) is done here
/// on the one database connection, and `refreshed` says a headless run wrote
/// behind it. Watched from the composition root; nothing else reads it, and the
/// channel has this one handler.

final class RefreshAndPushHostProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// The interface's side of the notices' push, on every platform: every notice
  /// a refresh here records is pushed as it arrives, or as the update the person
  /// asked for ends, which on a desktop is only the toast the window raises for it
  /// (`PlatformNoticePusher.postsToSystem`).
  ///
  /// On Android it is also the interface's side of the background job, in the
  /// engine the activity owns: the job is enqueued while a subscription exists
  /// and cancelled when none does; a run the job asks for (`runDue`) is done here
  /// on the one database connection, and `refreshed` says a headless run wrote
  /// behind it. Watched from the composition root; nothing else reads it, and the
  /// channel has this one handler.
  RefreshAndPushHostProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'refreshAndPushHostProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refreshAndPushHostHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return refreshAndPushHost(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$refreshAndPushHostHash() =>
    r'cb96b763b94c3dcfe56bc1d6da59d8d07ab37060';
