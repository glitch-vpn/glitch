// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_info.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(connectionInfo)
final connectionInfoProvider = ConnectionInfoFamily._();

final class ConnectionInfoProvider
    extends $FunctionalProvider<ConnectionInfo, ConnectionInfo, ConnectionInfo>
    with $Provider<ConnectionInfo> {
  ConnectionInfoProvider._({
    required ConnectionInfoFamily super.from,
    required ConnectionSelection super.argument,
  }) : super(
         retry: null,
         name: r'connectionInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$connectionInfoHash();

  @override
  String toString() {
    return r'connectionInfoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ConnectionInfo> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionInfo create(Ref ref) {
    final argument = this.argument as ConnectionSelection;
    return connectionInfo(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionInfo value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionInfo>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ConnectionInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$connectionInfoHash() => r'2bfe6c000dad9c51916791c33fb99b75bf51c1af';

final class ConnectionInfoFamily extends $Family
    with $FunctionalFamilyOverride<ConnectionInfo, ConnectionSelection> {
  ConnectionInfoFamily._()
    : super(
        retry: null,
        name: r'connectionInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ConnectionInfoProvider call(ConnectionSelection selection) =>
      ConnectionInfoProvider._(argument: selection, from: this);

  @override
  String toString() => r'connectionInfoProvider';
}
