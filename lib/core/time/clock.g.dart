// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's clock: the one place the wall clock is read. Whatever counts a
/// time reads this, directly or through [CurrentMoment], and a test overrides
/// this provider alone.

@ProviderFor(clock)
final clockProvider = ClockProvider._();

/// The app's clock: the one place the wall clock is read. Whatever counts a
/// time reads this, directly or through [CurrentMoment], and a test overrides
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
  /// time reads this, directly or through [CurrentMoment], and a test overrides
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

/// The moment the widgets count their times from, read from [clock] afresh every
/// minute: a day turns, an hour comes, and the device's clock or its time zone
/// changes with no timer set for any of them. A tree nobody sees pauses its
/// widgets' reads, and the timer stops with them; seen again after a minute or
/// more, it reads at once.
///
/// A widget reads it through [watchDated]: a new moment then reaches only those
/// whose words it changes. It is set, not computed anew, since a provider that
/// computes itself anew asks for a frame whatever comes of it.

@ProviderFor(CurrentMoment)
final currentMomentProvider = CurrentMomentProvider._();

/// The moment the widgets count their times from, read from [clock] afresh every
/// minute: a day turns, an hour comes, and the device's clock or its time zone
/// changes with no timer set for any of them. A tree nobody sees pauses its
/// widgets' reads, and the timer stops with them; seen again after a minute or
/// more, it reads at once.
///
/// A widget reads it through [watchDated]: a new moment then reaches only those
/// whose words it changes. It is set, not computed anew, since a provider that
/// computes itself anew asks for a frame whatever comes of it.
final class CurrentMomentProvider
    extends $NotifierProvider<CurrentMoment, DateTime> {
  /// The moment the widgets count their times from, read from [clock] afresh every
  /// minute: a day turns, an hour comes, and the device's clock or its time zone
  /// changes with no timer set for any of them. A tree nobody sees pauses its
  /// widgets' reads, and the timer stops with them; seen again after a minute or
  /// more, it reads at once.
  ///
  /// A widget reads it through [watchDated]: a new moment then reaches only those
  /// whose words it changes. It is set, not computed anew, since a provider that
  /// computes itself anew asks for a frame whatever comes of it.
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
  CurrentMoment create() => CurrentMoment();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$currentMomentHash() => r'0508bcbf21e4eabee1338b28f227f3aeadc06df1';

/// The moment the widgets count their times from, read from [clock] afresh every
/// minute: a day turns, an hour comes, and the device's clock or its time zone
/// changes with no timer set for any of them. A tree nobody sees pauses its
/// widgets' reads, and the timer stops with them; seen again after a minute or
/// more, it reads at once.
///
/// A widget reads it through [watchDated]: a new moment then reaches only those
/// whose words it changes. It is set, not computed anew, since a provider that
/// computes itself anew asks for a frame whatever comes of it.

abstract class _$CurrentMoment extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
