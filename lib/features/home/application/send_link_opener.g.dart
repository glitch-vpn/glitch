// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_link_opener.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sendLinkOpener)
final sendLinkOpenerProvider = SendLinkOpenerProvider._();

final class SendLinkOpenerProvider
    extends $FunctionalProvider<SendLinkOpener, SendLinkOpener, SendLinkOpener>
    with $Provider<SendLinkOpener> {
  SendLinkOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sendLinkOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sendLinkOpenerHash();

  @$internal
  @override
  $ProviderElement<SendLinkOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SendLinkOpener create(Ref ref) {
    return sendLinkOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SendLinkOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SendLinkOpener>(value),
    );
  }
}

String _$sendLinkOpenerHash() => r'f71759bac26ee6c2e3b0aa3aa290264c310be67f';
