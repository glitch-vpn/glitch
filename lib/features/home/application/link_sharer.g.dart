// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_sharer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(linkSharer)
final linkSharerProvider = LinkSharerProvider._();

final class LinkSharerProvider
    extends $FunctionalProvider<LinkSharer, LinkSharer, LinkSharer>
    with $Provider<LinkSharer> {
  LinkSharerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkSharerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkSharerHash();

  @$internal
  @override
  $ProviderElement<LinkSharer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LinkSharer create(Ref ref) {
    return linkSharer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LinkSharer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LinkSharer>(value),
    );
  }
}

String _$linkSharerHash() => r'91ccca05613a2c8beecd30e98eb506b6454d69ad';
