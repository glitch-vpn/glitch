// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_centre.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The provider the centre is filtered to, null for All providers. Each opening
/// starts from All, so a forgotten filter does not hide what is new.

@ProviderFor(NoticeFilter)
final noticeFilterProvider = NoticeFilterProvider._();

/// The provider the centre is filtered to, null for All providers. Each opening
/// starts from All, so a forgotten filter does not hide what is new.
final class NoticeFilterProvider extends $NotifierProvider<NoticeFilter, int?> {
  /// The provider the centre is filtered to, null for All providers. Each opening
  /// starts from All, so a forgotten filter does not hide what is new.
  NoticeFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeFilterHash();

  @$internal
  @override
  NoticeFilter create() => NoticeFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$noticeFilterHash() => r'3cc5d3eaee8307a822e8cb787797d0c85d341efe';

/// The provider the centre is filtered to, null for All providers. Each opening
/// starts from All, so a forgotten filter does not hide what is new.

abstract class _$NoticeFilter extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The providers with notices to filter by, by name.

@ProviderFor(noticeProviderChoices)
final noticeProviderChoicesProvider = NoticeProviderChoicesProvider._();

/// The providers with notices to filter by, by name.

final class NoticeProviderChoicesProvider
    extends
        $FunctionalProvider<
          List<NoticeProviderChoice>,
          List<NoticeProviderChoice>,
          List<NoticeProviderChoice>
        >
    with $Provider<List<NoticeProviderChoice>> {
  /// The providers with notices to filter by, by name.
  NoticeProviderChoicesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeProviderChoicesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeProviderChoicesHash();

  @$internal
  @override
  $ProviderElement<List<NoticeProviderChoice>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<NoticeProviderChoice> create(Ref ref) {
    return noticeProviderChoices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<NoticeProviderChoice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<NoticeProviderChoice>>(value),
    );
  }
}

String _$noticeProviderChoicesHash() =>
    r'130a5885980e085427c4f5776f694fae33f904db';

/// The provider the list is filtered to: the chosen one while it still has
/// notices, else All providers, so clearing a provider's last notice never
/// leaves an empty list under a filter that names nobody.

@ProviderFor(activeNoticeFilter)
final activeNoticeFilterProvider = ActiveNoticeFilterProvider._();

/// The provider the list is filtered to: the chosen one while it still has
/// notices, else All providers, so clearing a provider's last notice never
/// leaves an empty list under a filter that names nobody.

final class ActiveNoticeFilterProvider
    extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// The provider the list is filtered to: the chosen one while it still has
  /// notices, else All providers, so clearing a provider's last notice never
  /// leaves an empty list under a filter that names nobody.
  ActiveNoticeFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeNoticeFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeNoticeFilterHash();

  @$internal
  @override
  $ProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int? create(Ref ref) {
    return activeNoticeFilter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$activeNoticeFilterHash() =>
    r'22fe6eb25fc30932dbb8b9ec36c130e20c942e76';

/// What the filter shows: a provider's announcements and the notices about its
/// subscription; the app's version notice only under All providers.

@ProviderFor(shownNotices)
final shownNoticesProvider = ShownNoticesProvider._();

/// What the filter shows: a provider's announcements and the notices about its
/// subscription; the app's version notice only under All providers.

final class ShownNoticesProvider
    extends
        $FunctionalProvider<
          List<NoticeEntry>,
          List<NoticeEntry>,
          List<NoticeEntry>
        >
    with $Provider<List<NoticeEntry>> {
  /// What the filter shows: a provider's announcements and the notices about its
  /// subscription; the app's version notice only under All providers.
  ShownNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shownNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shownNoticesHash();

  @$internal
  @override
  $ProviderElement<List<NoticeEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<NoticeEntry> create(Ref ref) {
    return shownNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<NoticeEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<NoticeEntry>>(value),
    );
  }
}

String _$shownNoticesHash() => r'660225e9dcddaba690d6f0416f117bed8235b7de';

/// The notice the centre goes to, until it has. It is kept while the centre
/// waits for a panel to close, or for its page to be built.

@ProviderFor(RequestedNotice)
final requestedNoticeProvider = RequestedNoticeProvider._();

/// The notice the centre goes to, until it has. It is kept while the centre
/// waits for a panel to close, or for its page to be built.
final class RequestedNoticeProvider
    extends $NotifierProvider<RequestedNotice, int?> {
  /// The notice the centre goes to, until it has. It is kept while the centre
  /// waits for a panel to close, or for its page to be built.
  RequestedNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'requestedNoticeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$requestedNoticeHash();

  @$internal
  @override
  RequestedNotice create() => RequestedNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$requestedNoticeHash() => r'ca5d3c07c03d1424804b0a3a736fc22c63b0d2f0';

/// The notice the centre goes to, until it has. It is kept while the centre
/// waits for a panel to close, or for its page to be built.

abstract class _$RequestedNotice extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The notices the open centre has shown, which are read once it closes.

@ProviderFor(NoticesSeen)
final noticesSeenProvider = NoticesSeenProvider._();

/// The notices the open centre has shown, which are read once it closes.
final class NoticesSeenProvider
    extends $NotifierProvider<NoticesSeen, Set<int>> {
  /// The notices the open centre has shown, which are read once it closes.
  NoticesSeenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesSeenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesSeenHash();

  @$internal
  @override
  NoticesSeen create() => NoticesSeen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }
}

String _$noticesSeenHash() => r'4f14036d964b3bdb20cd32d6b49228b72d33fdb9';

/// The notices the open centre has shown, which are read once it closes.

abstract class _$NoticesSeen extends $Notifier<Set<int>> {
  Set<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<int>, Set<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<int>, Set<int>>,
              Set<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the centre is open, so the bell that opened it closes it.

@ProviderFor(NoticeCentreOpen)
final noticeCentreOpenProvider = NoticeCentreOpenProvider._();

/// Whether the centre is open, so the bell that opened it closes it.
final class NoticeCentreOpenProvider
    extends $NotifierProvider<NoticeCentreOpen, bool> {
  /// Whether the centre is open, so the bell that opened it closes it.
  NoticeCentreOpenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeCentreOpenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeCentreOpenHash();

  @$internal
  @override
  NoticeCentreOpen create() => NoticeCentreOpen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$noticeCentreOpenHash() => r'15c94cac2f28789aa8dd49101414f15b873b4374';

/// Whether the centre is open, so the bell that opened it closes it.

abstract class _$NoticeCentreOpen extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(tvNoticeHistoryPresence)
final tvNoticeHistoryPresenceProvider = TvNoticeHistoryPresenceProvider._();

final class TvNoticeHistoryPresenceProvider
    extends
        $FunctionalProvider<
          TvNoticeHistoryPresence,
          TvNoticeHistoryPresence,
          TvNoticeHistoryPresence
        >
    with $Provider<TvNoticeHistoryPresence> {
  TvNoticeHistoryPresenceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tvNoticeHistoryPresenceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tvNoticeHistoryPresenceHash();

  @$internal
  @override
  $ProviderElement<TvNoticeHistoryPresence> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TvNoticeHistoryPresence create(Ref ref) {
    return tvNoticeHistoryPresence(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TvNoticeHistoryPresence value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TvNoticeHistoryPresence>(value),
    );
  }
}

String _$tvNoticeHistoryPresenceHash() =>
    r'57453b122caaafb2beae852e05154e5d1b4a1c67';
