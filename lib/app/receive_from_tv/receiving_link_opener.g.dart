// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receiving_link_opener.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Opens the link to a TV that sends, naming this device to it. It is the seam
/// a test overrides, since opening a link connects a socket.

@ProviderFor(receivingLinkOpener)
final receivingLinkOpenerProvider = ReceivingLinkOpenerProvider._();

/// Opens the link to a TV that sends, naming this device to it. It is the seam
/// a test overrides, since opening a link connects a socket.

final class ReceivingLinkOpenerProvider
    extends
        $FunctionalProvider<
          ReceivingLinkOpener,
          ReceivingLinkOpener,
          ReceivingLinkOpener
        >
    with $Provider<ReceivingLinkOpener> {
  /// Opens the link to a TV that sends, naming this device to it. It is the seam
  /// a test overrides, since opening a link connects a socket.
  ReceivingLinkOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receivingLinkOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receivingLinkOpenerHash();

  @$internal
  @override
  $ProviderElement<ReceivingLinkOpener> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceivingLinkOpener create(Ref ref) {
    return receivingLinkOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceivingLinkOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceivingLinkOpener>(value),
    );
  }
}

String _$receivingLinkOpenerHash() =>
    r'171639e9de03a673bc9a2c8b33936ef73de66ee9';
