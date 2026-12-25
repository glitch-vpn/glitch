// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vpn_consent_question.dart';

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
    r'69e27a03a65024e21eca8020c92b1cfce4f907e4';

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
