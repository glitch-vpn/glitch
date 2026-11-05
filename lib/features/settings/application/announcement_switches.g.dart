// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_switches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A switch for each provider with a subscription. My own servers hold none,
/// so with no subscription there is nothing to list and no section.

@ProviderFor(announcementSwitches)
final announcementSwitchesProvider = AnnouncementSwitchesProvider._();

/// A switch for each provider with a subscription. My own servers hold none,
/// so with no subscription there is nothing to list and no section.

final class AnnouncementSwitchesProvider
    extends
        $FunctionalProvider<
          List<AnnouncementSwitch>,
          List<AnnouncementSwitch>,
          List<AnnouncementSwitch>
        >
    with $Provider<List<AnnouncementSwitch>> {
  /// A switch for each provider with a subscription. My own servers hold none,
  /// so with no subscription there is nothing to list and no section.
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
