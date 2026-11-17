// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_settings_section.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The sections that have something to show: Announcements has a row for each
/// provider with a subscription and no section without one (K30).

@ProviderFor(tvSettingsSections)
final tvSettingsSectionsProvider = TvSettingsSectionsProvider._();

/// The sections that have something to show: Announcements has a row for each
/// provider with a subscription and no section without one (K30).

final class TvSettingsSectionsProvider
    extends
        $FunctionalProvider<
          List<TvSettingsSection>,
          List<TvSettingsSection>,
          List<TvSettingsSection>
        >
    with $Provider<List<TvSettingsSection>> {
  /// The sections that have something to show: Announcements has a row for each
  /// provider with a subscription and no section without one (K30).
  TvSettingsSectionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tvSettingsSectionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tvSettingsSectionsHash();

  @$internal
  @override
  $ProviderElement<List<TvSettingsSection>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TvSettingsSection> create(Ref ref) {
    return tvSettingsSections(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TvSettingsSection> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TvSettingsSection>>(value),
    );
  }
}

String _$tvSettingsSectionsHash() =>
    r'434af93564507637118c3245fd8d0f1eb7ba2f83';

/// The section whose rows the main column shows: the one the D-pad stands on in
/// the lead, or the one it last stood on.

@ProviderFor(ShownTvSettingsSection)
final shownTvSettingsSectionProvider = ShownTvSettingsSectionProvider._();

/// The section whose rows the main column shows: the one the D-pad stands on in
/// the lead, or the one it last stood on.
final class ShownTvSettingsSectionProvider
    extends $NotifierProvider<ShownTvSettingsSection, TvSettingsSection> {
  /// The section whose rows the main column shows: the one the D-pad stands on in
  /// the lead, or the one it last stood on.
  ShownTvSettingsSectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shownTvSettingsSectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shownTvSettingsSectionHash();

  @$internal
  @override
  ShownTvSettingsSection create() => ShownTvSettingsSection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TvSettingsSection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TvSettingsSection>(value),
    );
  }
}

String _$shownTvSettingsSectionHash() =>
    r'5a4c9e7695dd424348716a7119b8cd444feca4ae';

/// The section whose rows the main column shows: the one the D-pad stands on in
/// the lead, or the one it last stood on.

abstract class _$ShownTvSettingsSection extends $Notifier<TvSettingsSection> {
  TvSettingsSection build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TvSettingsSection, TvSettingsSection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TvSettingsSection, TvSettingsSection>,
              TvSettingsSection,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
