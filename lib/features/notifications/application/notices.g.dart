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

/// What the centre lists before the filter: every notice not dismissed, newest
/// first.

@ProviderFor(notices)
final noticesProvider = NoticesProvider._();

/// What the centre lists before the filter: every notice not dismissed, newest
/// first.

final class NoticesProvider
    extends
        $FunctionalProvider<
          List<NoticeEntry>,
          List<NoticeEntry>,
          List<NoticeEntry>
        >
    with $Provider<List<NoticeEntry>> {
  /// What the centre lists before the filter: every notice not dismissed, newest
  /// first.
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
  $ProviderElement<List<NoticeEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<NoticeEntry> create(Ref ref) {
    return notices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<NoticeEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<NoticeEntry>>(value),
    );
  }
}

String _$noticesHash() => r'd6d472039f795ab91ef49c40d36e2e4858655954';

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

/// The moment the centre's dates and ages are counted from. The centre holds it
/// while it is open and drops it on closing, so each opening reads the clock
/// afresh.

@ProviderFor(noticeMoment)
final noticeMomentProvider = NoticeMomentProvider._();

/// The moment the centre's dates and ages are counted from. The centre holds it
/// while it is open and drops it on closing, so each opening reads the clock
/// afresh.

final class NoticeMomentProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The moment the centre's dates and ages are counted from. The centre holds it
  /// while it is open and drops it on closing, so each opening reads the clock
  /// afresh.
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

String _$noticeMomentHash() => r'a48d30d0dda5335a3a1ae1be6851e2f79d08b0eb';
