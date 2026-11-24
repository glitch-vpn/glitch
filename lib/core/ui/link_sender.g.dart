// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_sender.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(linkSenderOpener)
final linkSenderOpenerProvider = LinkSenderOpenerProvider._();

final class LinkSenderOpenerProvider
    extends
        $FunctionalProvider<
          LinkSenderOpener,
          LinkSenderOpener,
          LinkSenderOpener
        >
    with $Provider<LinkSenderOpener> {
  LinkSenderOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkSenderOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkSenderOpenerHash();

  @$internal
  @override
  $ProviderElement<LinkSenderOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LinkSenderOpener create(Ref ref) {
    return linkSenderOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LinkSenderOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LinkSenderOpener>(value),
    );
  }
}

String _$linkSenderOpenerHash() => r'641dc98bd80545ebbea5ed782c19b2ad73c26ca4';
