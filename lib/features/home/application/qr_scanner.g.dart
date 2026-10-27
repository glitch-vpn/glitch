// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_scanner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(qrScanner)
final qrScannerProvider = QrScannerProvider._();

final class QrScannerProvider
    extends $FunctionalProvider<QrScanner, QrScanner, QrScanner>
    with $Provider<QrScanner> {
  QrScannerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'qrScannerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$qrScannerHash();

  @$internal
  @override
  $ProviderElement<QrScanner> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  QrScanner create(Ref ref) {
    return qrScanner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QrScanner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QrScanner>(value),
    );
  }
}

String _$qrScannerHash() => r'f9ce80b952df9f3c1aea539f2d610ce8a6875507';
