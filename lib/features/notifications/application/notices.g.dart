// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notices the repository lists: every one not dismissed, newest first.

@ProviderFor(noticeItems)
final noticeItemsProvider = NoticeItemsProvider._();

/// The notices the repository lists: every one not dismissed, newest first.

final class NoticeItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NoticeItem>>,
          List<NoticeItem>,
          Stream<List<NoticeItem>>
        >
    with $FutureModifier<List<NoticeItem>>, $StreamProvider<List<NoticeItem>> {
  /// The notices the repository lists: every one not dismissed, newest first.
  NoticeItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeItemsHash();

  @$internal
  @override
  $StreamProviderElement<List<NoticeItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<NoticeItem>> create(Ref ref) {
    return noticeItems(ref);
  }
}

String _$noticeItemsHash() => r'b8f1661a2476f7f9ea853f8f774ae6ab2964936c';

/// What the centre lists: the announcements among the notices, with the links
/// each provider's subscription lets open. The other kinds have no card yet.

@ProviderFor(notices)
final noticesProvider = NoticesProvider._();

/// What the centre lists: the announcements among the notices, with the links
/// each provider's subscription lets open. The other kinds have no card yet.

final class NoticesProvider
    extends
        $FunctionalProvider<
          List<Announcement>,
          List<Announcement>,
          List<Announcement>
        >
    with $Provider<List<Announcement>> {
  /// What the centre lists: the announcements among the notices, with the links
  /// each provider's subscription lets open. The other kinds have no card yet.
  NoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesHash();

  @$internal
  @override
  $ProviderElement<List<Announcement>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<Announcement> create(Ref ref) {
    return notices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Announcement> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Announcement>>(value),
    );
  }
}

String _$noticesHash() => r'a28b17f6e6849e14855544dfc7733914a85ec2d5';

/// Whether the header's bell carries its dot: a listed notice not read.

@ProviderFor(hasUnreadNotice)
final hasUnreadNoticeProvider = HasUnreadNoticeProvider._();

/// Whether the header's bell carries its dot: a listed notice not read.

final class HasUnreadNoticeProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the header's bell carries its dot: a listed notice not read.
  HasUnreadNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasUnreadNoticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasUnreadNoticeHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasUnreadNotice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasUnreadNoticeHash() => r'2158605ceea6668e51f4e7706fadaed6449dfbb2';

/// The moment the cards' times are counted from.

@ProviderFor(noticeMoment)
final noticeMomentProvider = NoticeMomentProvider._();

/// The moment the cards' times are counted from.

final class NoticeMomentProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The moment the cards' times are counted from.
  NoticeMomentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeMomentProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeMomentHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return noticeMoment(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$noticeMomentHash() => r'1e1b3bccaf499717b2ff9c2f8c84975a5cbab5c4';
