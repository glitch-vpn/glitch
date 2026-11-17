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

String _$autoLeftOutHash() => r'99e9770508d93b78706e500d2ca629483d487af6';

/// What a group's Auto leaves out, once that Auto is the choice: the pool of a
/// group that spans providers is narrowed to one engine as Auto across all is,
/// and a provider's own is not, so it leaves nothing out.

@ProviderFor(groupAutoLeftOut)
final groupAutoLeftOutProvider = GroupAutoLeftOutFamily._();

/// What a group's Auto leaves out, once that Auto is the choice: the pool of a
/// group that spans providers is narrowed to one engine as Auto across all is,
/// and a provider's own is not, so it leaves nothing out.

final class GroupAutoLeftOutProvider
    extends $FunctionalProvider<LeftOutServers, LeftOutServers, LeftOutServers>
    with $Provider<LeftOutServers> {
  /// What a group's Auto leaves out, once that Auto is the choice: the pool of a
  /// group that spans providers is narrowed to one engine as Auto across all is,
  /// and a provider's own is not, so it leaves nothing out.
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

String _$groupAutoLeftOutHash() => r'3a0f30c0072d3315ecc73852d71681033bb9d587';

/// What a group's Auto leaves out, once that Auto is the choice: the pool of a
/// group that spans providers is narrowed to one engine as Auto across all is,
/// and a provider's own is not, so it leaves nothing out.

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

  /// What a group's Auto leaves out, once that Auto is the choice: the pool of a
  /// group that spans providers is narrowed to one engine as Auto across all is,
  /// and a provider's own is not, so it leaves nothing out.

  GroupAutoLeftOutProvider call(GroupKey group) =>
      GroupAutoLeftOutProvider._(argument: group, from: this);

  @override
  String toString() => r'groupAutoLeftOutProvider';
}
