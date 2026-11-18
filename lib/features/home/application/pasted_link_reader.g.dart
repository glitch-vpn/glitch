// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pasted_link_reader.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What reads the text put in the add stepper's field. The real one works on a
/// worker isolate, which a widget test's clock never completes, so a test
/// overrides it with one that answers at once.

@ProviderFor(pastedLinkReader)
final pastedLinkReaderProvider = PastedLinkReaderProvider._();

/// What reads the text put in the add stepper's field. The real one works on a
/// worker isolate, which a widget test's clock never completes, so a test
/// overrides it with one that answers at once.

final class PastedLinkReaderProvider
    extends
        $FunctionalProvider<
          PastedLinkReader,
          PastedLinkReader,
          PastedLinkReader
        >
    with $Provider<PastedLinkReader> {
  /// What reads the text put in the add stepper's field. The real one works on a
  /// worker isolate, which a widget test's clock never completes, so a test
  /// overrides it with one that answers at once.
  PastedLinkReaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pastedLinkReaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pastedLinkReaderHash();

  @$internal
  @override
  $ProviderElement<PastedLinkReader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PastedLinkReader create(Ref ref) {
    return pastedLinkReader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PastedLinkReader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PastedLinkReader>(value),
    );
  }
}

String _$pastedLinkReaderHash() => r'f41ca27ee68b032b3265c3a792fef7577f4da52f';
