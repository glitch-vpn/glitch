// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_resume.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Resumes the stored selection in VPN mode with no administrator prompt.
/// The composition root wires this to Home
/// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.

@ProviderFor(unattendedConnect)
final unattendedConnectProvider = UnattendedConnectProvider._();

/// Resumes the stored selection in VPN mode with no administrator prompt.
/// The composition root wires this to Home
/// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.

final class UnattendedConnectProvider
    extends
        $FunctionalProvider<
          Future<Result<void, ConnectFailure>> Function(),
          Future<Result<void, ConnectFailure>> Function(),
          Future<Result<void, ConnectFailure>> Function()
        >
    with $Provider<Future<Result<void, ConnectFailure>> Function()> {
  /// Resumes the stored selection in VPN mode with no administrator prompt.
  /// The composition root wires this to Home
  /// (`lib/app/app_container.dart`), and where nothing is wired it does nothing.
  UnattendedConnectProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unattendedConnectProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unattendedConnectHash();

  @$internal
  @override
  $ProviderElement<Future<Result<void, ConnectFailure>> Function()>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<Result<void, ConnectFailure>> Function() create(Ref ref) {
    return unattendedConnect(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<Result<void, ConnectFailure>> Function() value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<Result<void, ConnectFailure>> Function()>(
            value,
          ),
    );
  }
}

String _$unattendedConnectHash() => r'f16cced0d5b6d0e8ed80bf29f3cfbcc49489b4ec';

/// Connects again when the Windows service that carried the session is back,
/// and at once when only its tunnel was taken away
/// (`docs/map/vpn.md`, *Reattach, and what the core owns*).

@ProviderFor(ServiceResume)
final serviceResumeProvider = ServiceResumeProvider._();

/// Connects again when the Windows service that carried the session is back,
/// and at once when only its tunnel was taken away
/// (`docs/map/vpn.md`, *Reattach, and what the core owns*).
final class ServiceResumeProvider
    extends $NotifierProvider<ServiceResume, ServiceResumeState> {
  /// Connects again when the Windows service that carried the session is back,
  /// and at once when only its tunnel was taken away
  /// (`docs/map/vpn.md`, *Reattach, and what the core owns*).
  ServiceResumeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serviceResumeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serviceResumeHash();

  @$internal
  @override
  ServiceResume create() => ServiceResume();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServiceResumeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServiceResumeState>(value),
    );
  }
}

String _$serviceResumeHash() => r'5df07b72858662b26b5c9631feb428eee8548699';

/// Connects again when the Windows service that carried the session is back,
/// and at once when only its tunnel was taken away
/// (`docs/map/vpn.md`, *Reattach, and what the core owns*).

abstract class _$ServiceResume extends $Notifier<ServiceResumeState> {
  ServiceResumeState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ServiceResumeState, ServiceResumeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ServiceResumeState, ServiceResumeState>,
              ServiceResumeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
