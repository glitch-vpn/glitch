// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_section.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The sections that have something to show, in the order the lead lists them:
/// Announcements has a row for each provider with a subscription and no section
/// without one (K30).

@ProviderFor(settingsSections)
final settingsSectionsProvider = SettingsSectionsProvider._();

/// The sections that have something to show, in the order the lead lists them:
/// Announcements has a row for each provider with a subscription and no section
/// without one (K30).

final class SettingsSectionsProvider
    extends
        $FunctionalProvider<
          List<SettingsSection>,
          List<SettingsSection>,
          List<SettingsSection>
        >
    with $Provider<List<SettingsSection>> {
  /// The sections that have something to show, in the order the lead lists them:
  /// Announcements has a row for each provider with a subscription and no section
  /// without one (K30).
  SettingsSectionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsSectionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsSectionsHash();

  @$internal
  @override
  $ProviderElement<List<SettingsSection>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SettingsSection> create(Ref ref) {
    return settingsSections(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SettingsSection> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SettingsSection>>(value),
    );
  }
}

String _$settingsSectionsHash() => r'e03931a2edf755214efda5837f604ab26c196391';

/// The section asked for: the one the D-pad stands on in the lead, the one a tap
/// chose, or the one last shown. It stays while Settings is out of the tree, so
/// a window that turns from the tablet's layout to the phone's and back, or
/// leaves Settings for Home, finds the section open.

@ProviderFor(RequestedSettingsSection)
final requestedSettingsSectionProvider = RequestedSettingsSectionProvider._();

/// The section asked for: the one the D-pad stands on in the lead, the one a tap
/// chose, or the one last shown. It stays while Settings is out of the tree, so
/// a window that turns from the tablet's layout to the phone's and back, or
/// leaves Settings for Home, finds the section open.
final class RequestedSettingsSectionProvider
    extends $NotifierProvider<RequestedSettingsSection, SettingsSection> {
  /// The section asked for: the one the D-pad stands on in the lead, the one a tap
  /// chose, or the one last shown. It stays while Settings is out of the tree, so
  /// a window that turns from the tablet's layout to the phone's and back, or
  /// leaves Settings for Home, finds the section open.
  RequestedSettingsSectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'requestedSettingsSectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$requestedSettingsSectionHash();

  @$internal
  @override
  RequestedSettingsSection create() => RequestedSettingsSection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsSection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsSection>(value),
    );
  }
}

String _$requestedSettingsSectionHash() =>
    r'0fbea5383d09517660b0f23f82d1652eccd45fca';

/// The section asked for: the one the D-pad stands on in the lead, the one a tap
/// chose, or the one last shown. It stays while Settings is out of the tree, so
/// a window that turns from the tablet's layout to the phone's and back, or
/// leaves Settings for Home, finds the section open.

abstract class _$RequestedSettingsSection extends $Notifier<SettingsSection> {
  SettingsSection build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SettingsSection, SettingsSection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SettingsSection, SettingsSection>,
              SettingsSection,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The section the main column draws: the one asked for while it is listed, the
/// first otherwise.

@ProviderFor(shownSettingsSection)
final shownSettingsSectionProvider = ShownSettingsSectionProvider._();

/// The section the main column draws: the one asked for while it is listed, the
/// first otherwise.

final class ShownSettingsSectionProvider
    extends
        $FunctionalProvider<SettingsSection, SettingsSection, SettingsSection>
    with $Provider<SettingsSection> {
  /// The section the main column draws: the one asked for while it is listed, the
  /// first otherwise.
  ShownSettingsSectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shownSettingsSectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shownSettingsSectionHash();

  @$internal
  @override
  $ProviderElement<SettingsSection> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SettingsSection create(Ref ref) {
    return shownSettingsSection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsSection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsSection>(value),
    );
  }
}

String _$shownSettingsSectionHash() =>
    r'fcd40903a386445158351aae29a88bbd3977452e';
