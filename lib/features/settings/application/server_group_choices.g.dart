// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_group_choices.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every server group, the user's own servers first and then the providers in
/// their order; empty while the stored groups load.

@ProviderFor(serverGroupChoices)
final serverGroupChoicesProvider = ServerGroupChoicesProvider._();

/// Every server group, the user's own servers first and then the providers in
/// their order; empty while the stored groups load.

final class ServerGroupChoicesProvider
    extends
        $FunctionalProvider<
          List<ServerGroupChoice>,
          List<ServerGroupChoice>,
          List<ServerGroupChoice>
        >
    with $Provider<List<ServerGroupChoice>> {
  /// Every server group, the user's own servers first and then the providers in
  /// their order; empty while the stored groups load.
  ServerGroupChoicesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverGroupChoicesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverGroupChoicesHash();

  @$internal
  @override
  $ProviderElement<List<ServerGroupChoice>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ServerGroupChoice> create(Ref ref) {
    return serverGroupChoices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ServerGroupChoice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ServerGroupChoice>>(value),
    );
  }
}

String _$serverGroupChoicesHash() =>
    r'45326a24d6418ff9339295a8ad27c15f9a6c85e8';
