// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_failure_notice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Says in Android's shade why a connect failed, while no interface is on the
/// screen to say it, and takes it away once it is no longer so. The notice
/// outlives the process that showed it, so a session that comes up here takes
/// away one from before.

@ProviderFor(connectFailureNotice)
final connectFailureNoticeProvider = ConnectFailureNoticeProvider._();

/// Says in Android's shade why a connect failed, while no interface is on the
/// screen to say it, and takes it away once it is no longer so. The notice
/// outlives the process that showed it, so a session that comes up here takes
/// away one from before.

final class ConnectFailureNoticeProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Says in Android's shade why a connect failed, while no interface is on the
  /// screen to say it, and takes it away once it is no longer so. The notice
  /// outlives the process that showed it, so a session that comes up here takes
  /// away one from before.
  ConnectFailureNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectFailureNoticeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectFailureNoticeHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return connectFailureNotice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$connectFailureNoticeHash() =>
    r'82d325f68689353751914b7eca3f53dd188c89e1';
