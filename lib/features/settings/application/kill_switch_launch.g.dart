// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kill_switch_launch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Turns Launch at sign-in on with the kill switch, so the General row reads
/// on. Windows keeps that choice as the current user's Run entry. The result
/// is the write's.

@ProviderFor(killSwitchLaunchAtSignIn)
final killSwitchLaunchAtSignInProvider = KillSwitchLaunchAtSignInProvider._();

/// Turns Launch at sign-in on with the kill switch, so the General row reads
/// on. Windows keeps that choice as the current user's Run entry. The result
/// is the write's.

final class KillSwitchLaunchAtSignInProvider
    extends
        $FunctionalProvider<
          Future<Result<void, RepositoryFailure>> Function(),
          Future<Result<void, RepositoryFailure>> Function(),
          Future<Result<void, RepositoryFailure>> Function()
        >
    with $Provider<Future<Result<void, RepositoryFailure>> Function()> {
  /// Turns Launch at sign-in on with the kill switch, so the General row reads
  /// on. Windows keeps that choice as the current user's Run entry. The result
  /// is the write's.
  KillSwitchLaunchAtSignInProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'killSwitchLaunchAtSignInProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$killSwitchLaunchAtSignInHash();

  @$internal
  @override
  $ProviderElement<Future<Result<void, RepositoryFailure>> Function()>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Future<Result<void, RepositoryFailure>> Function() create(Ref ref) {
    return killSwitchLaunchAtSignIn(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<Result<void, RepositoryFailure>> Function() value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
        Future<Result<void, RepositoryFailure>> Function()
      >(value),
    );
  }
}

String _$killSwitchLaunchAtSignInHash() =>
    r'5fffd57ff815bebbcbf93c1298076a4e6257a2f9';
