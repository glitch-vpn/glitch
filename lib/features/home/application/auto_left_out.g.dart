// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_left_out.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(autoLeftOut)
final autoLeftOutProvider = AutoLeftOutProvider._();

final class AutoLeftOutProvider
    extends $FunctionalProvider<LeftOutServers, LeftOutServers, LeftOutServers>
    with $Provider<LeftOutServers> {
  AutoLeftOutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoLeftOutProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoLeftOutHash();

  @$internal
  @override
  $ProviderElement<LeftOutServers> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LeftOutServers create(Ref ref) {
    return autoLeftOut(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LeftOutServers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LeftOutServers>(value),
    );
  }
}

String _$autoLeftOutHash() => r'33f4d4f59ecfb90760d8b9ad08657c13706bc9fd';

/// What a group's Auto leaves out, for a group whose pool spans providers and
/// is narrowed to one engine as Auto across all is; empty for any other.

@ProviderFor(groupAutoLeftOut)
final groupAutoLeftOutProvider = GroupAutoLeftOutFamily._();

/// What a group's Auto leaves out, for a group whose pool spans providers and
/// is narrowed to one engine as Auto across all is; empty for any other.

final class GroupAutoLeftOutProvider
    extends $FunctionalProvider<LeftOutServers, LeftOutServers, LeftOutServers>
    with $Provider<LeftOutServers> {
  /// What a group's Auto leaves out, for a group whose pool spans providers and
  /// is narrowed to one engine as Auto across all is; empty for any other.
  GroupAutoLeftOutProvider._({
    required GroupAutoLeftOutFamily super.from,
    required GroupKey super.argument,
  }) : super(
         retry: null,
         name: r'groupAutoLeftOutProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupAutoLeftOutHash();

  @override
  String toString() {
    return r'groupAutoLeftOutProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<LeftOutServers> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LeftOutServers create(Ref ref) {
    final argument = this.argument as GroupKey;
    return groupAutoLeftOut(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LeftOutServers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LeftOutServers>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GroupAutoLeftOutProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupAutoLeftOutHash() => r'd8915b26139c91c3bfaac5e18675975edf8c4e84';

/// What a group's Auto leaves out, for a group whose pool spans providers and
/// is narrowed to one engine as Auto across all is; empty for any other.

final class GroupAutoLeftOutFamily extends $Family
    with $FunctionalFamilyOverride<LeftOutServers, GroupKey> {
  GroupAutoLeftOutFamily._()
    : super(
        retry: null,
        name: r'groupAutoLeftOutProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What a group's Auto leaves out, for a group whose pool spans providers and
  /// is narrowed to one engine as Auto across all is; empty for any other.

  GroupAutoLeftOutProvider call(GroupKey group) =>
      GroupAutoLeftOutProvider._(argument: group, from: this);

  @override
  String toString() => r'groupAutoLeftOutProvider';
}
