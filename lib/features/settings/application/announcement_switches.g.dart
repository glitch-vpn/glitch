// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_switches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A switch for each provider with a subscription. My own servers hold none,
/// so with no subscription there is nothing to list and Notifications has no
/// Announcements row.

@ProviderFor(announcementSwitches)
final announcementSwitchesProvider = AnnouncementSwitchesProvider._();

/// A switch for each provider with a subscription. My own servers hold none,
/// so with no subscription there is nothing to list and Notifications has no
/// Announcements row.

final class AnnouncementSwitchesProvider
    extends
        $FunctionalProvider<
          List<AnnouncementSwitch>,
          List<AnnouncementSwitch>,
          List<AnnouncementSwitch>
        >
    with $Provider<List<AnnouncementSwitch>> {
  /// A switch for each provider with a subscription. My own servers hold none,
  /// so with no subscription there is nothing to list and Notifications has no
  /// Announcements row.
  AnnouncementSwitchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'announcementSwitchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$announcementSwitchesHash();

  @$internal
  @override
  $ProviderElement<List<AnnouncementSwitch>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<AnnouncementSwitch> create(Ref ref) {
    return announcementSwitches(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<AnnouncementSwitch> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<AnnouncementSwitch>>(value),
    );
  }
}

String _$announcementSwitchesHash() =>
    r'8916013b4c75d6ace40c2255e98c56a40f6fc549';

@ProviderFor(announcementsSummary)
final announcementsSummaryProvider = AnnouncementsSummaryProvider._();

final class AnnouncementsSummaryProvider
    extends
        $FunctionalProvider<
          AnnouncementsSummary,
          AnnouncementsSummary,
          AnnouncementsSummary
        >
    with $Provider<AnnouncementsSummary> {
  AnnouncementsSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'announcementsSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$announcementsSummaryHash();

  @$internal
  @override
  $ProviderElement<AnnouncementsSummary> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AnnouncementsSummary create(Ref ref) {
    return announcementsSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnnouncementsSummary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnnouncementsSummary>(value),
    );
  }
}

String _$announcementsSummaryHash() =>
    r'72cdfe3e8cb575956f72235931a004aeb1813201';
