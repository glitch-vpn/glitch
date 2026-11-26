// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's clock: the one place the wall clock is read. Whatever counts a
/// time reads this, directly or through [currentMoment], and a test overrides
/// this provider alone.

@ProviderFor(clock)
final clockProvider = ClockProvider._();

/// The app's clock: the one place the wall clock is read. Whatever counts a
/// time reads this, directly or through [currentMoment], and a test overrides
/// this provider alone.

final class ClockProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// The app's clock: the one place the wall clock is read. Whatever counts a
  /// time reads this, directly or through [currentMoment], and a test overrides
  /// this provider alone.
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$clockHash() => r'3f65ad34ac6fcd532de9004042bdf2ed2bd85b13';

/// The moment the widgets count their times from, read from [clock] when they
/// are built.

@ProviderFor(currentMoment)
final currentMomentProvider = CurrentMomentProvider._();

/// The moment the widgets count their times from, read from [clock] when they
/// are built.

final class CurrentMomentProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The moment the widgets count their times from, read from [clock] when they
  /// are built.
  CurrentMomentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMomentProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMomentHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return currentMoment(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$currentMomentHash() => r'c0bbfa2e873340c853c89ce7d0aa300ed214c93c';
