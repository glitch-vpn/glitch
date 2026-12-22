// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permission_schedule.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The VPN consent's question, one at a time. Holds whether it has stood in
/// this process.

@ProviderFor(VpnConsentQuestion)
final vpnConsentQuestionProvider = VpnConsentQuestionProvider._();

/// The VPN consent's question, one at a time. Holds whether it has stood in
/// this process.
final class VpnConsentQuestionProvider
    extends $NotifierProvider<VpnConsentQuestion, bool> {
  /// The VPN consent's question, one at a time. Holds whether it has stood in
  /// this process.
  VpnConsentQuestionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vpnConsentQuestionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vpnConsentQuestionHash();

  @$internal
  @override
  VpnConsentQuestion create() => VpnConsentQuestion();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$vpnConsentQuestionHash() =>
    r'bf10b6a231f51323f4b63add74b7a1d3905961a0';

/// The VPN consent's question, one at a time. Holds whether it has stood in
/// this process.

abstract class _$VpnConsentQuestion extends $Notifier<bool> {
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

/// Which rationale the first Connected of this process shows, and what the
/// answer writes. Holds that this process has asked, so the second ask waits
/// for a later session.

@ProviderFor(NotificationRationaleAsk)
final notificationRationaleAskProvider = NotificationRationaleAskProvider._();

/// Which rationale the first Connected of this process shows, and what the
/// answer writes. Holds that this process has asked, so the second ask waits
/// for a later session.
final class NotificationRationaleAskProvider
    extends $NotifierProvider<NotificationRationaleAsk, bool> {
  /// Which rationale the first Connected of this process shows, and what the
  /// answer writes. Holds that this process has asked, so the second ask waits
  /// for a later session.
  NotificationRationaleAskProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationRationaleAskProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationRationaleAskHash();

  @$internal
  @override
  NotificationRationaleAsk create() => NotificationRationaleAsk();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$notificationRationaleAskHash() =>
    r'4a692231aaa09c594daa5826f9c9a9fcf84d17e4';

/// Which rationale the first Connected of this process shows, and what the
/// answer writes. Holds that this process has asked, so the second ask waits
/// for a later session.

abstract class _$NotificationRationaleAsk extends $Notifier<bool> {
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
