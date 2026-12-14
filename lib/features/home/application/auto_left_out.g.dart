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

String _$groupAutoLeftOutHash() => r'476cffee5802d7d15bcf5e4bce4cac9acbc4cf1f';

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

@ProviderFor(leftOutServerIds)
final leftOutServerIdsProvider = LeftOutServerIdsFamily._();

final class LeftOutServerIdsProvider
    extends $FunctionalProvider<Set<int>, Set<int>, Set<int>>
    with $Provider<Set<int>> {
  LeftOutServerIdsProvider._({
    required LeftOutServerIdsFamily super.from,
    required ServerSelection super.argument,
  }) : super(
         retry: null,
         name: r'leftOutServerIdsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$leftOutServerIdsHash();

  @override
  String toString() {
    return r'leftOutServerIdsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<int> create(Ref ref) {
    final argument = this.argument as ServerSelection;
    return leftOutServerIds(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LeftOutServerIdsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$leftOutServerIdsHash() => r'96cfdab32ad792eb3c0da789725b16ee307e2ff6';

final class LeftOutServerIdsFamily extends $Family
    with $FunctionalFamilyOverride<Set<int>, ServerSelection> {
  LeftOutServerIdsFamily._()
    : super(
        retry: null,
        name: r'leftOutServerIdsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LeftOutServerIdsProvider call(ServerSelection selection) =>
      LeftOutServerIdsProvider._(argument: selection, from: this);

  @override
  String toString() => r'leftOutServerIdsProvider';
}
