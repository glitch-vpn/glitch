// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcements.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the centre lists: the announcements of the providers the user has not
/// switched off and whose card they have not removed, newest first.

@ProviderFor(announcements)
final announcementsProvider = AnnouncementsProvider._();

/// What the centre lists: the announcements of the providers the user has not
/// switched off and whose card they have not removed, newest first.

final class AnnouncementsProvider
    extends
        $FunctionalProvider<
          List<Announcement>,
          List<Announcement>,
          List<Announcement>
        >
    with $Provider<List<Announcement>> {
  /// What the centre lists: the announcements of the providers the user has not
  /// switched off and whose card they have not removed, newest first.
  AnnouncementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'announcementsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$announcementsHash();

  @$internal
  @override
  $ProviderElement<List<Announcement>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<Announcement> create(Ref ref) {
    return announcements(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Announcement> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Announcement>>(value),
    );
  }
}

String _$announcementsHash() => r'eb78578a3c2af2c37faa32e5ce6e4e47188a055c';

/// Whether the header's bell carries its dot: a listed announcement not read.

@ProviderFor(hasUnreadAnnouncement)
final hasUnreadAnnouncementProvider = HasUnreadAnnouncementProvider._();

/// Whether the header's bell carries its dot: a listed announcement not read.

final class HasUnreadAnnouncementProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the header's bell carries its dot: a listed announcement not read.
  HasUnreadAnnouncementProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasUnreadAnnouncementProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasUnreadAnnouncementHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasUnreadAnnouncement(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasUnreadAnnouncementHash() =>
    r'9f15b584160dcfd2834d407c3ded1385ba6964b5';

/// The moment the cards' times are counted from. The widgets read no clock, and
/// a test overrides this one.

@ProviderFor(announcementMoment)
final announcementMomentProvider = AnnouncementMomentProvider._();

/// The moment the cards' times are counted from. The widgets read no clock, and
/// a test overrides this one.

final class AnnouncementMomentProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The moment the cards' times are counted from. The widgets read no clock, and
  /// a test overrides this one.
  AnnouncementMomentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'announcementMomentProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$announcementMomentHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return announcementMoment(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$announcementMomentHash() =>
    r'f4a41c80b0014c9aa5a47ed43671f75717e36239';
