// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sending_listener_opener.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Finds this device's LAN address and name and opens the listener that
/// sends, as [SendingListenerOpener] says.

@ProviderFor(sendingListenerOpener)
final sendingListenerOpenerProvider = SendingListenerOpenerProvider._();

/// Finds this device's LAN address and name and opens the listener that
/// sends, as [SendingListenerOpener] says.

final class SendingListenerOpenerProvider
    extends
        $FunctionalProvider<
          SendingListenerOpener,
          SendingListenerOpener,
          SendingListenerOpener
        >
    with $Provider<SendingListenerOpener> {
  /// Finds this device's LAN address and name and opens the listener that
  /// sends, as [SendingListenerOpener] says.
  SendingListenerOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sendingListenerOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sendingListenerOpenerHash();

  @$internal
  @override
  $ProviderElement<SendingListenerOpener> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SendingListenerOpener create(Ref ref) {
    return sendingListenerOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SendingListenerOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SendingListenerOpener>(value),
    );
  }
}

String _$sendingListenerOpenerHash() =>
    r'3a3355db94ef3c90bc06980a0e848dae58154526';
