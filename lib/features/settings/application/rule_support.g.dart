// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_support.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether each rule would take effect on the engine the settings ask for, as
/// the service that assembles a session answers it: the screen marks a row from
/// this and never decides support itself. A rule of a group that is not in
/// force is judged as well, so switching the group on shows no surprise.

@ProviderFor(ruleSupport)
final ruleSupportProvider = RuleSupportProvider._();

/// Whether each rule would take effect on the engine the settings ask for, as
/// the service that assembles a session answers it: the screen marks a row from
/// this and never decides support itself. A rule of a group that is not in
/// force is judged as well, so switching the group on shows no surprise.

final class RuleSupportProvider
    extends
        $FunctionalProvider<
          Map<int, RuleSupportState>,
          Map<int, RuleSupportState>,
          Map<int, RuleSupportState>
        >
    with $Provider<Map<int, RuleSupportState>> {
  /// Whether each rule would take effect on the engine the settings ask for, as
  /// the service that assembles a session answers it: the screen marks a row from
  /// this and never decides support itself. A rule of a group that is not in
  /// force is judged as well, so switching the group on shows no surprise.
  RuleSupportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ruleSupportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ruleSupportHash();

  @$internal
  @override
  $ProviderElement<Map<int, RuleSupportState>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<int, RuleSupportState> create(Ref ref) {
    return ruleSupport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<int, RuleSupportState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<int, RuleSupportState>>(value),
    );
  }
}

String _$ruleSupportHash() => r'c733c3d04a738ccf7462e0cbd1e234783c1a59bd';
