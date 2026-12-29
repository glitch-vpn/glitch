// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProvidersTable extends Providers
    with TableInfo<$ProvidersTable, ConfigProvider> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProvidersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProviderKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProviderKind>($ProvidersTable.$converterkind);
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletableMeta = const VerificationMeta(
    'deletable',
  );
  @override
  late final GeneratedColumn<bool> deletable = GeneratedColumn<bool>(
    'deletable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deletable" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foldedMeta = const VerificationMeta('folded');
  @override
  late final GeneratedColumn<bool> folded = GeneratedColumn<bool>(
    'folded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("folded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    pinned,
    sortIndex,
    updatedAt,
    deletable,
    lastUsedAt,
    fingerprint,
    folded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'providers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfigProvider> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deletable')) {
      context.handle(
        _deletableMeta,
        deletable.isAcceptableOrUnknown(data['deletable']!, _deletableMeta),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    if (data.containsKey('folded')) {
      context.handle(
        _foldedMeta,
        folded.isAcceptableOrUnknown(data['folded']!, _foldedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConfigProvider map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfigProvider(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      kind: $ProvidersTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      pinned:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}pinned'],
          )!,
      sortIndex:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sort_index'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      deletable:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}deletable'],
          )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      ),
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      ),
      folded:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}folded'],
          )!,
    );
  }

  @override
  $ProvidersTable createAlias(String alias) {
    return $ProvidersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProviderKind, String, String> $converterkind =
      const EnumNameConverter<ProviderKind>(ProviderKind.values);
}

class ConfigProvider extends DataClass implements Insertable<ConfigProvider> {
  final int id;
  final String name;
  final ProviderKind kind;
  final bool pinned;
  final int sortIndex;
  final DateTime? updatedAt;
  final bool deletable;

  /// Null until the user first picks from this group.
  final DateTime? lastUsedAt;

  /// A uTLS fingerprint passed to the engine for this provider's servers. Null
  /// passes none, so the link's own stands. It is stored as given: the engine
  /// that carries the group decides at connect whether it lists the name.
  final String? fingerprint;

  /// The user folded this group in the advanced servers table. It lives on the
  /// group's row, so deleting the group drops it.
  final bool folded;
  const ConfigProvider({
    required this.id,
    required this.name,
    required this.kind,
    required this.pinned,
    required this.sortIndex,
    this.updatedAt,
    required this.deletable,
    this.lastUsedAt,
    this.fingerprint,
    required this.folded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $ProvidersTable.$converterkind.toSql(kind),
      );
    }
    map['pinned'] = Variable<bool>(pinned);
    map['sort_index'] = Variable<int>(sortIndex);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['deletable'] = Variable<bool>(deletable);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    if (!nullToAbsent || fingerprint != null) {
      map['fingerprint'] = Variable<String>(fingerprint);
    }
    map['folded'] = Variable<bool>(folded);
    return map;
  }

  ProvidersCompanion toCompanion(bool nullToAbsent) {
    return ProvidersCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      pinned: Value(pinned),
      sortIndex: Value(sortIndex),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
      deletable: Value(deletable),
      lastUsedAt:
          lastUsedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(lastUsedAt),
      fingerprint:
          fingerprint == null && nullToAbsent
              ? const Value.absent()
              : Value(fingerprint),
      folded: Value(folded),
    );
  }

  factory ConfigProvider.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfigProvider(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $ProvidersTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      pinned: serializer.fromJson<bool>(json['pinned']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      deletable: serializer.fromJson<bool>(json['deletable']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
      fingerprint: serializer.fromJson<String?>(json['fingerprint']),
      folded: serializer.fromJson<bool>(json['folded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $ProvidersTable.$converterkind.toJson(kind),
      ),
      'pinned': serializer.toJson<bool>(pinned),
      'sortIndex': serializer.toJson<int>(sortIndex),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'deletable': serializer.toJson<bool>(deletable),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
      'fingerprint': serializer.toJson<String?>(fingerprint),
      'folded': serializer.toJson<bool>(folded),
    };
  }

  ConfigProvider copyWith({
    int? id,
    String? name,
    ProviderKind? kind,
    bool? pinned,
    int? sortIndex,
    Value<DateTime?> updatedAt = const Value.absent(),
    bool? deletable,
    Value<DateTime?> lastUsedAt = const Value.absent(),
    Value<String?> fingerprint = const Value.absent(),
    bool? folded,
  }) => ConfigProvider(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    pinned: pinned ?? this.pinned,
    sortIndex: sortIndex ?? this.sortIndex,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    deletable: deletable ?? this.deletable,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    fingerprint: fingerprint.present ? fingerprint.value : this.fingerprint,
    folded: folded ?? this.folded,
  );
  ConfigProvider copyWithCompanion(ProvidersCompanion data) {
    return ConfigProvider(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletable: data.deletable.present ? data.deletable.value : this.deletable,
      lastUsedAt:
          data.lastUsedAt.present ? data.lastUsedAt.value : this.lastUsedAt,
      fingerprint:
          data.fingerprint.present ? data.fingerprint.value : this.fingerprint,
      folded: data.folded.present ? data.folded.value : this.folded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfigProvider(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('pinned: $pinned, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletable: $deletable, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('folded: $folded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    pinned,
    sortIndex,
    updatedAt,
    deletable,
    lastUsedAt,
    fingerprint,
    folded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfigProvider &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.pinned == this.pinned &&
          other.sortIndex == this.sortIndex &&
          other.updatedAt == this.updatedAt &&
          other.deletable == this.deletable &&
          other.lastUsedAt == this.lastUsedAt &&
          other.fingerprint == this.fingerprint &&
          other.folded == this.folded);
}

class ProvidersCompanion extends UpdateCompanion<ConfigProvider> {
  final Value<int> id;
  final Value<String> name;
  final Value<ProviderKind> kind;
  final Value<bool> pinned;
  final Value<int> sortIndex;
  final Value<DateTime?> updatedAt;
  final Value<bool> deletable;
  final Value<DateTime?> lastUsedAt;
  final Value<String?> fingerprint;
  final Value<bool> folded;
  const ProvidersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.pinned = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletable = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.folded = const Value.absent(),
  });
  ProvidersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required ProviderKind kind,
    this.pinned = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletable = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.folded = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind);
  static Insertable<ConfigProvider> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<bool>? pinned,
    Expression<int>? sortIndex,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deletable,
    Expression<DateTime>? lastUsedAt,
    Expression<String>? fingerprint,
    Expression<bool>? folded,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (pinned != null) 'pinned': pinned,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletable != null) 'deletable': deletable,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (folded != null) 'folded': folded,
    });
  }

  ProvidersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<ProviderKind>? kind,
    Value<bool>? pinned,
    Value<int>? sortIndex,
    Value<DateTime?>? updatedAt,
    Value<bool>? deletable,
    Value<DateTime?>? lastUsedAt,
    Value<String?>? fingerprint,
    Value<bool>? folded,
  }) {
    return ProvidersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      pinned: pinned ?? this.pinned,
      sortIndex: sortIndex ?? this.sortIndex,
      updatedAt: updatedAt ?? this.updatedAt,
      deletable: deletable ?? this.deletable,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      fingerprint: fingerprint ?? this.fingerprint,
      folded: folded ?? this.folded,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ProvidersTable.$converterkind.toSql(kind.value),
      );
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletable.present) {
      map['deletable'] = Variable<bool>(deletable.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (folded.present) {
      map['folded'] = Variable<bool>(folded.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProvidersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('pinned: $pinned, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletable: $deletable, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('folded: $folded')
          ..write(')'))
        .toString();
  }
}

class $ServersTable extends Servers with TableInfo<$ServersTable, SavedServer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<int> providerId = GeneratedColumn<int>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _rawLinkMeta = const VerificationMeta(
    'rawLink',
  );
  @override
  late final GeneratedColumn<String> rawLink = GeneratedColumn<String>(
    'raw_link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ServerProtocol, String> protocol =
      GeneratedColumn<String>(
        'protocol',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ServerProtocol>($ServersTable.$converterprotocol);
  static const VerificationMeta _transportMeta = const VerificationMeta(
    'transport',
  );
  @override
  late final GeneratedColumn<String> transport = GeneratedColumn<String>(
    'transport',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPingMsMeta = const VerificationMeta(
    'lastPingMs',
  );
  @override
  late final GeneratedColumn<int> lastPingMs = GeneratedColumn<int>(
    'last_ping_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPingAtMeta = const VerificationMeta(
    'lastPingAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPingAt = GeneratedColumn<DateTime>(
    'last_ping_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aliveMeta = const VerificationMeta('alive');
  @override
  late final GeneratedColumn<bool> alive = GeneratedColumn<bool>(
    'alive',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alive" IN (0, 1))',
    ),
  );
  static const VerificationMeta _pendingRemovalMeta = const VerificationMeta(
    'pendingRemoval',
  );
  @override
  late final GeneratedColumn<bool> pendingRemoval = GeneratedColumn<bool>(
    'pending_removal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_removal" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _favouriteMeta = const VerificationMeta(
    'favourite',
  );
  @override
  late final GeneratedColumn<bool> favourite = GeneratedColumn<bool>(
    'favourite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favourite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    providerId,
    rawLink,
    protocol,
    transport,
    name,
    host,
    port,
    countryCode,
    sortIndex,
    addedAt,
    lastPingMs,
    lastPingAt,
    alive,
    pendingRemoval,
    favourite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedServer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('raw_link')) {
      context.handle(
        _rawLinkMeta,
        rawLink.isAcceptableOrUnknown(data['raw_link']!, _rawLinkMeta),
      );
    } else if (isInserting) {
      context.missing(_rawLinkMeta);
    }
    if (data.containsKey('transport')) {
      context.handle(
        _transportMeta,
        transport.isAcceptableOrUnknown(data['transport']!, _transportMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    } else if (isInserting) {
      context.missing(_portMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('last_ping_ms')) {
      context.handle(
        _lastPingMsMeta,
        lastPingMs.isAcceptableOrUnknown(
          data['last_ping_ms']!,
          _lastPingMsMeta,
        ),
      );
    }
    if (data.containsKey('last_ping_at')) {
      context.handle(
        _lastPingAtMeta,
        lastPingAt.isAcceptableOrUnknown(
          data['last_ping_at']!,
          _lastPingAtMeta,
        ),
      );
    }
    if (data.containsKey('alive')) {
      context.handle(
        _aliveMeta,
        alive.isAcceptableOrUnknown(data['alive']!, _aliveMeta),
      );
    }
    if (data.containsKey('pending_removal')) {
      context.handle(
        _pendingRemovalMeta,
        pendingRemoval.isAcceptableOrUnknown(
          data['pending_removal']!,
          _pendingRemovalMeta,
        ),
      );
    }
    if (data.containsKey('favourite')) {
      context.handle(
        _favouriteMeta,
        favourite.isAcceptableOrUnknown(data['favourite']!, _favouriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedServer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedServer(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      providerId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}provider_id'],
          )!,
      rawLink:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}raw_link'],
          )!,
      protocol: $ServersTable.$converterprotocol.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}protocol'],
        )!,
      ),
      transport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport'],
      ),
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      host:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}host'],
          )!,
      port:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}port'],
          )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      ),
      sortIndex:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sort_index'],
          )!,
      addedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}added_at'],
          )!,
      lastPingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_ping_ms'],
      ),
      lastPingAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_ping_at'],
      ),
      alive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alive'],
      ),
      pendingRemoval:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}pending_removal'],
          )!,
      favourite:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}favourite'],
          )!,
    );
  }

  @override
  $ServersTable createAlias(String alias) {
    return $ServersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ServerProtocol, String, String> $converterprotocol =
      const EnumNameConverter<ServerProtocol>(ServerProtocol.values);
}

class SavedServer extends DataClass implements Insertable<SavedServer> {
  final int id;
  final int providerId;
  final String rawLink;
  final ServerProtocol protocol;
  final String? transport;
  final String name;
  final String host;
  final int port;
  final String? countryCode;
  final int sortIndex;
  final DateTime addedAt;
  final int? lastPingMs;
  final DateTime? lastPingAt;
  final bool? alive;

  /// A refresh that no longer lists the server cannot delete it while the
  /// tunnel is running on it, so the row is marked instead and swept once the
  /// session ends.
  final bool pendingRemoval;

  /// The user marked the server. A refresh that keeps the row keeps the mark
  /// and one that deletes the row takes it along, which is the identity the
  /// selection and the rules follow.
  final bool favourite;
  const SavedServer({
    required this.id,
    required this.providerId,
    required this.rawLink,
    required this.protocol,
    this.transport,
    required this.name,
    required this.host,
    required this.port,
    this.countryCode,
    required this.sortIndex,
    required this.addedAt,
    this.lastPingMs,
    this.lastPingAt,
    this.alive,
    required this.pendingRemoval,
    required this.favourite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['provider_id'] = Variable<int>(providerId);
    map['raw_link'] = Variable<String>(rawLink);
    {
      map['protocol'] = Variable<String>(
        $ServersTable.$converterprotocol.toSql(protocol),
      );
    }
    if (!nullToAbsent || transport != null) {
      map['transport'] = Variable<String>(transport);
    }
    map['name'] = Variable<String>(name);
    map['host'] = Variable<String>(host);
    map['port'] = Variable<int>(port);
    if (!nullToAbsent || countryCode != null) {
      map['country_code'] = Variable<String>(countryCode);
    }
    map['sort_index'] = Variable<int>(sortIndex);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || lastPingMs != null) {
      map['last_ping_ms'] = Variable<int>(lastPingMs);
    }
    if (!nullToAbsent || lastPingAt != null) {
      map['last_ping_at'] = Variable<DateTime>(lastPingAt);
    }
    if (!nullToAbsent || alive != null) {
      map['alive'] = Variable<bool>(alive);
    }
    map['pending_removal'] = Variable<bool>(pendingRemoval);
    map['favourite'] = Variable<bool>(favourite);
    return map;
  }

  ServersCompanion toCompanion(bool nullToAbsent) {
    return ServersCompanion(
      id: Value(id),
      providerId: Value(providerId),
      rawLink: Value(rawLink),
      protocol: Value(protocol),
      transport:
          transport == null && nullToAbsent
              ? const Value.absent()
              : Value(transport),
      name: Value(name),
      host: Value(host),
      port: Value(port),
      countryCode:
          countryCode == null && nullToAbsent
              ? const Value.absent()
              : Value(countryCode),
      sortIndex: Value(sortIndex),
      addedAt: Value(addedAt),
      lastPingMs:
          lastPingMs == null && nullToAbsent
              ? const Value.absent()
              : Value(lastPingMs),
      lastPingAt:
          lastPingAt == null && nullToAbsent
              ? const Value.absent()
              : Value(lastPingAt),
      alive:
          alive == null && nullToAbsent ? const Value.absent() : Value(alive),
      pendingRemoval: Value(pendingRemoval),
      favourite: Value(favourite),
    );
  }

  factory SavedServer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedServer(
      id: serializer.fromJson<int>(json['id']),
      providerId: serializer.fromJson<int>(json['providerId']),
      rawLink: serializer.fromJson<String>(json['rawLink']),
      protocol: $ServersTable.$converterprotocol.fromJson(
        serializer.fromJson<String>(json['protocol']),
      ),
      transport: serializer.fromJson<String?>(json['transport']),
      name: serializer.fromJson<String>(json['name']),
      host: serializer.fromJson<String>(json['host']),
      port: serializer.fromJson<int>(json['port']),
      countryCode: serializer.fromJson<String?>(json['countryCode']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastPingMs: serializer.fromJson<int?>(json['lastPingMs']),
      lastPingAt: serializer.fromJson<DateTime?>(json['lastPingAt']),
      alive: serializer.fromJson<bool?>(json['alive']),
      pendingRemoval: serializer.fromJson<bool>(json['pendingRemoval']),
      favourite: serializer.fromJson<bool>(json['favourite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'providerId': serializer.toJson<int>(providerId),
      'rawLink': serializer.toJson<String>(rawLink),
      'protocol': serializer.toJson<String>(
        $ServersTable.$converterprotocol.toJson(protocol),
      ),
      'transport': serializer.toJson<String?>(transport),
      'name': serializer.toJson<String>(name),
      'host': serializer.toJson<String>(host),
      'port': serializer.toJson<int>(port),
      'countryCode': serializer.toJson<String?>(countryCode),
      'sortIndex': serializer.toJson<int>(sortIndex),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastPingMs': serializer.toJson<int?>(lastPingMs),
      'lastPingAt': serializer.toJson<DateTime?>(lastPingAt),
      'alive': serializer.toJson<bool?>(alive),
      'pendingRemoval': serializer.toJson<bool>(pendingRemoval),
      'favourite': serializer.toJson<bool>(favourite),
    };
  }

  SavedServer copyWith({
    int? id,
    int? providerId,
    String? rawLink,
    ServerProtocol? protocol,
    Value<String?> transport = const Value.absent(),
    String? name,
    String? host,
    int? port,
    Value<String?> countryCode = const Value.absent(),
    int? sortIndex,
    DateTime? addedAt,
    Value<int?> lastPingMs = const Value.absent(),
    Value<DateTime?> lastPingAt = const Value.absent(),
    Value<bool?> alive = const Value.absent(),
    bool? pendingRemoval,
    bool? favourite,
  }) => SavedServer(
    id: id ?? this.id,
    providerId: providerId ?? this.providerId,
    rawLink: rawLink ?? this.rawLink,
    protocol: protocol ?? this.protocol,
    transport: transport.present ? transport.value : this.transport,
    name: name ?? this.name,
    host: host ?? this.host,
    port: port ?? this.port,
    countryCode: countryCode.present ? countryCode.value : this.countryCode,
    sortIndex: sortIndex ?? this.sortIndex,
    addedAt: addedAt ?? this.addedAt,
    lastPingMs: lastPingMs.present ? lastPingMs.value : this.lastPingMs,
    lastPingAt: lastPingAt.present ? lastPingAt.value : this.lastPingAt,
    alive: alive.present ? alive.value : this.alive,
    pendingRemoval: pendingRemoval ?? this.pendingRemoval,
    favourite: favourite ?? this.favourite,
  );
  SavedServer copyWithCompanion(ServersCompanion data) {
    return SavedServer(
      id: data.id.present ? data.id.value : this.id,
      providerId:
          data.providerId.present ? data.providerId.value : this.providerId,
      rawLink: data.rawLink.present ? data.rawLink.value : this.rawLink,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      transport: data.transport.present ? data.transport.value : this.transport,
      name: data.name.present ? data.name.value : this.name,
      host: data.host.present ? data.host.value : this.host,
      port: data.port.present ? data.port.value : this.port,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastPingMs:
          data.lastPingMs.present ? data.lastPingMs.value : this.lastPingMs,
      lastPingAt:
          data.lastPingAt.present ? data.lastPingAt.value : this.lastPingAt,
      alive: data.alive.present ? data.alive.value : this.alive,
      pendingRemoval:
          data.pendingRemoval.present
              ? data.pendingRemoval.value
              : this.pendingRemoval,
      favourite: data.favourite.present ? data.favourite.value : this.favourite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedServer(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('rawLink: $rawLink, ')
          ..write('protocol: $protocol, ')
          ..write('transport: $transport, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('countryCode: $countryCode, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastPingMs: $lastPingMs, ')
          ..write('lastPingAt: $lastPingAt, ')
          ..write('alive: $alive, ')
          ..write('pendingRemoval: $pendingRemoval, ')
          ..write('favourite: $favourite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    providerId,
    rawLink,
    protocol,
    transport,
    name,
    host,
    port,
    countryCode,
    sortIndex,
    addedAt,
    lastPingMs,
    lastPingAt,
    alive,
    pendingRemoval,
    favourite,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedServer &&
          other.id == this.id &&
          other.providerId == this.providerId &&
          other.rawLink == this.rawLink &&
          other.protocol == this.protocol &&
          other.transport == this.transport &&
          other.name == this.name &&
          other.host == this.host &&
          other.port == this.port &&
          other.countryCode == this.countryCode &&
          other.sortIndex == this.sortIndex &&
          other.addedAt == this.addedAt &&
          other.lastPingMs == this.lastPingMs &&
          other.lastPingAt == this.lastPingAt &&
          other.alive == this.alive &&
          other.pendingRemoval == this.pendingRemoval &&
          other.favourite == this.favourite);
}

class ServersCompanion extends UpdateCompanion<SavedServer> {
  final Value<int> id;
  final Value<int> providerId;
  final Value<String> rawLink;
  final Value<ServerProtocol> protocol;
  final Value<String?> transport;
  final Value<String> name;
  final Value<String> host;
  final Value<int> port;
  final Value<String?> countryCode;
  final Value<int> sortIndex;
  final Value<DateTime> addedAt;
  final Value<int?> lastPingMs;
  final Value<DateTime?> lastPingAt;
  final Value<bool?> alive;
  final Value<bool> pendingRemoval;
  final Value<bool> favourite;
  const ServersCompanion({
    this.id = const Value.absent(),
    this.providerId = const Value.absent(),
    this.rawLink = const Value.absent(),
    this.protocol = const Value.absent(),
    this.transport = const Value.absent(),
    this.name = const Value.absent(),
    this.host = const Value.absent(),
    this.port = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastPingMs = const Value.absent(),
    this.lastPingAt = const Value.absent(),
    this.alive = const Value.absent(),
    this.pendingRemoval = const Value.absent(),
    this.favourite = const Value.absent(),
  });
  ServersCompanion.insert({
    this.id = const Value.absent(),
    required int providerId,
    required String rawLink,
    required ServerProtocol protocol,
    this.transport = const Value.absent(),
    required String name,
    required String host,
    required int port,
    this.countryCode = const Value.absent(),
    this.sortIndex = const Value.absent(),
    required DateTime addedAt,
    this.lastPingMs = const Value.absent(),
    this.lastPingAt = const Value.absent(),
    this.alive = const Value.absent(),
    this.pendingRemoval = const Value.absent(),
    this.favourite = const Value.absent(),
  }) : providerId = Value(providerId),
       rawLink = Value(rawLink),
       protocol = Value(protocol),
       name = Value(name),
       host = Value(host),
       port = Value(port),
       addedAt = Value(addedAt);
  static Insertable<SavedServer> custom({
    Expression<int>? id,
    Expression<int>? providerId,
    Expression<String>? rawLink,
    Expression<String>? protocol,
    Expression<String>? transport,
    Expression<String>? name,
    Expression<String>? host,
    Expression<int>? port,
    Expression<String>? countryCode,
    Expression<int>? sortIndex,
    Expression<DateTime>? addedAt,
    Expression<int>? lastPingMs,
    Expression<DateTime>? lastPingAt,
    Expression<bool>? alive,
    Expression<bool>? pendingRemoval,
    Expression<bool>? favourite,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (rawLink != null) 'raw_link': rawLink,
      if (protocol != null) 'protocol': protocol,
      if (transport != null) 'transport': transport,
      if (name != null) 'name': name,
      if (host != null) 'host': host,
      if (port != null) 'port': port,
      if (countryCode != null) 'country_code': countryCode,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (addedAt != null) 'added_at': addedAt,
      if (lastPingMs != null) 'last_ping_ms': lastPingMs,
      if (lastPingAt != null) 'last_ping_at': lastPingAt,
      if (alive != null) 'alive': alive,
      if (pendingRemoval != null) 'pending_removal': pendingRemoval,
      if (favourite != null) 'favourite': favourite,
    });
  }

  ServersCompanion copyWith({
    Value<int>? id,
    Value<int>? providerId,
    Value<String>? rawLink,
    Value<ServerProtocol>? protocol,
    Value<String?>? transport,
    Value<String>? name,
    Value<String>? host,
    Value<int>? port,
    Value<String?>? countryCode,
    Value<int>? sortIndex,
    Value<DateTime>? addedAt,
    Value<int?>? lastPingMs,
    Value<DateTime?>? lastPingAt,
    Value<bool?>? alive,
    Value<bool>? pendingRemoval,
    Value<bool>? favourite,
  }) {
    return ServersCompanion(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      rawLink: rawLink ?? this.rawLink,
      protocol: protocol ?? this.protocol,
      transport: transport ?? this.transport,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      countryCode: countryCode ?? this.countryCode,
      sortIndex: sortIndex ?? this.sortIndex,
      addedAt: addedAt ?? this.addedAt,
      lastPingMs: lastPingMs ?? this.lastPingMs,
      lastPingAt: lastPingAt ?? this.lastPingAt,
      alive: alive ?? this.alive,
      pendingRemoval: pendingRemoval ?? this.pendingRemoval,
      favourite: favourite ?? this.favourite,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<int>(providerId.value);
    }
    if (rawLink.present) {
      map['raw_link'] = Variable<String>(rawLink.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(
        $ServersTable.$converterprotocol.toSql(protocol.value),
      );
    }
    if (transport.present) {
      map['transport'] = Variable<String>(transport.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (lastPingMs.present) {
      map['last_ping_ms'] = Variable<int>(lastPingMs.value);
    }
    if (lastPingAt.present) {
      map['last_ping_at'] = Variable<DateTime>(lastPingAt.value);
    }
    if (alive.present) {
      map['alive'] = Variable<bool>(alive.value);
    }
    if (pendingRemoval.present) {
      map['pending_removal'] = Variable<bool>(pendingRemoval.value);
    }
    if (favourite.present) {
      map['favourite'] = Variable<bool>(favourite.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServersCompanion(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('rawLink: $rawLink, ')
          ..write('protocol: $protocol, ')
          ..write('transport: $transport, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('countryCode: $countryCode, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastPingMs: $lastPingMs, ')
          ..write('lastPingAt: $lastPingAt, ')
          ..write('alive: $alive, ')
          ..write('pendingRemoval: $pendingRemoval, ')
          ..write('favourite: $favourite')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, Settings> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AppThemeMode, String> themeMode =
      GeneratedColumn<String>(
        'theme_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('dark'),
      ).withConverter<AppThemeMode>($AppSettingsTable.$converterthemeMode);
  @override
  late final GeneratedColumnWithTypeConverter<LightPalette, String>
  lightPalette = GeneratedColumn<String>(
    'light_palette',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('neutral'),
  ).withConverter<LightPalette>($AppSettingsTable.$converterlightPalette);
  static const VerificationMeta _interfaceScaleMeta = const VerificationMeta(
    'interfaceScale',
  );
  @override
  late final GeneratedColumn<double> interfaceScale = GeneratedColumn<double>(
    'interface_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _reduceMotionMeta = const VerificationMeta(
    'reduceMotion',
  );
  @override
  late final GeneratedColumn<bool> reduceMotion = GeneratedColumn<bool>(
    'reduce_motion',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reduce_motion" IN (0, 1))',
    ),
  );
  static const VerificationMeta _localeCodeMeta = const VerificationMeta(
    'localeCode',
  );
  @override
  late final GeneratedColumn<String> localeCode = GeneratedColumn<String>(
    'locale_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<HomeStyle, String> homeStyle =
      GeneratedColumn<String>(
        'home_style',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('button'),
      ).withConverter<HomeStyle>($AppSettingsTable.$converterhomeStyle);
  @override
  late final GeneratedColumnWithTypeConverter<ConnectLookChoice?, String>
  connectLook = GeneratedColumn<String>(
    'connect_look',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ConnectLookChoice?>($AppSettingsTable.$converterconnectLookn);
  @override
  late final GeneratedColumnWithTypeConverter<EngineMode, String> engineMode =
      GeneratedColumn<String>(
        'engine_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('auto'),
      ).withConverter<EngineMode>($AppSettingsTable.$converterengineMode);
  static const VerificationMeta _selectedServerIdMeta = const VerificationMeta(
    'selectedServerId',
  );
  @override
  late final GeneratedColumn<int> selectedServerId = GeneratedColumn<int>(
    'selected_server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _selectedBalancerProviderIdMeta =
      const VerificationMeta('selectedBalancerProviderId');
  @override
  late final GeneratedColumn<int> selectedBalancerProviderId =
      GeneratedColumn<int>(
        'selected_balancer_provider_id',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES providers (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _selectedAllProvidersMeta =
      const VerificationMeta('selectedAllProviders');
  @override
  late final GeneratedColumn<bool> selectedAllProviders = GeneratedColumn<bool>(
    'selected_all_providers',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("selected_all_providers" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _selectedFavouritesMeta =
      const VerificationMeta('selectedFavourites');
  @override
  late final GeneratedColumn<bool> selectedFavourites = GeneratedColumn<bool>(
    'selected_favourites',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("selected_favourites" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _selectedServerFromFavouritesMeta =
      const VerificationMeta('selectedServerFromFavourites');
  @override
  late final GeneratedColumn<bool> selectedServerFromFavourites =
      GeneratedColumn<bool>(
        'selected_server_from_favourites',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("selected_server_from_favourites" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _xrayBalancerStrategyMeta =
      const VerificationMeta('xrayBalancerStrategy');
  @override
  late final GeneratedColumn<String> xrayBalancerStrategy =
      GeneratedColumn<String>(
        'balancer_strategy',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mihomoBalancerStrategyMeta =
      const VerificationMeta('mihomoBalancerStrategy');
  @override
  late final GeneratedColumn<String> mihomoBalancerStrategy =
      GeneratedColumn<String>(
        'mihomo_balancer_strategy',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<CatchAll, String> catchAll =
      GeneratedColumn<String>(
        'catch_all',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('proxyAll'),
      ).withConverter<CatchAll>($AppSettingsTable.$convertercatchAll);
  static const VerificationMeta _shareHwidMeta = const VerificationMeta(
    'shareHwid',
  );
  @override
  late final GeneratedColumn<bool> shareHwid = GeneratedColumn<bool>(
    'share_hwid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("share_hwid" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hwidMeta = const VerificationMeta('hwid');
  @override
  late final GeneratedColumn<String> hwid = GeneratedColumn<String>(
    'hwid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disableIpv6Meta = const VerificationMeta(
    'disableIpv6',
  );
  @override
  late final GeneratedColumn<bool> disableIpv6 = GeneratedColumn<bool>(
    'disable_ipv6',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("disable_ipv6" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _disableUdpMeta = const VerificationMeta(
    'disableUdp',
  );
  @override
  late final GeneratedColumn<bool> disableUdp = GeneratedColumn<bool>(
    'disable_udp',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("disable_udp" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fakeIpMeta = const VerificationMeta('fakeIp');
  @override
  late final GeneratedColumn<bool> fakeIp = GeneratedColumn<bool>(
    'fake_ip',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fake_ip" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  late final GeneratedColumnWithTypeConverter<StandardDns, String> standardDns =
      GeneratedColumn<String>(
        'standard_dns',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('automatic'),
      ).withConverter<StandardDns>($AppSettingsTable.$converterstandardDns);
  static const VerificationMeta _connectedServerIdsMeta =
      const VerificationMeta('connectedServerIds');
  @override
  late final GeneratedColumn<String> connectedServerIds =
      GeneratedColumn<String>(
        'connected_server_ids',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _connectedProxyMeta = const VerificationMeta(
    'connectedProxy',
  );
  @override
  late final GeneratedColumn<String> connectedProxy = GeneratedColumn<String>(
    'connected_proxy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ConnectionMode, String>
  connectionMode = GeneratedColumn<String>(
    'connection_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('vpn'),
  ).withConverter<ConnectionMode>($AppSettingsTable.$converterconnectionMode);
  static const VerificationMeta _proxyPortMeta = const VerificationMeta(
    'proxyPort',
  );
  @override
  late final GeneratedColumn<int> proxyPort = GeneratedColumn<int>(
    'proxy_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10808),
  );
  static const VerificationMeta _proxyAuthMeta = const VerificationMeta(
    'proxyAuth',
  );
  @override
  late final GeneratedColumn<bool> proxyAuth = GeneratedColumn<bool>(
    'proxy_auth',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("proxy_auth" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _proxyLoginMeta = const VerificationMeta(
    'proxyLogin',
  );
  @override
  late final GeneratedColumn<String> proxyLogin = GeneratedColumn<String>(
    'proxy_login',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proxyPasswordMeta = const VerificationMeta(
    'proxyPassword',
  );
  @override
  late final GeneratedColumn<String> proxyPassword = GeneratedColumn<String>(
    'proxy_password',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tlsFingerprintMeta = const VerificationMeta(
    'tlsFingerprint',
  );
  @override
  late final GeneratedColumn<String> tlsFingerprint = GeneratedColumn<String>(
    'tls_fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<UpdateRouteChoice, String>
  updateRoute = GeneratedColumn<String>(
    'update_route',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('directly'),
  ).withConverter<UpdateRouteChoice>($AppSettingsTable.$converterupdateRoute);
  static const VerificationMeta _updateProxyMeta = const VerificationMeta(
    'updateProxy',
  );
  @override
  late final GeneratedColumn<String> updateProxy = GeneratedColumn<String>(
    'update_proxy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updateServerIdMeta = const VerificationMeta(
    'updateServerId',
  );
  @override
  late final GeneratedColumn<int> updateServerId = GeneratedColumn<int>(
    'update_server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _updateBalancerProviderIdMeta =
      const VerificationMeta('updateBalancerProviderId');
  @override
  late final GeneratedColumn<int> updateBalancerProviderId =
      GeneratedColumn<int>(
        'update_balancer_provider_id',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES providers (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _updateAllProvidersMeta =
      const VerificationMeta('updateAllProviders');
  @override
  late final GeneratedColumn<bool> updateAllProviders = GeneratedColumn<bool>(
    'update_all_providers',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("update_all_providers" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updateServerProviderIdMeta =
      const VerificationMeta('updateServerProviderId');
  @override
  late final GeneratedColumn<int> updateServerProviderId = GeneratedColumn<int>(
    'update_server_provider_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _checkAddressesMeta = const VerificationMeta(
    'checkAddresses',
  );
  @override
  late final GeneratedColumn<String> checkAddresses = GeneratedColumn<String>(
    'check_addresses',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _probeAddressMeta = const VerificationMeta(
    'probeAddress',
  );
  @override
  late final GeneratedColumn<String> probeAddress = GeneratedColumn<String>(
    'probe_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backgroundWifiOnlyMeta =
      const VerificationMeta('backgroundWifiOnly');
  @override
  late final GeneratedColumn<bool> backgroundWifiOnly = GeneratedColumn<bool>(
    'background_wifi_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("background_wifi_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _desktopAdvancedMeta = const VerificationMeta(
    'desktopAdvanced',
  );
  @override
  late final GeneratedColumn<bool> desktopAdvanced = GeneratedColumn<bool>(
    'desktop_advanced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("desktop_advanced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serversTableColumnWidthsMeta =
      const VerificationMeta('serversTableColumnWidths');
  @override
  late final GeneratedColumn<String> serversTableColumnWidths =
      GeneratedColumn<String>(
        'servers_table_column_widths',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _inspectorColumnWidthsMeta =
      const VerificationMeta('inspectorColumnWidths');
  @override
  late final GeneratedColumn<String> inspectorColumnWidths =
      GeneratedColumn<String>(
        'inspector_column_widths',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _favouritesFoldedMeta = const VerificationMeta(
    'favouritesFolded',
  );
  @override
  late final GeneratedColumn<bool> favouritesFolded = GeneratedColumn<bool>(
    'favourites_folded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favourites_folded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hotspotEnabledMeta = const VerificationMeta(
    'hotspotEnabled',
  );
  @override
  late final GeneratedColumn<bool> hotspotEnabled = GeneratedColumn<bool>(
    'hotspot_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hotspot_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hotspotBlockWhileVpnOffMeta =
      const VerificationMeta('hotspotBlockWhileVpnOff');
  @override
  late final GeneratedColumn<bool> hotspotBlockWhileVpnOff =
      GeneratedColumn<bool>(
        'hotspot_block_while_vpn_off',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("hotspot_block_while_vpn_off" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _hotspotNameMeta = const VerificationMeta(
    'hotspotName',
  );
  @override
  late final GeneratedColumn<String> hotspotName = GeneratedColumn<String>(
    'hotspot_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hotspotPassphraseMeta = const VerificationMeta(
    'hotspotPassphrase',
  );
  @override
  late final GeneratedColumn<String> hotspotPassphrase =
      GeneratedColumn<String>(
        'hotspot_passphrase',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<HotspotBandChoice, String>
  hotspotBand = GeneratedColumn<String>(
    'hotspot_band',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  ).withConverter<HotspotBandChoice>($AppSettingsTable.$converterhotspotBand);
  static const VerificationMeta _firstRunDoneMeta = const VerificationMeta(
    'firstRunDone',
  );
  @override
  late final GeneratedColumn<bool> firstRunDone = GeneratedColumn<bool>(
    'first_run_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("first_run_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notificationRationaleShownCountMeta =
      const VerificationMeta('notificationRationaleShownCount');
  @override
  late final GeneratedColumn<int> notificationRationaleShownCount =
      GeneratedColumn<int>(
        'notification_rationale_shown_count',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _notificationRationaleDeclinedMeta =
      const VerificationMeta('notificationRationaleDeclined');
  @override
  late final GeneratedColumn<bool> notificationRationaleDeclined =
      GeneratedColumn<bool>(
        'notification_rationale_declined',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notification_rationale_declined" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _appUpdateChecksMeta = const VerificationMeta(
    'appUpdateChecks',
  );
  @override
  late final GeneratedColumn<bool> appUpdateChecks = GeneratedColumn<bool>(
    'app_update_checks',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("app_update_checks" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _testVersionsMeta = const VerificationMeta(
    'testVersions',
  );
  @override
  late final GeneratedColumn<bool> testVersions = GeneratedColumn<bool>(
    'test_versions',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("test_versions" IN (0, 1))',
    ),
  );
  static const VerificationMeta _endingNoticesMeta = const VerificationMeta(
    'endingNotices',
  );
  @override
  late final GeneratedColumn<bool> endingNotices = GeneratedColumn<bool>(
    'ending_notices',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ending_notices" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _announcementsEnabledMeta =
      const VerificationMeta('announcementsEnabled');
  @override
  late final GeneratedColumn<bool> announcementsEnabled = GeneratedColumn<bool>(
    'announcements_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("announcements_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastAppUpdateCheckAtMeta =
      const VerificationMeta('lastAppUpdateCheckAt');
  @override
  late final GeneratedColumn<DateTime> lastAppUpdateCheckAt =
      GeneratedColumn<DateTime>(
        'last_app_update_check_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _appUpdateShownVersionMeta =
      const VerificationMeta('appUpdateShownVersion');
  @override
  late final GeneratedColumn<String> appUpdateShownVersion =
      GeneratedColumn<String>(
        'app_update_shown_version',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startWithSystemMeta = const VerificationMeta(
    'startWithSystem',
  );
  @override
  late final GeneratedColumn<bool> startWithSystem = GeneratedColumn<bool>(
    'start_with_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("start_with_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _connectOnLaunchMeta = const VerificationMeta(
    'connectOnLaunch',
  );
  @override
  late final GeneratedColumn<bool> connectOnLaunch = GeneratedColumn<bool>(
    'connect_on_launch',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("connect_on_launch" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    lightPalette,
    interfaceScale,
    reduceMotion,
    localeCode,
    homeStyle,
    connectLook,
    engineMode,
    selectedServerId,
    selectedBalancerProviderId,
    selectedAllProviders,
    selectedFavourites,
    selectedServerFromFavourites,
    xrayBalancerStrategy,
    mihomoBalancerStrategy,
    catchAll,
    shareHwid,
    hwid,
    disableIpv6,
    disableUdp,
    fakeIp,
    standardDns,
    connectedServerIds,
    connectedProxy,
    connectionMode,
    proxyPort,
    proxyAuth,
    proxyLogin,
    proxyPassword,
    tlsFingerprint,
    updateRoute,
    updateProxy,
    updateServerId,
    updateBalancerProviderId,
    updateAllProviders,
    updateServerProviderId,
    checkAddresses,
    probeAddress,
    backgroundWifiOnly,
    desktopAdvanced,
    serversTableColumnWidths,
    inspectorColumnWidths,
    favouritesFolded,
    hotspotEnabled,
    hotspotBlockWhileVpnOff,
    hotspotName,
    hotspotPassphrase,
    hotspotBand,
    firstRunDone,
    notificationRationaleShownCount,
    notificationRationaleDeclined,
    appUpdateChecks,
    testVersions,
    endingNotices,
    announcementsEnabled,
    lastAppUpdateCheckAt,
    appUpdateShownVersion,
    startWithSystem,
    connectOnLaunch,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Settings> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('interface_scale')) {
      context.handle(
        _interfaceScaleMeta,
        interfaceScale.isAcceptableOrUnknown(
          data['interface_scale']!,
          _interfaceScaleMeta,
        ),
      );
    }
    if (data.containsKey('reduce_motion')) {
      context.handle(
        _reduceMotionMeta,
        reduceMotion.isAcceptableOrUnknown(
          data['reduce_motion']!,
          _reduceMotionMeta,
        ),
      );
    }
    if (data.containsKey('locale_code')) {
      context.handle(
        _localeCodeMeta,
        localeCode.isAcceptableOrUnknown(data['locale_code']!, _localeCodeMeta),
      );
    }
    if (data.containsKey('selected_server_id')) {
      context.handle(
        _selectedServerIdMeta,
        selectedServerId.isAcceptableOrUnknown(
          data['selected_server_id']!,
          _selectedServerIdMeta,
        ),
      );
    }
    if (data.containsKey('selected_balancer_provider_id')) {
      context.handle(
        _selectedBalancerProviderIdMeta,
        selectedBalancerProviderId.isAcceptableOrUnknown(
          data['selected_balancer_provider_id']!,
          _selectedBalancerProviderIdMeta,
        ),
      );
    }
    if (data.containsKey('selected_all_providers')) {
      context.handle(
        _selectedAllProvidersMeta,
        selectedAllProviders.isAcceptableOrUnknown(
          data['selected_all_providers']!,
          _selectedAllProvidersMeta,
        ),
      );
    }
    if (data.containsKey('selected_favourites')) {
      context.handle(
        _selectedFavouritesMeta,
        selectedFavourites.isAcceptableOrUnknown(
          data['selected_favourites']!,
          _selectedFavouritesMeta,
        ),
      );
    }
    if (data.containsKey('selected_server_from_favourites')) {
      context.handle(
        _selectedServerFromFavouritesMeta,
        selectedServerFromFavourites.isAcceptableOrUnknown(
          data['selected_server_from_favourites']!,
          _selectedServerFromFavouritesMeta,
        ),
      );
    }
    if (data.containsKey('balancer_strategy')) {
      context.handle(
        _xrayBalancerStrategyMeta,
        xrayBalancerStrategy.isAcceptableOrUnknown(
          data['balancer_strategy']!,
          _xrayBalancerStrategyMeta,
        ),
      );
    }
    if (data.containsKey('mihomo_balancer_strategy')) {
      context.handle(
        _mihomoBalancerStrategyMeta,
        mihomoBalancerStrategy.isAcceptableOrUnknown(
          data['mihomo_balancer_strategy']!,
          _mihomoBalancerStrategyMeta,
        ),
      );
    }
    if (data.containsKey('share_hwid')) {
      context.handle(
        _shareHwidMeta,
        shareHwid.isAcceptableOrUnknown(data['share_hwid']!, _shareHwidMeta),
      );
    }
    if (data.containsKey('hwid')) {
      context.handle(
        _hwidMeta,
        hwid.isAcceptableOrUnknown(data['hwid']!, _hwidMeta),
      );
    }
    if (data.containsKey('disable_ipv6')) {
      context.handle(
        _disableIpv6Meta,
        disableIpv6.isAcceptableOrUnknown(
          data['disable_ipv6']!,
          _disableIpv6Meta,
        ),
      );
    }
    if (data.containsKey('disable_udp')) {
      context.handle(
        _disableUdpMeta,
        disableUdp.isAcceptableOrUnknown(data['disable_udp']!, _disableUdpMeta),
      );
    }
    if (data.containsKey('fake_ip')) {
      context.handle(
        _fakeIpMeta,
        fakeIp.isAcceptableOrUnknown(data['fake_ip']!, _fakeIpMeta),
      );
    }
    if (data.containsKey('connected_server_ids')) {
      context.handle(
        _connectedServerIdsMeta,
        connectedServerIds.isAcceptableOrUnknown(
          data['connected_server_ids']!,
          _connectedServerIdsMeta,
        ),
      );
    }
    if (data.containsKey('connected_proxy')) {
      context.handle(
        _connectedProxyMeta,
        connectedProxy.isAcceptableOrUnknown(
          data['connected_proxy']!,
          _connectedProxyMeta,
        ),
      );
    }
    if (data.containsKey('proxy_port')) {
      context.handle(
        _proxyPortMeta,
        proxyPort.isAcceptableOrUnknown(data['proxy_port']!, _proxyPortMeta),
      );
    }
    if (data.containsKey('proxy_auth')) {
      context.handle(
        _proxyAuthMeta,
        proxyAuth.isAcceptableOrUnknown(data['proxy_auth']!, _proxyAuthMeta),
      );
    }
    if (data.containsKey('proxy_login')) {
      context.handle(
        _proxyLoginMeta,
        proxyLogin.isAcceptableOrUnknown(data['proxy_login']!, _proxyLoginMeta),
      );
    }
    if (data.containsKey('proxy_password')) {
      context.handle(
        _proxyPasswordMeta,
        proxyPassword.isAcceptableOrUnknown(
          data['proxy_password']!,
          _proxyPasswordMeta,
        ),
      );
    }
    if (data.containsKey('tls_fingerprint')) {
      context.handle(
        _tlsFingerprintMeta,
        tlsFingerprint.isAcceptableOrUnknown(
          data['tls_fingerprint']!,
          _tlsFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('update_proxy')) {
      context.handle(
        _updateProxyMeta,
        updateProxy.isAcceptableOrUnknown(
          data['update_proxy']!,
          _updateProxyMeta,
        ),
      );
    }
    if (data.containsKey('update_server_id')) {
      context.handle(
        _updateServerIdMeta,
        updateServerId.isAcceptableOrUnknown(
          data['update_server_id']!,
          _updateServerIdMeta,
        ),
      );
    }
    if (data.containsKey('update_balancer_provider_id')) {
      context.handle(
        _updateBalancerProviderIdMeta,
        updateBalancerProviderId.isAcceptableOrUnknown(
          data['update_balancer_provider_id']!,
          _updateBalancerProviderIdMeta,
        ),
      );
    }
    if (data.containsKey('update_all_providers')) {
      context.handle(
        _updateAllProvidersMeta,
        updateAllProviders.isAcceptableOrUnknown(
          data['update_all_providers']!,
          _updateAllProvidersMeta,
        ),
      );
    }
    if (data.containsKey('update_server_provider_id')) {
      context.handle(
        _updateServerProviderIdMeta,
        updateServerProviderId.isAcceptableOrUnknown(
          data['update_server_provider_id']!,
          _updateServerProviderIdMeta,
        ),
      );
    }
    if (data.containsKey('check_addresses')) {
      context.handle(
        _checkAddressesMeta,
        checkAddresses.isAcceptableOrUnknown(
          data['check_addresses']!,
          _checkAddressesMeta,
        ),
      );
    }
    if (data.containsKey('probe_address')) {
      context.handle(
        _probeAddressMeta,
        probeAddress.isAcceptableOrUnknown(
          data['probe_address']!,
          _probeAddressMeta,
        ),
      );
    }
    if (data.containsKey('background_wifi_only')) {
      context.handle(
        _backgroundWifiOnlyMeta,
        backgroundWifiOnly.isAcceptableOrUnknown(
          data['background_wifi_only']!,
          _backgroundWifiOnlyMeta,
        ),
      );
    }
    if (data.containsKey('desktop_advanced')) {
      context.handle(
        _desktopAdvancedMeta,
        desktopAdvanced.isAcceptableOrUnknown(
          data['desktop_advanced']!,
          _desktopAdvancedMeta,
        ),
      );
    }
    if (data.containsKey('servers_table_column_widths')) {
      context.handle(
        _serversTableColumnWidthsMeta,
        serversTableColumnWidths.isAcceptableOrUnknown(
          data['servers_table_column_widths']!,
          _serversTableColumnWidthsMeta,
        ),
      );
    }
    if (data.containsKey('inspector_column_widths')) {
      context.handle(
        _inspectorColumnWidthsMeta,
        inspectorColumnWidths.isAcceptableOrUnknown(
          data['inspector_column_widths']!,
          _inspectorColumnWidthsMeta,
        ),
      );
    }
    if (data.containsKey('favourites_folded')) {
      context.handle(
        _favouritesFoldedMeta,
        favouritesFolded.isAcceptableOrUnknown(
          data['favourites_folded']!,
          _favouritesFoldedMeta,
        ),
      );
    }
    if (data.containsKey('hotspot_enabled')) {
      context.handle(
        _hotspotEnabledMeta,
        hotspotEnabled.isAcceptableOrUnknown(
          data['hotspot_enabled']!,
          _hotspotEnabledMeta,
        ),
      );
    }
    if (data.containsKey('hotspot_block_while_vpn_off')) {
      context.handle(
        _hotspotBlockWhileVpnOffMeta,
        hotspotBlockWhileVpnOff.isAcceptableOrUnknown(
          data['hotspot_block_while_vpn_off']!,
          _hotspotBlockWhileVpnOffMeta,
        ),
      );
    }
    if (data.containsKey('hotspot_name')) {
      context.handle(
        _hotspotNameMeta,
        hotspotName.isAcceptableOrUnknown(
          data['hotspot_name']!,
          _hotspotNameMeta,
        ),
      );
    }
    if (data.containsKey('hotspot_passphrase')) {
      context.handle(
        _hotspotPassphraseMeta,
        hotspotPassphrase.isAcceptableOrUnknown(
          data['hotspot_passphrase']!,
          _hotspotPassphraseMeta,
        ),
      );
    }
    if (data.containsKey('first_run_done')) {
      context.handle(
        _firstRunDoneMeta,
        firstRunDone.isAcceptableOrUnknown(
          data['first_run_done']!,
          _firstRunDoneMeta,
        ),
      );
    }
    if (data.containsKey('notification_rationale_shown_count')) {
      context.handle(
        _notificationRationaleShownCountMeta,
        notificationRationaleShownCount.isAcceptableOrUnknown(
          data['notification_rationale_shown_count']!,
          _notificationRationaleShownCountMeta,
        ),
      );
    }
    if (data.containsKey('notification_rationale_declined')) {
      context.handle(
        _notificationRationaleDeclinedMeta,
        notificationRationaleDeclined.isAcceptableOrUnknown(
          data['notification_rationale_declined']!,
          _notificationRationaleDeclinedMeta,
        ),
      );
    }
    if (data.containsKey('app_update_checks')) {
      context.handle(
        _appUpdateChecksMeta,
        appUpdateChecks.isAcceptableOrUnknown(
          data['app_update_checks']!,
          _appUpdateChecksMeta,
        ),
      );
    }
    if (data.containsKey('test_versions')) {
      context.handle(
        _testVersionsMeta,
        testVersions.isAcceptableOrUnknown(
          data['test_versions']!,
          _testVersionsMeta,
        ),
      );
    }
    if (data.containsKey('ending_notices')) {
      context.handle(
        _endingNoticesMeta,
        endingNotices.isAcceptableOrUnknown(
          data['ending_notices']!,
          _endingNoticesMeta,
        ),
      );
    }
    if (data.containsKey('announcements_enabled')) {
      context.handle(
        _announcementsEnabledMeta,
        announcementsEnabled.isAcceptableOrUnknown(
          data['announcements_enabled']!,
          _announcementsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('last_app_update_check_at')) {
      context.handle(
        _lastAppUpdateCheckAtMeta,
        lastAppUpdateCheckAt.isAcceptableOrUnknown(
          data['last_app_update_check_at']!,
          _lastAppUpdateCheckAtMeta,
        ),
      );
    }
    if (data.containsKey('app_update_shown_version')) {
      context.handle(
        _appUpdateShownVersionMeta,
        appUpdateShownVersion.isAcceptableOrUnknown(
          data['app_update_shown_version']!,
          _appUpdateShownVersionMeta,
        ),
      );
    }
    if (data.containsKey('start_with_system')) {
      context.handle(
        _startWithSystemMeta,
        startWithSystem.isAcceptableOrUnknown(
          data['start_with_system']!,
          _startWithSystemMeta,
        ),
      );
    }
    if (data.containsKey('connect_on_launch')) {
      context.handle(
        _connectOnLaunchMeta,
        connectOnLaunch.isAcceptableOrUnknown(
          data['connect_on_launch']!,
          _connectOnLaunchMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Settings map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Settings(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      themeMode: $AppSettingsTable.$converterthemeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme_mode'],
        )!,
      ),
      lightPalette: $AppSettingsTable.$converterlightPalette.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}light_palette'],
        )!,
      ),
      interfaceScale:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}interface_scale'],
          )!,
      reduceMotion: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduce_motion'],
      ),
      localeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale_code'],
      ),
      homeStyle: $AppSettingsTable.$converterhomeStyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}home_style'],
        )!,
      ),
      connectLook: $AppSettingsTable.$converterconnectLookn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}connect_look'],
        ),
      ),
      engineMode: $AppSettingsTable.$converterengineMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}engine_mode'],
        )!,
      ),
      selectedServerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_server_id'],
      ),
      selectedBalancerProviderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_balancer_provider_id'],
      ),
      selectedAllProviders:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}selected_all_providers'],
          )!,
      selectedFavourites:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}selected_favourites'],
          )!,
      selectedServerFromFavourites:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}selected_server_from_favourites'],
          )!,
      xrayBalancerStrategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}balancer_strategy'],
      ),
      mihomoBalancerStrategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mihomo_balancer_strategy'],
      ),
      catchAll: $AppSettingsTable.$convertercatchAll.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}catch_all'],
        )!,
      ),
      shareHwid:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}share_hwid'],
          )!,
      hwid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hwid'],
      ),
      disableIpv6:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}disable_ipv6'],
          )!,
      disableUdp:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}disable_udp'],
          )!,
      fakeIp:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}fake_ip'],
          )!,
      standardDns: $AppSettingsTable.$converterstandardDns.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}standard_dns'],
        )!,
      ),
      connectedServerIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connected_server_ids'],
      ),
      connectedProxy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connected_proxy'],
      ),
      connectionMode: $AppSettingsTable.$converterconnectionMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}connection_mode'],
        )!,
      ),
      proxyPort:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}proxy_port'],
          )!,
      proxyAuth:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}proxy_auth'],
          )!,
      proxyLogin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proxy_login'],
      ),
      proxyPassword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proxy_password'],
      ),
      tlsFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tls_fingerprint'],
      ),
      updateRoute: $AppSettingsTable.$converterupdateRoute.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}update_route'],
        )!,
      ),
      updateProxy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}update_proxy'],
      ),
      updateServerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}update_server_id'],
      ),
      updateBalancerProviderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}update_balancer_provider_id'],
      ),
      updateAllProviders:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}update_all_providers'],
          )!,
      updateServerProviderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}update_server_provider_id'],
      ),
      checkAddresses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_addresses'],
      ),
      probeAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}probe_address'],
      ),
      backgroundWifiOnly:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}background_wifi_only'],
          )!,
      desktopAdvanced:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}desktop_advanced'],
          )!,
      serversTableColumnWidths: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}servers_table_column_widths'],
      ),
      inspectorColumnWidths: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inspector_column_widths'],
      ),
      favouritesFolded:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}favourites_folded'],
          )!,
      hotspotEnabled:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}hotspot_enabled'],
          )!,
      hotspotBlockWhileVpnOff:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}hotspot_block_while_vpn_off'],
          )!,
      hotspotName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hotspot_name'],
      ),
      hotspotPassphrase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hotspot_passphrase'],
      ),
      hotspotBand: $AppSettingsTable.$converterhotspotBand.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}hotspot_band'],
        )!,
      ),
      firstRunDone:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}first_run_done'],
          )!,
      notificationRationaleShownCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}notification_rationale_shown_count'],
          )!,
      notificationRationaleDeclined:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}notification_rationale_declined'],
          )!,
      appUpdateChecks:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}app_update_checks'],
          )!,
      testVersions: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}test_versions'],
      ),
      endingNotices:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}ending_notices'],
          )!,
      announcementsEnabled:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}announcements_enabled'],
          )!,
      lastAppUpdateCheckAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_app_update_check_at'],
      ),
      appUpdateShownVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_update_shown_version'],
      ),
      startWithSystem:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}start_with_system'],
          )!,
      connectOnLaunch:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}connect_on_launch'],
          )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AppThemeMode, String, String> $converterthemeMode =
      const EnumNameConverter<AppThemeMode>(AppThemeMode.values);
  static JsonTypeConverter2<LightPalette, String, String>
  $converterlightPalette = const EnumNameConverter<LightPalette>(
    LightPalette.values,
  );
  static JsonTypeConverter2<HomeStyle, String, String> $converterhomeStyle =
      const EnumNameConverter<HomeStyle>(HomeStyle.values);
  static JsonTypeConverter2<ConnectLookChoice, String, String>
  $converterconnectLook = const EnumNameConverter<ConnectLookChoice>(
    ConnectLookChoice.values,
  );
  static JsonTypeConverter2<ConnectLookChoice?, String?, String?>
  $converterconnectLookn = JsonTypeConverter2.asNullable($converterconnectLook);
  static JsonTypeConverter2<EngineMode, String, String> $converterengineMode =
      const EnumNameConverter<EngineMode>(EngineMode.values);
  static JsonTypeConverter2<CatchAll, String, String> $convertercatchAll =
      const EnumNameConverter<CatchAll>(CatchAll.values);
  static JsonTypeConverter2<StandardDns, String, String> $converterstandardDns =
      const EnumNameConverter<StandardDns>(StandardDns.values);
  static JsonTypeConverter2<ConnectionMode, String, String>
  $converterconnectionMode = const EnumNameConverter<ConnectionMode>(
    ConnectionMode.values,
  );
  static JsonTypeConverter2<UpdateRouteChoice, String, String>
  $converterupdateRoute = const EnumNameConverter<UpdateRouteChoice>(
    UpdateRouteChoice.values,
  );
  static JsonTypeConverter2<HotspotBandChoice, String, String>
  $converterhotspotBand = const EnumNameConverter<HotspotBandChoice>(
    HotspotBandChoice.values,
  );
}

class Settings extends DataClass implements Insertable<Settings> {
  final int id;
  final AppThemeMode themeMode;
  final LightPalette lightPalette;
  final double interfaceScale;

  /// Null until the person touches the toggle; the device's verdict stands then.
  final bool? reduceMotion;
  final String? localeCode;
  final HomeStyle homeStyle;

  /// Null until the person chooses; the platform's default look stands then.
  final ConnectLookChoice? connectLook;
  final EngineMode engineMode;
  final int? selectedServerId;
  final int? selectedBalancerProviderId;

  /// Auto across every provider is a selection of its own that names no row, so
  /// it is a flag rather than a value of either column above, both of which are
  /// foreign keys. At most one of [selectedServerId],
  /// [selectedBalancerProviderId], [selectedFavourites] and this is set.
  final bool selectedAllProviders;

  /// Favourites' Auto names no row either: the group is not a provider. Set
  /// alone among the selection columns, which the selection type holds, since
  /// the table cannot gain a check on an existing database.
  final bool selectedFavourites;

  /// The server in [selectedServerId] was picked from Favourites rather than
  /// from its own provider's group. Meaningful only with a selected server.
  final bool selectedServerFromFavourites;

  /// The balancer strategy of every Auto that runs on xray, across all
  /// providers or inside one; null is the engine's own. Its SQL name is
  /// `balancer_strategy`, as existing databases hold it.
  final String? xrayBalancerStrategy;

  /// The same for an Auto that runs on mihomo; null is the engine's own.
  final String? mihomoBalancerStrategy;
  final CatchAll catchAll;
  final bool shareHwid;

  /// Null means "not minted yet", not "sharing is off" — [shareHwid] is the
  /// switch. The identifier is minted on first use by the settings repository,
  /// because sqlite cannot add a NOT NULL column without a constant default and
  /// a constant would be the same value on every install.
  final String? hwid;
  final bool disableIpv6;
  final bool disableUdp;
  final bool fakeIp;

  /// Standard's choice of resolvers; the groups' own DNS fields are Advanced's.
  final StandardDns standardDns;

  /// The running choice and its ordered server ids as JSON. The core names its
  /// pick by position in that list. Null when there is no recorded session.
  final String? connectedServerIds;

  /// A JSON object of the running session's `SessionProxy`, written and cleared
  /// with [connectedServerIds]. Null for a tunnel and when none is running.
  final String? connectedProxy;

  /// What a connect starts.
  final ConnectionMode connectionMode;

  /// The port the proxy modes listen on, on this device.
  final int proxyPort;

  /// Whether the proxy asks for [proxyLogin] and [proxyPassword]. Proxy's
  /// choice only: System proxy never asks.
  final bool proxyAuth;

  /// Null until the first choice of a proxy mode mints both
  /// (`settings_repository.dart`), since sqlite cannot default a column to a
  /// random value. Stored together or not at all.
  final String? proxyLogin;
  final String? proxyPassword;

  /// The uTLS fingerprint that replaces each server's own at connect; null
  /// leaves them. The name is kept as chosen: which engine lists it is settled
  /// at connect, since the engine itself may only be settled there.
  final String? tlsFingerprint;

  /// How subscriptions and geo files download.
  final UpdateRouteChoice updateRoute;

  /// The proxy address, credentials inside it, that [updateRoute] `proxy` dials.
  final String? updateProxy;

  /// What [updateRoute] `server` goes through, as the three selection columns
  /// above name a selection: one server, one provider's Auto, or Auto across
  /// every provider. All are empty under any other choice.
  final int? updateServerId;
  final int? updateBalancerProviderId;
  final bool updateAllProviders;

  /// The provider of [updateServerId], kept so that a server the store no longer
  /// holds still says whose Auto the choice falls back to. Cleared with the
  /// provider.
  final int? updateServerProviderId;

  /// A JSON list of the addresses a diagnostics run requests through each server
  /// under test (`check_addresses.dart`); null is the defaults, and an empty list
  /// is no checks.
  final String? checkAddresses;

  /// The address the core's liveness probe, a balancer's health check and every
  /// ping request through a server (`check_addresses.dart`); null is the first
  /// of the default check addresses.
  final String? probeAddress;

  /// Whether a download nobody asked for waits for a network with no limit.
  final bool backgroundWifiOnly;

  /// Advanced rather than Standard, on every platform (`routingDepthOf`); the
  /// desktop also draws its Advanced shell by it, and the phone one shell.
  final bool desktopAdvanced;

  /// A JSON object of the widths the user set on the advanced servers table's
  /// columns (`servers_table_column_widths.dart`); null keeps every default.
  final String? serversTableColumnWidths;

  /// The same for the Routing Inspector's table; null keeps every default.
  final String? inspectorColumnWidths;

  /// The fold of the advanced servers table's Favourites, which has no row of
  /// its own as a provider's group does.
  final bool favouritesFolded;

  /// The Windows hotspot's switch in Settings › Connection.
  final bool hotspotEnabled;

  /// Whether the hotspot's devices lose the internet while the VPN is off,
  /// rather than going out directly.
  final bool hotspotBlockWhileVpnOff;

  /// Null until the first switch-on mints a name and a passphrase
  /// (`hotspot_repository.dart`), since sqlite cannot default a column to a
  /// random value.
  final String? hotspotName;
  final String? hotspotPassphrase;
  final HotspotBandChoice hotspotBand;

  /// The first-run stepper was finished or skipped. A database that already
  /// held servers when this column arrived starts true: an existing install
  /// does not see the stepper.
  final bool firstRunDone;

  /// How many times the notifications' rationale was shown: the first
  /// Connected, once more in a later session, then never.
  final int notificationRationaleShownCount;

  /// «Don't ask again» on the notifications' rationale.
  final bool notificationRationaleDeclined;

  /// Settings › Notifications › App updates: the daily check of the release
  /// and its notice, one switch for both.
  final bool appUpdateChecks;

  /// Settings › Notifications › Test versions: whether the check offers
  /// pre-releases. Null follows the version that runs.
  final bool? testVersions;

  /// Read by nothing: the stored choice of the «Subscription ending» switch.
  final bool endingNotices;

  /// Settings › Notifications › Announcements › All providers: off silences every
  /// provider without touching their own switches.
  final bool announcementsEnabled;

  /// When the daily check last reached the release; null before the first.
  final DateTime? lastAppUpdateCheckAt;

  /// The version whose window was shown, so each version opens it once.
  final String? appUpdateShownVersion;

  /// Start automatically: the system's boot and package-replace receivers.
  /// Off until the user turns it on.
  final bool startWithSystem;

  /// Connects when the interface starts, including a boot or a replaced
  /// package.
  final bool connectOnLaunch;
  const Settings({
    required this.id,
    required this.themeMode,
    required this.lightPalette,
    required this.interfaceScale,
    this.reduceMotion,
    this.localeCode,
    required this.homeStyle,
    this.connectLook,
    required this.engineMode,
    this.selectedServerId,
    this.selectedBalancerProviderId,
    required this.selectedAllProviders,
    required this.selectedFavourites,
    required this.selectedServerFromFavourites,
    this.xrayBalancerStrategy,
    this.mihomoBalancerStrategy,
    required this.catchAll,
    required this.shareHwid,
    this.hwid,
    required this.disableIpv6,
    required this.disableUdp,
    required this.fakeIp,
    required this.standardDns,
    this.connectedServerIds,
    this.connectedProxy,
    required this.connectionMode,
    required this.proxyPort,
    required this.proxyAuth,
    this.proxyLogin,
    this.proxyPassword,
    this.tlsFingerprint,
    required this.updateRoute,
    this.updateProxy,
    this.updateServerId,
    this.updateBalancerProviderId,
    required this.updateAllProviders,
    this.updateServerProviderId,
    this.checkAddresses,
    this.probeAddress,
    required this.backgroundWifiOnly,
    required this.desktopAdvanced,
    this.serversTableColumnWidths,
    this.inspectorColumnWidths,
    required this.favouritesFolded,
    required this.hotspotEnabled,
    required this.hotspotBlockWhileVpnOff,
    this.hotspotName,
    this.hotspotPassphrase,
    required this.hotspotBand,
    required this.firstRunDone,
    required this.notificationRationaleShownCount,
    required this.notificationRationaleDeclined,
    required this.appUpdateChecks,
    this.testVersions,
    required this.endingNotices,
    required this.announcementsEnabled,
    this.lastAppUpdateCheckAt,
    this.appUpdateShownVersion,
    required this.startWithSystem,
    required this.connectOnLaunch,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['theme_mode'] = Variable<String>(
        $AppSettingsTable.$converterthemeMode.toSql(themeMode),
      );
    }
    {
      map['light_palette'] = Variable<String>(
        $AppSettingsTable.$converterlightPalette.toSql(lightPalette),
      );
    }
    map['interface_scale'] = Variable<double>(interfaceScale);
    if (!nullToAbsent || reduceMotion != null) {
      map['reduce_motion'] = Variable<bool>(reduceMotion);
    }
    if (!nullToAbsent || localeCode != null) {
      map['locale_code'] = Variable<String>(localeCode);
    }
    {
      map['home_style'] = Variable<String>(
        $AppSettingsTable.$converterhomeStyle.toSql(homeStyle),
      );
    }
    if (!nullToAbsent || connectLook != null) {
      map['connect_look'] = Variable<String>(
        $AppSettingsTable.$converterconnectLookn.toSql(connectLook),
      );
    }
    {
      map['engine_mode'] = Variable<String>(
        $AppSettingsTable.$converterengineMode.toSql(engineMode),
      );
    }
    if (!nullToAbsent || selectedServerId != null) {
      map['selected_server_id'] = Variable<int>(selectedServerId);
    }
    if (!nullToAbsent || selectedBalancerProviderId != null) {
      map['selected_balancer_provider_id'] = Variable<int>(
        selectedBalancerProviderId,
      );
    }
    map['selected_all_providers'] = Variable<bool>(selectedAllProviders);
    map['selected_favourites'] = Variable<bool>(selectedFavourites);
    map['selected_server_from_favourites'] = Variable<bool>(
      selectedServerFromFavourites,
    );
    if (!nullToAbsent || xrayBalancerStrategy != null) {
      map['balancer_strategy'] = Variable<String>(xrayBalancerStrategy);
    }
    if (!nullToAbsent || mihomoBalancerStrategy != null) {
      map['mihomo_balancer_strategy'] = Variable<String>(
        mihomoBalancerStrategy,
      );
    }
    {
      map['catch_all'] = Variable<String>(
        $AppSettingsTable.$convertercatchAll.toSql(catchAll),
      );
    }
    map['share_hwid'] = Variable<bool>(shareHwid);
    if (!nullToAbsent || hwid != null) {
      map['hwid'] = Variable<String>(hwid);
    }
    map['disable_ipv6'] = Variable<bool>(disableIpv6);
    map['disable_udp'] = Variable<bool>(disableUdp);
    map['fake_ip'] = Variable<bool>(fakeIp);
    {
      map['standard_dns'] = Variable<String>(
        $AppSettingsTable.$converterstandardDns.toSql(standardDns),
      );
    }
    if (!nullToAbsent || connectedServerIds != null) {
      map['connected_server_ids'] = Variable<String>(connectedServerIds);
    }
    if (!nullToAbsent || connectedProxy != null) {
      map['connected_proxy'] = Variable<String>(connectedProxy);
    }
    {
      map['connection_mode'] = Variable<String>(
        $AppSettingsTable.$converterconnectionMode.toSql(connectionMode),
      );
    }
    map['proxy_port'] = Variable<int>(proxyPort);
    map['proxy_auth'] = Variable<bool>(proxyAuth);
    if (!nullToAbsent || proxyLogin != null) {
      map['proxy_login'] = Variable<String>(proxyLogin);
    }
    if (!nullToAbsent || proxyPassword != null) {
      map['proxy_password'] = Variable<String>(proxyPassword);
    }
    if (!nullToAbsent || tlsFingerprint != null) {
      map['tls_fingerprint'] = Variable<String>(tlsFingerprint);
    }
    {
      map['update_route'] = Variable<String>(
        $AppSettingsTable.$converterupdateRoute.toSql(updateRoute),
      );
    }
    if (!nullToAbsent || updateProxy != null) {
      map['update_proxy'] = Variable<String>(updateProxy);
    }
    if (!nullToAbsent || updateServerId != null) {
      map['update_server_id'] = Variable<int>(updateServerId);
    }
    if (!nullToAbsent || updateBalancerProviderId != null) {
      map['update_balancer_provider_id'] = Variable<int>(
        updateBalancerProviderId,
      );
    }
    map['update_all_providers'] = Variable<bool>(updateAllProviders);
    if (!nullToAbsent || updateServerProviderId != null) {
      map['update_server_provider_id'] = Variable<int>(updateServerProviderId);
    }
    if (!nullToAbsent || checkAddresses != null) {
      map['check_addresses'] = Variable<String>(checkAddresses);
    }
    if (!nullToAbsent || probeAddress != null) {
      map['probe_address'] = Variable<String>(probeAddress);
    }
    map['background_wifi_only'] = Variable<bool>(backgroundWifiOnly);
    map['desktop_advanced'] = Variable<bool>(desktopAdvanced);
    if (!nullToAbsent || serversTableColumnWidths != null) {
      map['servers_table_column_widths'] = Variable<String>(
        serversTableColumnWidths,
      );
    }
    if (!nullToAbsent || inspectorColumnWidths != null) {
      map['inspector_column_widths'] = Variable<String>(inspectorColumnWidths);
    }
    map['favourites_folded'] = Variable<bool>(favouritesFolded);
    map['hotspot_enabled'] = Variable<bool>(hotspotEnabled);
    map['hotspot_block_while_vpn_off'] = Variable<bool>(
      hotspotBlockWhileVpnOff,
    );
    if (!nullToAbsent || hotspotName != null) {
      map['hotspot_name'] = Variable<String>(hotspotName);
    }
    if (!nullToAbsent || hotspotPassphrase != null) {
      map['hotspot_passphrase'] = Variable<String>(hotspotPassphrase);
    }
    {
      map['hotspot_band'] = Variable<String>(
        $AppSettingsTable.$converterhotspotBand.toSql(hotspotBand),
      );
    }
    map['first_run_done'] = Variable<bool>(firstRunDone);
    map['notification_rationale_shown_count'] = Variable<int>(
      notificationRationaleShownCount,
    );
    map['notification_rationale_declined'] = Variable<bool>(
      notificationRationaleDeclined,
    );
    map['app_update_checks'] = Variable<bool>(appUpdateChecks);
    if (!nullToAbsent || testVersions != null) {
      map['test_versions'] = Variable<bool>(testVersions);
    }
    map['ending_notices'] = Variable<bool>(endingNotices);
    map['announcements_enabled'] = Variable<bool>(announcementsEnabled);
    if (!nullToAbsent || lastAppUpdateCheckAt != null) {
      map['last_app_update_check_at'] = Variable<DateTime>(
        lastAppUpdateCheckAt,
      );
    }
    if (!nullToAbsent || appUpdateShownVersion != null) {
      map['app_update_shown_version'] = Variable<String>(appUpdateShownVersion);
    }
    map['start_with_system'] = Variable<bool>(startWithSystem);
    map['connect_on_launch'] = Variable<bool>(connectOnLaunch);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      lightPalette: Value(lightPalette),
      interfaceScale: Value(interfaceScale),
      reduceMotion:
          reduceMotion == null && nullToAbsent
              ? const Value.absent()
              : Value(reduceMotion),
      localeCode:
          localeCode == null && nullToAbsent
              ? const Value.absent()
              : Value(localeCode),
      homeStyle: Value(homeStyle),
      connectLook:
          connectLook == null && nullToAbsent
              ? const Value.absent()
              : Value(connectLook),
      engineMode: Value(engineMode),
      selectedServerId:
          selectedServerId == null && nullToAbsent
              ? const Value.absent()
              : Value(selectedServerId),
      selectedBalancerProviderId:
          selectedBalancerProviderId == null && nullToAbsent
              ? const Value.absent()
              : Value(selectedBalancerProviderId),
      selectedAllProviders: Value(selectedAllProviders),
      selectedFavourites: Value(selectedFavourites),
      selectedServerFromFavourites: Value(selectedServerFromFavourites),
      xrayBalancerStrategy:
          xrayBalancerStrategy == null && nullToAbsent
              ? const Value.absent()
              : Value(xrayBalancerStrategy),
      mihomoBalancerStrategy:
          mihomoBalancerStrategy == null && nullToAbsent
              ? const Value.absent()
              : Value(mihomoBalancerStrategy),
      catchAll: Value(catchAll),
      shareHwid: Value(shareHwid),
      hwid: hwid == null && nullToAbsent ? const Value.absent() : Value(hwid),
      disableIpv6: Value(disableIpv6),
      disableUdp: Value(disableUdp),
      fakeIp: Value(fakeIp),
      standardDns: Value(standardDns),
      connectedServerIds:
          connectedServerIds == null && nullToAbsent
              ? const Value.absent()
              : Value(connectedServerIds),
      connectedProxy:
          connectedProxy == null && nullToAbsent
              ? const Value.absent()
              : Value(connectedProxy),
      connectionMode: Value(connectionMode),
      proxyPort: Value(proxyPort),
      proxyAuth: Value(proxyAuth),
      proxyLogin:
          proxyLogin == null && nullToAbsent
              ? const Value.absent()
              : Value(proxyLogin),
      proxyPassword:
          proxyPassword == null && nullToAbsent
              ? const Value.absent()
              : Value(proxyPassword),
      tlsFingerprint:
          tlsFingerprint == null && nullToAbsent
              ? const Value.absent()
              : Value(tlsFingerprint),
      updateRoute: Value(updateRoute),
      updateProxy:
          updateProxy == null && nullToAbsent
              ? const Value.absent()
              : Value(updateProxy),
      updateServerId:
          updateServerId == null && nullToAbsent
              ? const Value.absent()
              : Value(updateServerId),
      updateBalancerProviderId:
          updateBalancerProviderId == null && nullToAbsent
              ? const Value.absent()
              : Value(updateBalancerProviderId),
      updateAllProviders: Value(updateAllProviders),
      updateServerProviderId:
          updateServerProviderId == null && nullToAbsent
              ? const Value.absent()
              : Value(updateServerProviderId),
      checkAddresses:
          checkAddresses == null && nullToAbsent
              ? const Value.absent()
              : Value(checkAddresses),
      probeAddress:
          probeAddress == null && nullToAbsent
              ? const Value.absent()
              : Value(probeAddress),
      backgroundWifiOnly: Value(backgroundWifiOnly),
      desktopAdvanced: Value(desktopAdvanced),
      serversTableColumnWidths:
          serversTableColumnWidths == null && nullToAbsent
              ? const Value.absent()
              : Value(serversTableColumnWidths),
      inspectorColumnWidths:
          inspectorColumnWidths == null && nullToAbsent
              ? const Value.absent()
              : Value(inspectorColumnWidths),
      favouritesFolded: Value(favouritesFolded),
      hotspotEnabled: Value(hotspotEnabled),
      hotspotBlockWhileVpnOff: Value(hotspotBlockWhileVpnOff),
      hotspotName:
          hotspotName == null && nullToAbsent
              ? const Value.absent()
              : Value(hotspotName),
      hotspotPassphrase:
          hotspotPassphrase == null && nullToAbsent
              ? const Value.absent()
              : Value(hotspotPassphrase),
      hotspotBand: Value(hotspotBand),
      firstRunDone: Value(firstRunDone),
      notificationRationaleShownCount: Value(notificationRationaleShownCount),
      notificationRationaleDeclined: Value(notificationRationaleDeclined),
      appUpdateChecks: Value(appUpdateChecks),
      testVersions:
          testVersions == null && nullToAbsent
              ? const Value.absent()
              : Value(testVersions),
      endingNotices: Value(endingNotices),
      announcementsEnabled: Value(announcementsEnabled),
      lastAppUpdateCheckAt:
          lastAppUpdateCheckAt == null && nullToAbsent
              ? const Value.absent()
              : Value(lastAppUpdateCheckAt),
      appUpdateShownVersion:
          appUpdateShownVersion == null && nullToAbsent
              ? const Value.absent()
              : Value(appUpdateShownVersion),
      startWithSystem: Value(startWithSystem),
      connectOnLaunch: Value(connectOnLaunch),
    );
  }

  factory Settings.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Settings(
      id: serializer.fromJson<int>(json['id']),
      themeMode: $AppSettingsTable.$converterthemeMode.fromJson(
        serializer.fromJson<String>(json['themeMode']),
      ),
      lightPalette: $AppSettingsTable.$converterlightPalette.fromJson(
        serializer.fromJson<String>(json['lightPalette']),
      ),
      interfaceScale: serializer.fromJson<double>(json['interfaceScale']),
      reduceMotion: serializer.fromJson<bool?>(json['reduceMotion']),
      localeCode: serializer.fromJson<String?>(json['localeCode']),
      homeStyle: $AppSettingsTable.$converterhomeStyle.fromJson(
        serializer.fromJson<String>(json['homeStyle']),
      ),
      connectLook: $AppSettingsTable.$converterconnectLookn.fromJson(
        serializer.fromJson<String?>(json['connectLook']),
      ),
      engineMode: $AppSettingsTable.$converterengineMode.fromJson(
        serializer.fromJson<String>(json['engineMode']),
      ),
      selectedServerId: serializer.fromJson<int?>(json['selectedServerId']),
      selectedBalancerProviderId: serializer.fromJson<int?>(
        json['selectedBalancerProviderId'],
      ),
      selectedAllProviders: serializer.fromJson<bool>(
        json['selectedAllProviders'],
      ),
      selectedFavourites: serializer.fromJson<bool>(json['selectedFavourites']),
      selectedServerFromFavourites: serializer.fromJson<bool>(
        json['selectedServerFromFavourites'],
      ),
      xrayBalancerStrategy: serializer.fromJson<String?>(
        json['xrayBalancerStrategy'],
      ),
      mihomoBalancerStrategy: serializer.fromJson<String?>(
        json['mihomoBalancerStrategy'],
      ),
      catchAll: $AppSettingsTable.$convertercatchAll.fromJson(
        serializer.fromJson<String>(json['catchAll']),
      ),
      shareHwid: serializer.fromJson<bool>(json['shareHwid']),
      hwid: serializer.fromJson<String?>(json['hwid']),
      disableIpv6: serializer.fromJson<bool>(json['disableIpv6']),
      disableUdp: serializer.fromJson<bool>(json['disableUdp']),
      fakeIp: serializer.fromJson<bool>(json['fakeIp']),
      standardDns: $AppSettingsTable.$converterstandardDns.fromJson(
        serializer.fromJson<String>(json['standardDns']),
      ),
      connectedServerIds: serializer.fromJson<String?>(
        json['connectedServerIds'],
      ),
      connectedProxy: serializer.fromJson<String?>(json['connectedProxy']),
      connectionMode: $AppSettingsTable.$converterconnectionMode.fromJson(
        serializer.fromJson<String>(json['connectionMode']),
      ),
      proxyPort: serializer.fromJson<int>(json['proxyPort']),
      proxyAuth: serializer.fromJson<bool>(json['proxyAuth']),
      proxyLogin: serializer.fromJson<String?>(json['proxyLogin']),
      proxyPassword: serializer.fromJson<String?>(json['proxyPassword']),
      tlsFingerprint: serializer.fromJson<String?>(json['tlsFingerprint']),
      updateRoute: $AppSettingsTable.$converterupdateRoute.fromJson(
        serializer.fromJson<String>(json['updateRoute']),
      ),
      updateProxy: serializer.fromJson<String?>(json['updateProxy']),
      updateServerId: serializer.fromJson<int?>(json['updateServerId']),
      updateBalancerProviderId: serializer.fromJson<int?>(
        json['updateBalancerProviderId'],
      ),
      updateAllProviders: serializer.fromJson<bool>(json['updateAllProviders']),
      updateServerProviderId: serializer.fromJson<int?>(
        json['updateServerProviderId'],
      ),
      checkAddresses: serializer.fromJson<String?>(json['checkAddresses']),
      probeAddress: serializer.fromJson<String?>(json['probeAddress']),
      backgroundWifiOnly: serializer.fromJson<bool>(json['backgroundWifiOnly']),
      desktopAdvanced: serializer.fromJson<bool>(json['desktopAdvanced']),
      serversTableColumnWidths: serializer.fromJson<String?>(
        json['serversTableColumnWidths'],
      ),
      inspectorColumnWidths: serializer.fromJson<String?>(
        json['inspectorColumnWidths'],
      ),
      favouritesFolded: serializer.fromJson<bool>(json['favouritesFolded']),
      hotspotEnabled: serializer.fromJson<bool>(json['hotspotEnabled']),
      hotspotBlockWhileVpnOff: serializer.fromJson<bool>(
        json['hotspotBlockWhileVpnOff'],
      ),
      hotspotName: serializer.fromJson<String?>(json['hotspotName']),
      hotspotPassphrase: serializer.fromJson<String?>(
        json['hotspotPassphrase'],
      ),
      hotspotBand: $AppSettingsTable.$converterhotspotBand.fromJson(
        serializer.fromJson<String>(json['hotspotBand']),
      ),
      firstRunDone: serializer.fromJson<bool>(json['firstRunDone']),
      notificationRationaleShownCount: serializer.fromJson<int>(
        json['notificationRationaleShownCount'],
      ),
      notificationRationaleDeclined: serializer.fromJson<bool>(
        json['notificationRationaleDeclined'],
      ),
      appUpdateChecks: serializer.fromJson<bool>(json['appUpdateChecks']),
      testVersions: serializer.fromJson<bool?>(json['testVersions']),
      endingNotices: serializer.fromJson<bool>(json['endingNotices']),
      announcementsEnabled: serializer.fromJson<bool>(
        json['announcementsEnabled'],
      ),
      lastAppUpdateCheckAt: serializer.fromJson<DateTime?>(
        json['lastAppUpdateCheckAt'],
      ),
      appUpdateShownVersion: serializer.fromJson<String?>(
        json['appUpdateShownVersion'],
      ),
      startWithSystem: serializer.fromJson<bool>(json['startWithSystem']),
      connectOnLaunch: serializer.fromJson<bool>(json['connectOnLaunch']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeMode': serializer.toJson<String>(
        $AppSettingsTable.$converterthemeMode.toJson(themeMode),
      ),
      'lightPalette': serializer.toJson<String>(
        $AppSettingsTable.$converterlightPalette.toJson(lightPalette),
      ),
      'interfaceScale': serializer.toJson<double>(interfaceScale),
      'reduceMotion': serializer.toJson<bool?>(reduceMotion),
      'localeCode': serializer.toJson<String?>(localeCode),
      'homeStyle': serializer.toJson<String>(
        $AppSettingsTable.$converterhomeStyle.toJson(homeStyle),
      ),
      'connectLook': serializer.toJson<String?>(
        $AppSettingsTable.$converterconnectLookn.toJson(connectLook),
      ),
      'engineMode': serializer.toJson<String>(
        $AppSettingsTable.$converterengineMode.toJson(engineMode),
      ),
      'selectedServerId': serializer.toJson<int?>(selectedServerId),
      'selectedBalancerProviderId': serializer.toJson<int?>(
        selectedBalancerProviderId,
      ),
      'selectedAllProviders': serializer.toJson<bool>(selectedAllProviders),
      'selectedFavourites': serializer.toJson<bool>(selectedFavourites),
      'selectedServerFromFavourites': serializer.toJson<bool>(
        selectedServerFromFavourites,
      ),
      'xrayBalancerStrategy': serializer.toJson<String?>(xrayBalancerStrategy),
      'mihomoBalancerStrategy': serializer.toJson<String?>(
        mihomoBalancerStrategy,
      ),
      'catchAll': serializer.toJson<String>(
        $AppSettingsTable.$convertercatchAll.toJson(catchAll),
      ),
      'shareHwid': serializer.toJson<bool>(shareHwid),
      'hwid': serializer.toJson<String?>(hwid),
      'disableIpv6': serializer.toJson<bool>(disableIpv6),
      'disableUdp': serializer.toJson<bool>(disableUdp),
      'fakeIp': serializer.toJson<bool>(fakeIp),
      'standardDns': serializer.toJson<String>(
        $AppSettingsTable.$converterstandardDns.toJson(standardDns),
      ),
      'connectedServerIds': serializer.toJson<String?>(connectedServerIds),
      'connectedProxy': serializer.toJson<String?>(connectedProxy),
      'connectionMode': serializer.toJson<String>(
        $AppSettingsTable.$converterconnectionMode.toJson(connectionMode),
      ),
      'proxyPort': serializer.toJson<int>(proxyPort),
      'proxyAuth': serializer.toJson<bool>(proxyAuth),
      'proxyLogin': serializer.toJson<String?>(proxyLogin),
      'proxyPassword': serializer.toJson<String?>(proxyPassword),
      'tlsFingerprint': serializer.toJson<String?>(tlsFingerprint),
      'updateRoute': serializer.toJson<String>(
        $AppSettingsTable.$converterupdateRoute.toJson(updateRoute),
      ),
      'updateProxy': serializer.toJson<String?>(updateProxy),
      'updateServerId': serializer.toJson<int?>(updateServerId),
      'updateBalancerProviderId': serializer.toJson<int?>(
        updateBalancerProviderId,
      ),
      'updateAllProviders': serializer.toJson<bool>(updateAllProviders),
      'updateServerProviderId': serializer.toJson<int?>(updateServerProviderId),
      'checkAddresses': serializer.toJson<String?>(checkAddresses),
      'probeAddress': serializer.toJson<String?>(probeAddress),
      'backgroundWifiOnly': serializer.toJson<bool>(backgroundWifiOnly),
      'desktopAdvanced': serializer.toJson<bool>(desktopAdvanced),
      'serversTableColumnWidths': serializer.toJson<String?>(
        serversTableColumnWidths,
      ),
      'inspectorColumnWidths': serializer.toJson<String?>(
        inspectorColumnWidths,
      ),
      'favouritesFolded': serializer.toJson<bool>(favouritesFolded),
      'hotspotEnabled': serializer.toJson<bool>(hotspotEnabled),
      'hotspotBlockWhileVpnOff': serializer.toJson<bool>(
        hotspotBlockWhileVpnOff,
      ),
      'hotspotName': serializer.toJson<String?>(hotspotName),
      'hotspotPassphrase': serializer.toJson<String?>(hotspotPassphrase),
      'hotspotBand': serializer.toJson<String>(
        $AppSettingsTable.$converterhotspotBand.toJson(hotspotBand),
      ),
      'firstRunDone': serializer.toJson<bool>(firstRunDone),
      'notificationRationaleShownCount': serializer.toJson<int>(
        notificationRationaleShownCount,
      ),
      'notificationRationaleDeclined': serializer.toJson<bool>(
        notificationRationaleDeclined,
      ),
      'appUpdateChecks': serializer.toJson<bool>(appUpdateChecks),
      'testVersions': serializer.toJson<bool?>(testVersions),
      'endingNotices': serializer.toJson<bool>(endingNotices),
      'announcementsEnabled': serializer.toJson<bool>(announcementsEnabled),
      'lastAppUpdateCheckAt': serializer.toJson<DateTime?>(
        lastAppUpdateCheckAt,
      ),
      'appUpdateShownVersion': serializer.toJson<String?>(
        appUpdateShownVersion,
      ),
      'startWithSystem': serializer.toJson<bool>(startWithSystem),
      'connectOnLaunch': serializer.toJson<bool>(connectOnLaunch),
    };
  }

  Settings copyWith({
    int? id,
    AppThemeMode? themeMode,
    LightPalette? lightPalette,
    double? interfaceScale,
    Value<bool?> reduceMotion = const Value.absent(),
    Value<String?> localeCode = const Value.absent(),
    HomeStyle? homeStyle,
    Value<ConnectLookChoice?> connectLook = const Value.absent(),
    EngineMode? engineMode,
    Value<int?> selectedServerId = const Value.absent(),
    Value<int?> selectedBalancerProviderId = const Value.absent(),
    bool? selectedAllProviders,
    bool? selectedFavourites,
    bool? selectedServerFromFavourites,
    Value<String?> xrayBalancerStrategy = const Value.absent(),
    Value<String?> mihomoBalancerStrategy = const Value.absent(),
    CatchAll? catchAll,
    bool? shareHwid,
    Value<String?> hwid = const Value.absent(),
    bool? disableIpv6,
    bool? disableUdp,
    bool? fakeIp,
    StandardDns? standardDns,
    Value<String?> connectedServerIds = const Value.absent(),
    Value<String?> connectedProxy = const Value.absent(),
    ConnectionMode? connectionMode,
    int? proxyPort,
    bool? proxyAuth,
    Value<String?> proxyLogin = const Value.absent(),
    Value<String?> proxyPassword = const Value.absent(),
    Value<String?> tlsFingerprint = const Value.absent(),
    UpdateRouteChoice? updateRoute,
    Value<String?> updateProxy = const Value.absent(),
    Value<int?> updateServerId = const Value.absent(),
    Value<int?> updateBalancerProviderId = const Value.absent(),
    bool? updateAllProviders,
    Value<int?> updateServerProviderId = const Value.absent(),
    Value<String?> checkAddresses = const Value.absent(),
    Value<String?> probeAddress = const Value.absent(),
    bool? backgroundWifiOnly,
    bool? desktopAdvanced,
    Value<String?> serversTableColumnWidths = const Value.absent(),
    Value<String?> inspectorColumnWidths = const Value.absent(),
    bool? favouritesFolded,
    bool? hotspotEnabled,
    bool? hotspotBlockWhileVpnOff,
    Value<String?> hotspotName = const Value.absent(),
    Value<String?> hotspotPassphrase = const Value.absent(),
    HotspotBandChoice? hotspotBand,
    bool? firstRunDone,
    int? notificationRationaleShownCount,
    bool? notificationRationaleDeclined,
    bool? appUpdateChecks,
    Value<bool?> testVersions = const Value.absent(),
    bool? endingNotices,
    bool? announcementsEnabled,
    Value<DateTime?> lastAppUpdateCheckAt = const Value.absent(),
    Value<String?> appUpdateShownVersion = const Value.absent(),
    bool? startWithSystem,
    bool? connectOnLaunch,
  }) => Settings(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    lightPalette: lightPalette ?? this.lightPalette,
    interfaceScale: interfaceScale ?? this.interfaceScale,
    reduceMotion: reduceMotion.present ? reduceMotion.value : this.reduceMotion,
    localeCode: localeCode.present ? localeCode.value : this.localeCode,
    homeStyle: homeStyle ?? this.homeStyle,
    connectLook: connectLook.present ? connectLook.value : this.connectLook,
    engineMode: engineMode ?? this.engineMode,
    selectedServerId:
        selectedServerId.present
            ? selectedServerId.value
            : this.selectedServerId,
    selectedBalancerProviderId:
        selectedBalancerProviderId.present
            ? selectedBalancerProviderId.value
            : this.selectedBalancerProviderId,
    selectedAllProviders: selectedAllProviders ?? this.selectedAllProviders,
    selectedFavourites: selectedFavourites ?? this.selectedFavourites,
    selectedServerFromFavourites:
        selectedServerFromFavourites ?? this.selectedServerFromFavourites,
    xrayBalancerStrategy:
        xrayBalancerStrategy.present
            ? xrayBalancerStrategy.value
            : this.xrayBalancerStrategy,
    mihomoBalancerStrategy:
        mihomoBalancerStrategy.present
            ? mihomoBalancerStrategy.value
            : this.mihomoBalancerStrategy,
    catchAll: catchAll ?? this.catchAll,
    shareHwid: shareHwid ?? this.shareHwid,
    hwid: hwid.present ? hwid.value : this.hwid,
    disableIpv6: disableIpv6 ?? this.disableIpv6,
    disableUdp: disableUdp ?? this.disableUdp,
    fakeIp: fakeIp ?? this.fakeIp,
    standardDns: standardDns ?? this.standardDns,
    connectedServerIds:
        connectedServerIds.present
            ? connectedServerIds.value
            : this.connectedServerIds,
    connectedProxy:
        connectedProxy.present ? connectedProxy.value : this.connectedProxy,
    connectionMode: connectionMode ?? this.connectionMode,
    proxyPort: proxyPort ?? this.proxyPort,
    proxyAuth: proxyAuth ?? this.proxyAuth,
    proxyLogin: proxyLogin.present ? proxyLogin.value : this.proxyLogin,
    proxyPassword:
        proxyPassword.present ? proxyPassword.value : this.proxyPassword,
    tlsFingerprint:
        tlsFingerprint.present ? tlsFingerprint.value : this.tlsFingerprint,
    updateRoute: updateRoute ?? this.updateRoute,
    updateProxy: updateProxy.present ? updateProxy.value : this.updateProxy,
    updateServerId:
        updateServerId.present ? updateServerId.value : this.updateServerId,
    updateBalancerProviderId:
        updateBalancerProviderId.present
            ? updateBalancerProviderId.value
            : this.updateBalancerProviderId,
    updateAllProviders: updateAllProviders ?? this.updateAllProviders,
    updateServerProviderId:
        updateServerProviderId.present
            ? updateServerProviderId.value
            : this.updateServerProviderId,
    checkAddresses:
        checkAddresses.present ? checkAddresses.value : this.checkAddresses,
    probeAddress: probeAddress.present ? probeAddress.value : this.probeAddress,
    backgroundWifiOnly: backgroundWifiOnly ?? this.backgroundWifiOnly,
    desktopAdvanced: desktopAdvanced ?? this.desktopAdvanced,
    serversTableColumnWidths:
        serversTableColumnWidths.present
            ? serversTableColumnWidths.value
            : this.serversTableColumnWidths,
    inspectorColumnWidths:
        inspectorColumnWidths.present
            ? inspectorColumnWidths.value
            : this.inspectorColumnWidths,
    favouritesFolded: favouritesFolded ?? this.favouritesFolded,
    hotspotEnabled: hotspotEnabled ?? this.hotspotEnabled,
    hotspotBlockWhileVpnOff:
        hotspotBlockWhileVpnOff ?? this.hotspotBlockWhileVpnOff,
    hotspotName: hotspotName.present ? hotspotName.value : this.hotspotName,
    hotspotPassphrase:
        hotspotPassphrase.present
            ? hotspotPassphrase.value
            : this.hotspotPassphrase,
    hotspotBand: hotspotBand ?? this.hotspotBand,
    firstRunDone: firstRunDone ?? this.firstRunDone,
    notificationRationaleShownCount:
        notificationRationaleShownCount ?? this.notificationRationaleShownCount,
    notificationRationaleDeclined:
        notificationRationaleDeclined ?? this.notificationRationaleDeclined,
    appUpdateChecks: appUpdateChecks ?? this.appUpdateChecks,
    testVersions: testVersions.present ? testVersions.value : this.testVersions,
    endingNotices: endingNotices ?? this.endingNotices,
    announcementsEnabled: announcementsEnabled ?? this.announcementsEnabled,
    lastAppUpdateCheckAt:
        lastAppUpdateCheckAt.present
            ? lastAppUpdateCheckAt.value
            : this.lastAppUpdateCheckAt,
    appUpdateShownVersion:
        appUpdateShownVersion.present
            ? appUpdateShownVersion.value
            : this.appUpdateShownVersion,
    startWithSystem: startWithSystem ?? this.startWithSystem,
    connectOnLaunch: connectOnLaunch ?? this.connectOnLaunch,
  );
  Settings copyWithCompanion(AppSettingsCompanion data) {
    return Settings(
      id: data.id.present ? data.id.value : this.id,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      lightPalette:
          data.lightPalette.present
              ? data.lightPalette.value
              : this.lightPalette,
      interfaceScale:
          data.interfaceScale.present
              ? data.interfaceScale.value
              : this.interfaceScale,
      reduceMotion:
          data.reduceMotion.present
              ? data.reduceMotion.value
              : this.reduceMotion,
      localeCode:
          data.localeCode.present ? data.localeCode.value : this.localeCode,
      homeStyle: data.homeStyle.present ? data.homeStyle.value : this.homeStyle,
      connectLook:
          data.connectLook.present ? data.connectLook.value : this.connectLook,
      engineMode:
          data.engineMode.present ? data.engineMode.value : this.engineMode,
      selectedServerId:
          data.selectedServerId.present
              ? data.selectedServerId.value
              : this.selectedServerId,
      selectedBalancerProviderId:
          data.selectedBalancerProviderId.present
              ? data.selectedBalancerProviderId.value
              : this.selectedBalancerProviderId,
      selectedAllProviders:
          data.selectedAllProviders.present
              ? data.selectedAllProviders.value
              : this.selectedAllProviders,
      selectedFavourites:
          data.selectedFavourites.present
              ? data.selectedFavourites.value
              : this.selectedFavourites,
      selectedServerFromFavourites:
          data.selectedServerFromFavourites.present
              ? data.selectedServerFromFavourites.value
              : this.selectedServerFromFavourites,
      xrayBalancerStrategy:
          data.xrayBalancerStrategy.present
              ? data.xrayBalancerStrategy.value
              : this.xrayBalancerStrategy,
      mihomoBalancerStrategy:
          data.mihomoBalancerStrategy.present
              ? data.mihomoBalancerStrategy.value
              : this.mihomoBalancerStrategy,
      catchAll: data.catchAll.present ? data.catchAll.value : this.catchAll,
      shareHwid: data.shareHwid.present ? data.shareHwid.value : this.shareHwid,
      hwid: data.hwid.present ? data.hwid.value : this.hwid,
      disableIpv6:
          data.disableIpv6.present ? data.disableIpv6.value : this.disableIpv6,
      disableUdp:
          data.disableUdp.present ? data.disableUdp.value : this.disableUdp,
      fakeIp: data.fakeIp.present ? data.fakeIp.value : this.fakeIp,
      standardDns:
          data.standardDns.present ? data.standardDns.value : this.standardDns,
      connectedServerIds:
          data.connectedServerIds.present
              ? data.connectedServerIds.value
              : this.connectedServerIds,
      connectedProxy:
          data.connectedProxy.present
              ? data.connectedProxy.value
              : this.connectedProxy,
      connectionMode:
          data.connectionMode.present
              ? data.connectionMode.value
              : this.connectionMode,
      proxyPort: data.proxyPort.present ? data.proxyPort.value : this.proxyPort,
      proxyAuth: data.proxyAuth.present ? data.proxyAuth.value : this.proxyAuth,
      proxyLogin:
          data.proxyLogin.present ? data.proxyLogin.value : this.proxyLogin,
      proxyPassword:
          data.proxyPassword.present
              ? data.proxyPassword.value
              : this.proxyPassword,
      tlsFingerprint:
          data.tlsFingerprint.present
              ? data.tlsFingerprint.value
              : this.tlsFingerprint,
      updateRoute:
          data.updateRoute.present ? data.updateRoute.value : this.updateRoute,
      updateProxy:
          data.updateProxy.present ? data.updateProxy.value : this.updateProxy,
      updateServerId:
          data.updateServerId.present
              ? data.updateServerId.value
              : this.updateServerId,
      updateBalancerProviderId:
          data.updateBalancerProviderId.present
              ? data.updateBalancerProviderId.value
              : this.updateBalancerProviderId,
      updateAllProviders:
          data.updateAllProviders.present
              ? data.updateAllProviders.value
              : this.updateAllProviders,
      updateServerProviderId:
          data.updateServerProviderId.present
              ? data.updateServerProviderId.value
              : this.updateServerProviderId,
      checkAddresses:
          data.checkAddresses.present
              ? data.checkAddresses.value
              : this.checkAddresses,
      probeAddress:
          data.probeAddress.present
              ? data.probeAddress.value
              : this.probeAddress,
      backgroundWifiOnly:
          data.backgroundWifiOnly.present
              ? data.backgroundWifiOnly.value
              : this.backgroundWifiOnly,
      desktopAdvanced:
          data.desktopAdvanced.present
              ? data.desktopAdvanced.value
              : this.desktopAdvanced,
      serversTableColumnWidths:
          data.serversTableColumnWidths.present
              ? data.serversTableColumnWidths.value
              : this.serversTableColumnWidths,
      inspectorColumnWidths:
          data.inspectorColumnWidths.present
              ? data.inspectorColumnWidths.value
              : this.inspectorColumnWidths,
      favouritesFolded:
          data.favouritesFolded.present
              ? data.favouritesFolded.value
              : this.favouritesFolded,
      hotspotEnabled:
          data.hotspotEnabled.present
              ? data.hotspotEnabled.value
              : this.hotspotEnabled,
      hotspotBlockWhileVpnOff:
          data.hotspotBlockWhileVpnOff.present
              ? data.hotspotBlockWhileVpnOff.value
              : this.hotspotBlockWhileVpnOff,
      hotspotName:
          data.hotspotName.present ? data.hotspotName.value : this.hotspotName,
      hotspotPassphrase:
          data.hotspotPassphrase.present
              ? data.hotspotPassphrase.value
              : this.hotspotPassphrase,
      hotspotBand:
          data.hotspotBand.present ? data.hotspotBand.value : this.hotspotBand,
      firstRunDone:
          data.firstRunDone.present
              ? data.firstRunDone.value
              : this.firstRunDone,
      notificationRationaleShownCount:
          data.notificationRationaleShownCount.present
              ? data.notificationRationaleShownCount.value
              : this.notificationRationaleShownCount,
      notificationRationaleDeclined:
          data.notificationRationaleDeclined.present
              ? data.notificationRationaleDeclined.value
              : this.notificationRationaleDeclined,
      appUpdateChecks:
          data.appUpdateChecks.present
              ? data.appUpdateChecks.value
              : this.appUpdateChecks,
      testVersions:
          data.testVersions.present
              ? data.testVersions.value
              : this.testVersions,
      endingNotices:
          data.endingNotices.present
              ? data.endingNotices.value
              : this.endingNotices,
      announcementsEnabled:
          data.announcementsEnabled.present
              ? data.announcementsEnabled.value
              : this.announcementsEnabled,
      lastAppUpdateCheckAt:
          data.lastAppUpdateCheckAt.present
              ? data.lastAppUpdateCheckAt.value
              : this.lastAppUpdateCheckAt,
      appUpdateShownVersion:
          data.appUpdateShownVersion.present
              ? data.appUpdateShownVersion.value
              : this.appUpdateShownVersion,
      startWithSystem:
          data.startWithSystem.present
              ? data.startWithSystem.value
              : this.startWithSystem,
      connectOnLaunch:
          data.connectOnLaunch.present
              ? data.connectOnLaunch.value
              : this.connectOnLaunch,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Settings(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('lightPalette: $lightPalette, ')
          ..write('interfaceScale: $interfaceScale, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('localeCode: $localeCode, ')
          ..write('homeStyle: $homeStyle, ')
          ..write('connectLook: $connectLook, ')
          ..write('engineMode: $engineMode, ')
          ..write('selectedServerId: $selectedServerId, ')
          ..write('selectedBalancerProviderId: $selectedBalancerProviderId, ')
          ..write('selectedAllProviders: $selectedAllProviders, ')
          ..write('selectedFavourites: $selectedFavourites, ')
          ..write(
            'selectedServerFromFavourites: $selectedServerFromFavourites, ',
          )
          ..write('xrayBalancerStrategy: $xrayBalancerStrategy, ')
          ..write('mihomoBalancerStrategy: $mihomoBalancerStrategy, ')
          ..write('catchAll: $catchAll, ')
          ..write('shareHwid: $shareHwid, ')
          ..write('hwid: $hwid, ')
          ..write('disableIpv6: $disableIpv6, ')
          ..write('disableUdp: $disableUdp, ')
          ..write('fakeIp: $fakeIp, ')
          ..write('standardDns: $standardDns, ')
          ..write('connectedServerIds: $connectedServerIds, ')
          ..write('connectedProxy: $connectedProxy, ')
          ..write('connectionMode: $connectionMode, ')
          ..write('proxyPort: $proxyPort, ')
          ..write('proxyAuth: $proxyAuth, ')
          ..write('proxyLogin: $proxyLogin, ')
          ..write('proxyPassword: $proxyPassword, ')
          ..write('tlsFingerprint: $tlsFingerprint, ')
          ..write('updateRoute: $updateRoute, ')
          ..write('updateProxy: $updateProxy, ')
          ..write('updateServerId: $updateServerId, ')
          ..write('updateBalancerProviderId: $updateBalancerProviderId, ')
          ..write('updateAllProviders: $updateAllProviders, ')
          ..write('updateServerProviderId: $updateServerProviderId, ')
          ..write('checkAddresses: $checkAddresses, ')
          ..write('probeAddress: $probeAddress, ')
          ..write('backgroundWifiOnly: $backgroundWifiOnly, ')
          ..write('desktopAdvanced: $desktopAdvanced, ')
          ..write('serversTableColumnWidths: $serversTableColumnWidths, ')
          ..write('inspectorColumnWidths: $inspectorColumnWidths, ')
          ..write('favouritesFolded: $favouritesFolded, ')
          ..write('hotspotEnabled: $hotspotEnabled, ')
          ..write('hotspotBlockWhileVpnOff: $hotspotBlockWhileVpnOff, ')
          ..write('hotspotName: $hotspotName, ')
          ..write('hotspotPassphrase: $hotspotPassphrase, ')
          ..write('hotspotBand: $hotspotBand, ')
          ..write('firstRunDone: $firstRunDone, ')
          ..write(
            'notificationRationaleShownCount: $notificationRationaleShownCount, ',
          )
          ..write(
            'notificationRationaleDeclined: $notificationRationaleDeclined, ',
          )
          ..write('appUpdateChecks: $appUpdateChecks, ')
          ..write('testVersions: $testVersions, ')
          ..write('endingNotices: $endingNotices, ')
          ..write('announcementsEnabled: $announcementsEnabled, ')
          ..write('lastAppUpdateCheckAt: $lastAppUpdateCheckAt, ')
          ..write('appUpdateShownVersion: $appUpdateShownVersion, ')
          ..write('startWithSystem: $startWithSystem, ')
          ..write('connectOnLaunch: $connectOnLaunch')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    themeMode,
    lightPalette,
    interfaceScale,
    reduceMotion,
    localeCode,
    homeStyle,
    connectLook,
    engineMode,
    selectedServerId,
    selectedBalancerProviderId,
    selectedAllProviders,
    selectedFavourites,
    selectedServerFromFavourites,
    xrayBalancerStrategy,
    mihomoBalancerStrategy,
    catchAll,
    shareHwid,
    hwid,
    disableIpv6,
    disableUdp,
    fakeIp,
    standardDns,
    connectedServerIds,
    connectedProxy,
    connectionMode,
    proxyPort,
    proxyAuth,
    proxyLogin,
    proxyPassword,
    tlsFingerprint,
    updateRoute,
    updateProxy,
    updateServerId,
    updateBalancerProviderId,
    updateAllProviders,
    updateServerProviderId,
    checkAddresses,
    probeAddress,
    backgroundWifiOnly,
    desktopAdvanced,
    serversTableColumnWidths,
    inspectorColumnWidths,
    favouritesFolded,
    hotspotEnabled,
    hotspotBlockWhileVpnOff,
    hotspotName,
    hotspotPassphrase,
    hotspotBand,
    firstRunDone,
    notificationRationaleShownCount,
    notificationRationaleDeclined,
    appUpdateChecks,
    testVersions,
    endingNotices,
    announcementsEnabled,
    lastAppUpdateCheckAt,
    appUpdateShownVersion,
    startWithSystem,
    connectOnLaunch,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Settings &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.lightPalette == this.lightPalette &&
          other.interfaceScale == this.interfaceScale &&
          other.reduceMotion == this.reduceMotion &&
          other.localeCode == this.localeCode &&
          other.homeStyle == this.homeStyle &&
          other.connectLook == this.connectLook &&
          other.engineMode == this.engineMode &&
          other.selectedServerId == this.selectedServerId &&
          other.selectedBalancerProviderId == this.selectedBalancerProviderId &&
          other.selectedAllProviders == this.selectedAllProviders &&
          other.selectedFavourites == this.selectedFavourites &&
          other.selectedServerFromFavourites ==
              this.selectedServerFromFavourites &&
          other.xrayBalancerStrategy == this.xrayBalancerStrategy &&
          other.mihomoBalancerStrategy == this.mihomoBalancerStrategy &&
          other.catchAll == this.catchAll &&
          other.shareHwid == this.shareHwid &&
          other.hwid == this.hwid &&
          other.disableIpv6 == this.disableIpv6 &&
          other.disableUdp == this.disableUdp &&
          other.fakeIp == this.fakeIp &&
          other.standardDns == this.standardDns &&
          other.connectedServerIds == this.connectedServerIds &&
          other.connectedProxy == this.connectedProxy &&
          other.connectionMode == this.connectionMode &&
          other.proxyPort == this.proxyPort &&
          other.proxyAuth == this.proxyAuth &&
          other.proxyLogin == this.proxyLogin &&
          other.proxyPassword == this.proxyPassword &&
          other.tlsFingerprint == this.tlsFingerprint &&
          other.updateRoute == this.updateRoute &&
          other.updateProxy == this.updateProxy &&
          other.updateServerId == this.updateServerId &&
          other.updateBalancerProviderId == this.updateBalancerProviderId &&
          other.updateAllProviders == this.updateAllProviders &&
          other.updateServerProviderId == this.updateServerProviderId &&
          other.checkAddresses == this.checkAddresses &&
          other.probeAddress == this.probeAddress &&
          other.backgroundWifiOnly == this.backgroundWifiOnly &&
          other.desktopAdvanced == this.desktopAdvanced &&
          other.serversTableColumnWidths == this.serversTableColumnWidths &&
          other.inspectorColumnWidths == this.inspectorColumnWidths &&
          other.favouritesFolded == this.favouritesFolded &&
          other.hotspotEnabled == this.hotspotEnabled &&
          other.hotspotBlockWhileVpnOff == this.hotspotBlockWhileVpnOff &&
          other.hotspotName == this.hotspotName &&
          other.hotspotPassphrase == this.hotspotPassphrase &&
          other.hotspotBand == this.hotspotBand &&
          other.firstRunDone == this.firstRunDone &&
          other.notificationRationaleShownCount ==
              this.notificationRationaleShownCount &&
          other.notificationRationaleDeclined ==
              this.notificationRationaleDeclined &&
          other.appUpdateChecks == this.appUpdateChecks &&
          other.testVersions == this.testVersions &&
          other.endingNotices == this.endingNotices &&
          other.announcementsEnabled == this.announcementsEnabled &&
          other.lastAppUpdateCheckAt == this.lastAppUpdateCheckAt &&
          other.appUpdateShownVersion == this.appUpdateShownVersion &&
          other.startWithSystem == this.startWithSystem &&
          other.connectOnLaunch == this.connectOnLaunch);
}

class AppSettingsCompanion extends UpdateCompanion<Settings> {
  final Value<int> id;
  final Value<AppThemeMode> themeMode;
  final Value<LightPalette> lightPalette;
  final Value<double> interfaceScale;
  final Value<bool?> reduceMotion;
  final Value<String?> localeCode;
  final Value<HomeStyle> homeStyle;
  final Value<ConnectLookChoice?> connectLook;
  final Value<EngineMode> engineMode;
  final Value<int?> selectedServerId;
  final Value<int?> selectedBalancerProviderId;
  final Value<bool> selectedAllProviders;
  final Value<bool> selectedFavourites;
  final Value<bool> selectedServerFromFavourites;
  final Value<String?> xrayBalancerStrategy;
  final Value<String?> mihomoBalancerStrategy;
  final Value<CatchAll> catchAll;
  final Value<bool> shareHwid;
  final Value<String?> hwid;
  final Value<bool> disableIpv6;
  final Value<bool> disableUdp;
  final Value<bool> fakeIp;
  final Value<StandardDns> standardDns;
  final Value<String?> connectedServerIds;
  final Value<String?> connectedProxy;
  final Value<ConnectionMode> connectionMode;
  final Value<int> proxyPort;
  final Value<bool> proxyAuth;
  final Value<String?> proxyLogin;
  final Value<String?> proxyPassword;
  final Value<String?> tlsFingerprint;
  final Value<UpdateRouteChoice> updateRoute;
  final Value<String?> updateProxy;
  final Value<int?> updateServerId;
  final Value<int?> updateBalancerProviderId;
  final Value<bool> updateAllProviders;
  final Value<int?> updateServerProviderId;
  final Value<String?> checkAddresses;
  final Value<String?> probeAddress;
  final Value<bool> backgroundWifiOnly;
  final Value<bool> desktopAdvanced;
  final Value<String?> serversTableColumnWidths;
  final Value<String?> inspectorColumnWidths;
  final Value<bool> favouritesFolded;
  final Value<bool> hotspotEnabled;
  final Value<bool> hotspotBlockWhileVpnOff;
  final Value<String?> hotspotName;
  final Value<String?> hotspotPassphrase;
  final Value<HotspotBandChoice> hotspotBand;
  final Value<bool> firstRunDone;
  final Value<int> notificationRationaleShownCount;
  final Value<bool> notificationRationaleDeclined;
  final Value<bool> appUpdateChecks;
  final Value<bool?> testVersions;
  final Value<bool> endingNotices;
  final Value<bool> announcementsEnabled;
  final Value<DateTime?> lastAppUpdateCheckAt;
  final Value<String?> appUpdateShownVersion;
  final Value<bool> startWithSystem;
  final Value<bool> connectOnLaunch;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lightPalette = const Value.absent(),
    this.interfaceScale = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.homeStyle = const Value.absent(),
    this.connectLook = const Value.absent(),
    this.engineMode = const Value.absent(),
    this.selectedServerId = const Value.absent(),
    this.selectedBalancerProviderId = const Value.absent(),
    this.selectedAllProviders = const Value.absent(),
    this.selectedFavourites = const Value.absent(),
    this.selectedServerFromFavourites = const Value.absent(),
    this.xrayBalancerStrategy = const Value.absent(),
    this.mihomoBalancerStrategy = const Value.absent(),
    this.catchAll = const Value.absent(),
    this.shareHwid = const Value.absent(),
    this.hwid = const Value.absent(),
    this.disableIpv6 = const Value.absent(),
    this.disableUdp = const Value.absent(),
    this.fakeIp = const Value.absent(),
    this.standardDns = const Value.absent(),
    this.connectedServerIds = const Value.absent(),
    this.connectedProxy = const Value.absent(),
    this.connectionMode = const Value.absent(),
    this.proxyPort = const Value.absent(),
    this.proxyAuth = const Value.absent(),
    this.proxyLogin = const Value.absent(),
    this.proxyPassword = const Value.absent(),
    this.tlsFingerprint = const Value.absent(),
    this.updateRoute = const Value.absent(),
    this.updateProxy = const Value.absent(),
    this.updateServerId = const Value.absent(),
    this.updateBalancerProviderId = const Value.absent(),
    this.updateAllProviders = const Value.absent(),
    this.updateServerProviderId = const Value.absent(),
    this.checkAddresses = const Value.absent(),
    this.probeAddress = const Value.absent(),
    this.backgroundWifiOnly = const Value.absent(),
    this.desktopAdvanced = const Value.absent(),
    this.serversTableColumnWidths = const Value.absent(),
    this.inspectorColumnWidths = const Value.absent(),
    this.favouritesFolded = const Value.absent(),
    this.hotspotEnabled = const Value.absent(),
    this.hotspotBlockWhileVpnOff = const Value.absent(),
    this.hotspotName = const Value.absent(),
    this.hotspotPassphrase = const Value.absent(),
    this.hotspotBand = const Value.absent(),
    this.firstRunDone = const Value.absent(),
    this.notificationRationaleShownCount = const Value.absent(),
    this.notificationRationaleDeclined = const Value.absent(),
    this.appUpdateChecks = const Value.absent(),
    this.testVersions = const Value.absent(),
    this.endingNotices = const Value.absent(),
    this.announcementsEnabled = const Value.absent(),
    this.lastAppUpdateCheckAt = const Value.absent(),
    this.appUpdateShownVersion = const Value.absent(),
    this.startWithSystem = const Value.absent(),
    this.connectOnLaunch = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lightPalette = const Value.absent(),
    this.interfaceScale = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.homeStyle = const Value.absent(),
    this.connectLook = const Value.absent(),
    this.engineMode = const Value.absent(),
    this.selectedServerId = const Value.absent(),
    this.selectedBalancerProviderId = const Value.absent(),
    this.selectedAllProviders = const Value.absent(),
    this.selectedFavourites = const Value.absent(),
    this.selectedServerFromFavourites = const Value.absent(),
    this.xrayBalancerStrategy = const Value.absent(),
    this.mihomoBalancerStrategy = const Value.absent(),
    this.catchAll = const Value.absent(),
    this.shareHwid = const Value.absent(),
    this.hwid = const Value.absent(),
    this.disableIpv6 = const Value.absent(),
    this.disableUdp = const Value.absent(),
    this.fakeIp = const Value.absent(),
    this.standardDns = const Value.absent(),
    this.connectedServerIds = const Value.absent(),
    this.connectedProxy = const Value.absent(),
    this.connectionMode = const Value.absent(),
    this.proxyPort = const Value.absent(),
    this.proxyAuth = const Value.absent(),
    this.proxyLogin = const Value.absent(),
    this.proxyPassword = const Value.absent(),
    this.tlsFingerprint = const Value.absent(),
    this.updateRoute = const Value.absent(),
    this.updateProxy = const Value.absent(),
    this.updateServerId = const Value.absent(),
    this.updateBalancerProviderId = const Value.absent(),
    this.updateAllProviders = const Value.absent(),
    this.updateServerProviderId = const Value.absent(),
    this.checkAddresses = const Value.absent(),
    this.probeAddress = const Value.absent(),
    this.backgroundWifiOnly = const Value.absent(),
    this.desktopAdvanced = const Value.absent(),
    this.serversTableColumnWidths = const Value.absent(),
    this.inspectorColumnWidths = const Value.absent(),
    this.favouritesFolded = const Value.absent(),
    this.hotspotEnabled = const Value.absent(),
    this.hotspotBlockWhileVpnOff = const Value.absent(),
    this.hotspotName = const Value.absent(),
    this.hotspotPassphrase = const Value.absent(),
    this.hotspotBand = const Value.absent(),
    this.firstRunDone = const Value.absent(),
    this.notificationRationaleShownCount = const Value.absent(),
    this.notificationRationaleDeclined = const Value.absent(),
    this.appUpdateChecks = const Value.absent(),
    this.testVersions = const Value.absent(),
    this.endingNotices = const Value.absent(),
    this.announcementsEnabled = const Value.absent(),
    this.lastAppUpdateCheckAt = const Value.absent(),
    this.appUpdateShownVersion = const Value.absent(),
    this.startWithSystem = const Value.absent(),
    this.connectOnLaunch = const Value.absent(),
  });
  static Insertable<Settings> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<String>? lightPalette,
    Expression<double>? interfaceScale,
    Expression<bool>? reduceMotion,
    Expression<String>? localeCode,
    Expression<String>? homeStyle,
    Expression<String>? connectLook,
    Expression<String>? engineMode,
    Expression<int>? selectedServerId,
    Expression<int>? selectedBalancerProviderId,
    Expression<bool>? selectedAllProviders,
    Expression<bool>? selectedFavourites,
    Expression<bool>? selectedServerFromFavourites,
    Expression<String>? xrayBalancerStrategy,
    Expression<String>? mihomoBalancerStrategy,
    Expression<String>? catchAll,
    Expression<bool>? shareHwid,
    Expression<String>? hwid,
    Expression<bool>? disableIpv6,
    Expression<bool>? disableUdp,
    Expression<bool>? fakeIp,
    Expression<String>? standardDns,
    Expression<String>? connectedServerIds,
    Expression<String>? connectedProxy,
    Expression<String>? connectionMode,
    Expression<int>? proxyPort,
    Expression<bool>? proxyAuth,
    Expression<String>? proxyLogin,
    Expression<String>? proxyPassword,
    Expression<String>? tlsFingerprint,
    Expression<String>? updateRoute,
    Expression<String>? updateProxy,
    Expression<int>? updateServerId,
    Expression<int>? updateBalancerProviderId,
    Expression<bool>? updateAllProviders,
    Expression<int>? updateServerProviderId,
    Expression<String>? checkAddresses,
    Expression<String>? probeAddress,
    Expression<bool>? backgroundWifiOnly,
    Expression<bool>? desktopAdvanced,
    Expression<String>? serversTableColumnWidths,
    Expression<String>? inspectorColumnWidths,
    Expression<bool>? favouritesFolded,
    Expression<bool>? hotspotEnabled,
    Expression<bool>? hotspotBlockWhileVpnOff,
    Expression<String>? hotspotName,
    Expression<String>? hotspotPassphrase,
    Expression<String>? hotspotBand,
    Expression<bool>? firstRunDone,
    Expression<int>? notificationRationaleShownCount,
    Expression<bool>? notificationRationaleDeclined,
    Expression<bool>? appUpdateChecks,
    Expression<bool>? testVersions,
    Expression<bool>? endingNotices,
    Expression<bool>? announcementsEnabled,
    Expression<DateTime>? lastAppUpdateCheckAt,
    Expression<String>? appUpdateShownVersion,
    Expression<bool>? startWithSystem,
    Expression<bool>? connectOnLaunch,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (lightPalette != null) 'light_palette': lightPalette,
      if (interfaceScale != null) 'interface_scale': interfaceScale,
      if (reduceMotion != null) 'reduce_motion': reduceMotion,
      if (localeCode != null) 'locale_code': localeCode,
      if (homeStyle != null) 'home_style': homeStyle,
      if (connectLook != null) 'connect_look': connectLook,
      if (engineMode != null) 'engine_mode': engineMode,
      if (selectedServerId != null) 'selected_server_id': selectedServerId,
      if (selectedBalancerProviderId != null)
        'selected_balancer_provider_id': selectedBalancerProviderId,
      if (selectedAllProviders != null)
        'selected_all_providers': selectedAllProviders,
      if (selectedFavourites != null) 'selected_favourites': selectedFavourites,
      if (selectedServerFromFavourites != null)
        'selected_server_from_favourites': selectedServerFromFavourites,
      if (xrayBalancerStrategy != null)
        'balancer_strategy': xrayBalancerStrategy,
      if (mihomoBalancerStrategy != null)
        'mihomo_balancer_strategy': mihomoBalancerStrategy,
      if (catchAll != null) 'catch_all': catchAll,
      if (shareHwid != null) 'share_hwid': shareHwid,
      if (hwid != null) 'hwid': hwid,
      if (disableIpv6 != null) 'disable_ipv6': disableIpv6,
      if (disableUdp != null) 'disable_udp': disableUdp,
      if (fakeIp != null) 'fake_ip': fakeIp,
      if (standardDns != null) 'standard_dns': standardDns,
      if (connectedServerIds != null)
        'connected_server_ids': connectedServerIds,
      if (connectedProxy != null) 'connected_proxy': connectedProxy,
      if (connectionMode != null) 'connection_mode': connectionMode,
      if (proxyPort != null) 'proxy_port': proxyPort,
      if (proxyAuth != null) 'proxy_auth': proxyAuth,
      if (proxyLogin != null) 'proxy_login': proxyLogin,
      if (proxyPassword != null) 'proxy_password': proxyPassword,
      if (tlsFingerprint != null) 'tls_fingerprint': tlsFingerprint,
      if (updateRoute != null) 'update_route': updateRoute,
      if (updateProxy != null) 'update_proxy': updateProxy,
      if (updateServerId != null) 'update_server_id': updateServerId,
      if (updateBalancerProviderId != null)
        'update_balancer_provider_id': updateBalancerProviderId,
      if (updateAllProviders != null)
        'update_all_providers': updateAllProviders,
      if (updateServerProviderId != null)
        'update_server_provider_id': updateServerProviderId,
      if (checkAddresses != null) 'check_addresses': checkAddresses,
      if (probeAddress != null) 'probe_address': probeAddress,
      if (backgroundWifiOnly != null)
        'background_wifi_only': backgroundWifiOnly,
      if (desktopAdvanced != null) 'desktop_advanced': desktopAdvanced,
      if (serversTableColumnWidths != null)
        'servers_table_column_widths': serversTableColumnWidths,
      if (inspectorColumnWidths != null)
        'inspector_column_widths': inspectorColumnWidths,
      if (favouritesFolded != null) 'favourites_folded': favouritesFolded,
      if (hotspotEnabled != null) 'hotspot_enabled': hotspotEnabled,
      if (hotspotBlockWhileVpnOff != null)
        'hotspot_block_while_vpn_off': hotspotBlockWhileVpnOff,
      if (hotspotName != null) 'hotspot_name': hotspotName,
      if (hotspotPassphrase != null) 'hotspot_passphrase': hotspotPassphrase,
      if (hotspotBand != null) 'hotspot_band': hotspotBand,
      if (firstRunDone != null) 'first_run_done': firstRunDone,
      if (notificationRationaleShownCount != null)
        'notification_rationale_shown_count': notificationRationaleShownCount,
      if (notificationRationaleDeclined != null)
        'notification_rationale_declined': notificationRationaleDeclined,
      if (appUpdateChecks != null) 'app_update_checks': appUpdateChecks,
      if (testVersions != null) 'test_versions': testVersions,
      if (endingNotices != null) 'ending_notices': endingNotices,
      if (announcementsEnabled != null)
        'announcements_enabled': announcementsEnabled,
      if (lastAppUpdateCheckAt != null)
        'last_app_update_check_at': lastAppUpdateCheckAt,
      if (appUpdateShownVersion != null)
        'app_update_shown_version': appUpdateShownVersion,
      if (startWithSystem != null) 'start_with_system': startWithSystem,
      if (connectOnLaunch != null) 'connect_on_launch': connectOnLaunch,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<AppThemeMode>? themeMode,
    Value<LightPalette>? lightPalette,
    Value<double>? interfaceScale,
    Value<bool?>? reduceMotion,
    Value<String?>? localeCode,
    Value<HomeStyle>? homeStyle,
    Value<ConnectLookChoice?>? connectLook,
    Value<EngineMode>? engineMode,
    Value<int?>? selectedServerId,
    Value<int?>? selectedBalancerProviderId,
    Value<bool>? selectedAllProviders,
    Value<bool>? selectedFavourites,
    Value<bool>? selectedServerFromFavourites,
    Value<String?>? xrayBalancerStrategy,
    Value<String?>? mihomoBalancerStrategy,
    Value<CatchAll>? catchAll,
    Value<bool>? shareHwid,
    Value<String?>? hwid,
    Value<bool>? disableIpv6,
    Value<bool>? disableUdp,
    Value<bool>? fakeIp,
    Value<StandardDns>? standardDns,
    Value<String?>? connectedServerIds,
    Value<String?>? connectedProxy,
    Value<ConnectionMode>? connectionMode,
    Value<int>? proxyPort,
    Value<bool>? proxyAuth,
    Value<String?>? proxyLogin,
    Value<String?>? proxyPassword,
    Value<String?>? tlsFingerprint,
    Value<UpdateRouteChoice>? updateRoute,
    Value<String?>? updateProxy,
    Value<int?>? updateServerId,
    Value<int?>? updateBalancerProviderId,
    Value<bool>? updateAllProviders,
    Value<int?>? updateServerProviderId,
    Value<String?>? checkAddresses,
    Value<String?>? probeAddress,
    Value<bool>? backgroundWifiOnly,
    Value<bool>? desktopAdvanced,
    Value<String?>? serversTableColumnWidths,
    Value<String?>? inspectorColumnWidths,
    Value<bool>? favouritesFolded,
    Value<bool>? hotspotEnabled,
    Value<bool>? hotspotBlockWhileVpnOff,
    Value<String?>? hotspotName,
    Value<String?>? hotspotPassphrase,
    Value<HotspotBandChoice>? hotspotBand,
    Value<bool>? firstRunDone,
    Value<int>? notificationRationaleShownCount,
    Value<bool>? notificationRationaleDeclined,
    Value<bool>? appUpdateChecks,
    Value<bool?>? testVersions,
    Value<bool>? endingNotices,
    Value<bool>? announcementsEnabled,
    Value<DateTime?>? lastAppUpdateCheckAt,
    Value<String?>? appUpdateShownVersion,
    Value<bool>? startWithSystem,
    Value<bool>? connectOnLaunch,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      lightPalette: lightPalette ?? this.lightPalette,
      interfaceScale: interfaceScale ?? this.interfaceScale,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      localeCode: localeCode ?? this.localeCode,
      homeStyle: homeStyle ?? this.homeStyle,
      connectLook: connectLook ?? this.connectLook,
      engineMode: engineMode ?? this.engineMode,
      selectedServerId: selectedServerId ?? this.selectedServerId,
      selectedBalancerProviderId:
          selectedBalancerProviderId ?? this.selectedBalancerProviderId,
      selectedAllProviders: selectedAllProviders ?? this.selectedAllProviders,
      selectedFavourites: selectedFavourites ?? this.selectedFavourites,
      selectedServerFromFavourites:
          selectedServerFromFavourites ?? this.selectedServerFromFavourites,
      xrayBalancerStrategy: xrayBalancerStrategy ?? this.xrayBalancerStrategy,
      mihomoBalancerStrategy:
          mihomoBalancerStrategy ?? this.mihomoBalancerStrategy,
      catchAll: catchAll ?? this.catchAll,
      shareHwid: shareHwid ?? this.shareHwid,
      hwid: hwid ?? this.hwid,
      disableIpv6: disableIpv6 ?? this.disableIpv6,
      disableUdp: disableUdp ?? this.disableUdp,
      fakeIp: fakeIp ?? this.fakeIp,
      standardDns: standardDns ?? this.standardDns,
      connectedServerIds: connectedServerIds ?? this.connectedServerIds,
      connectedProxy: connectedProxy ?? this.connectedProxy,
      connectionMode: connectionMode ?? this.connectionMode,
      proxyPort: proxyPort ?? this.proxyPort,
      proxyAuth: proxyAuth ?? this.proxyAuth,
      proxyLogin: proxyLogin ?? this.proxyLogin,
      proxyPassword: proxyPassword ?? this.proxyPassword,
      tlsFingerprint: tlsFingerprint ?? this.tlsFingerprint,
      updateRoute: updateRoute ?? this.updateRoute,
      updateProxy: updateProxy ?? this.updateProxy,
      updateServerId: updateServerId ?? this.updateServerId,
      updateBalancerProviderId:
          updateBalancerProviderId ?? this.updateBalancerProviderId,
      updateAllProviders: updateAllProviders ?? this.updateAllProviders,
      updateServerProviderId:
          updateServerProviderId ?? this.updateServerProviderId,
      checkAddresses: checkAddresses ?? this.checkAddresses,
      probeAddress: probeAddress ?? this.probeAddress,
      backgroundWifiOnly: backgroundWifiOnly ?? this.backgroundWifiOnly,
      desktopAdvanced: desktopAdvanced ?? this.desktopAdvanced,
      serversTableColumnWidths:
          serversTableColumnWidths ?? this.serversTableColumnWidths,
      inspectorColumnWidths:
          inspectorColumnWidths ?? this.inspectorColumnWidths,
      favouritesFolded: favouritesFolded ?? this.favouritesFolded,
      hotspotEnabled: hotspotEnabled ?? this.hotspotEnabled,
      hotspotBlockWhileVpnOff:
          hotspotBlockWhileVpnOff ?? this.hotspotBlockWhileVpnOff,
      hotspotName: hotspotName ?? this.hotspotName,
      hotspotPassphrase: hotspotPassphrase ?? this.hotspotPassphrase,
      hotspotBand: hotspotBand ?? this.hotspotBand,
      firstRunDone: firstRunDone ?? this.firstRunDone,
      notificationRationaleShownCount:
          notificationRationaleShownCount ??
          this.notificationRationaleShownCount,
      notificationRationaleDeclined:
          notificationRationaleDeclined ?? this.notificationRationaleDeclined,
      appUpdateChecks: appUpdateChecks ?? this.appUpdateChecks,
      testVersions: testVersions ?? this.testVersions,
      endingNotices: endingNotices ?? this.endingNotices,
      announcementsEnabled: announcementsEnabled ?? this.announcementsEnabled,
      lastAppUpdateCheckAt: lastAppUpdateCheckAt ?? this.lastAppUpdateCheckAt,
      appUpdateShownVersion:
          appUpdateShownVersion ?? this.appUpdateShownVersion,
      startWithSystem: startWithSystem ?? this.startWithSystem,
      connectOnLaunch: connectOnLaunch ?? this.connectOnLaunch,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(
        $AppSettingsTable.$converterthemeMode.toSql(themeMode.value),
      );
    }
    if (lightPalette.present) {
      map['light_palette'] = Variable<String>(
        $AppSettingsTable.$converterlightPalette.toSql(lightPalette.value),
      );
    }
    if (interfaceScale.present) {
      map['interface_scale'] = Variable<double>(interfaceScale.value);
    }
    if (reduceMotion.present) {
      map['reduce_motion'] = Variable<bool>(reduceMotion.value);
    }
    if (localeCode.present) {
      map['locale_code'] = Variable<String>(localeCode.value);
    }
    if (homeStyle.present) {
      map['home_style'] = Variable<String>(
        $AppSettingsTable.$converterhomeStyle.toSql(homeStyle.value),
      );
    }
    if (connectLook.present) {
      map['connect_look'] = Variable<String>(
        $AppSettingsTable.$converterconnectLookn.toSql(connectLook.value),
      );
    }
    if (engineMode.present) {
      map['engine_mode'] = Variable<String>(
        $AppSettingsTable.$converterengineMode.toSql(engineMode.value),
      );
    }
    if (selectedServerId.present) {
      map['selected_server_id'] = Variable<int>(selectedServerId.value);
    }
    if (selectedBalancerProviderId.present) {
      map['selected_balancer_provider_id'] = Variable<int>(
        selectedBalancerProviderId.value,
      );
    }
    if (selectedAllProviders.present) {
      map['selected_all_providers'] = Variable<bool>(
        selectedAllProviders.value,
      );
    }
    if (selectedFavourites.present) {
      map['selected_favourites'] = Variable<bool>(selectedFavourites.value);
    }
    if (selectedServerFromFavourites.present) {
      map['selected_server_from_favourites'] = Variable<bool>(
        selectedServerFromFavourites.value,
      );
    }
    if (xrayBalancerStrategy.present) {
      map['balancer_strategy'] = Variable<String>(xrayBalancerStrategy.value);
    }
    if (mihomoBalancerStrategy.present) {
      map['mihomo_balancer_strategy'] = Variable<String>(
        mihomoBalancerStrategy.value,
      );
    }
    if (catchAll.present) {
      map['catch_all'] = Variable<String>(
        $AppSettingsTable.$convertercatchAll.toSql(catchAll.value),
      );
    }
    if (shareHwid.present) {
      map['share_hwid'] = Variable<bool>(shareHwid.value);
    }
    if (hwid.present) {
      map['hwid'] = Variable<String>(hwid.value);
    }
    if (disableIpv6.present) {
      map['disable_ipv6'] = Variable<bool>(disableIpv6.value);
    }
    if (disableUdp.present) {
      map['disable_udp'] = Variable<bool>(disableUdp.value);
    }
    if (fakeIp.present) {
      map['fake_ip'] = Variable<bool>(fakeIp.value);
    }
    if (standardDns.present) {
      map['standard_dns'] = Variable<String>(
        $AppSettingsTable.$converterstandardDns.toSql(standardDns.value),
      );
    }
    if (connectedServerIds.present) {
      map['connected_server_ids'] = Variable<String>(connectedServerIds.value);
    }
    if (connectedProxy.present) {
      map['connected_proxy'] = Variable<String>(connectedProxy.value);
    }
    if (connectionMode.present) {
      map['connection_mode'] = Variable<String>(
        $AppSettingsTable.$converterconnectionMode.toSql(connectionMode.value),
      );
    }
    if (proxyPort.present) {
      map['proxy_port'] = Variable<int>(proxyPort.value);
    }
    if (proxyAuth.present) {
      map['proxy_auth'] = Variable<bool>(proxyAuth.value);
    }
    if (proxyLogin.present) {
      map['proxy_login'] = Variable<String>(proxyLogin.value);
    }
    if (proxyPassword.present) {
      map['proxy_password'] = Variable<String>(proxyPassword.value);
    }
    if (tlsFingerprint.present) {
      map['tls_fingerprint'] = Variable<String>(tlsFingerprint.value);
    }
    if (updateRoute.present) {
      map['update_route'] = Variable<String>(
        $AppSettingsTable.$converterupdateRoute.toSql(updateRoute.value),
      );
    }
    if (updateProxy.present) {
      map['update_proxy'] = Variable<String>(updateProxy.value);
    }
    if (updateServerId.present) {
      map['update_server_id'] = Variable<int>(updateServerId.value);
    }
    if (updateBalancerProviderId.present) {
      map['update_balancer_provider_id'] = Variable<int>(
        updateBalancerProviderId.value,
      );
    }
    if (updateAllProviders.present) {
      map['update_all_providers'] = Variable<bool>(updateAllProviders.value);
    }
    if (updateServerProviderId.present) {
      map['update_server_provider_id'] = Variable<int>(
        updateServerProviderId.value,
      );
    }
    if (checkAddresses.present) {
      map['check_addresses'] = Variable<String>(checkAddresses.value);
    }
    if (probeAddress.present) {
      map['probe_address'] = Variable<String>(probeAddress.value);
    }
    if (backgroundWifiOnly.present) {
      map['background_wifi_only'] = Variable<bool>(backgroundWifiOnly.value);
    }
    if (desktopAdvanced.present) {
      map['desktop_advanced'] = Variable<bool>(desktopAdvanced.value);
    }
    if (serversTableColumnWidths.present) {
      map['servers_table_column_widths'] = Variable<String>(
        serversTableColumnWidths.value,
      );
    }
    if (inspectorColumnWidths.present) {
      map['inspector_column_widths'] = Variable<String>(
        inspectorColumnWidths.value,
      );
    }
    if (favouritesFolded.present) {
      map['favourites_folded'] = Variable<bool>(favouritesFolded.value);
    }
    if (hotspotEnabled.present) {
      map['hotspot_enabled'] = Variable<bool>(hotspotEnabled.value);
    }
    if (hotspotBlockWhileVpnOff.present) {
      map['hotspot_block_while_vpn_off'] = Variable<bool>(
        hotspotBlockWhileVpnOff.value,
      );
    }
    if (hotspotName.present) {
      map['hotspot_name'] = Variable<String>(hotspotName.value);
    }
    if (hotspotPassphrase.present) {
      map['hotspot_passphrase'] = Variable<String>(hotspotPassphrase.value);
    }
    if (hotspotBand.present) {
      map['hotspot_band'] = Variable<String>(
        $AppSettingsTable.$converterhotspotBand.toSql(hotspotBand.value),
      );
    }
    if (firstRunDone.present) {
      map['first_run_done'] = Variable<bool>(firstRunDone.value);
    }
    if (notificationRationaleShownCount.present) {
      map['notification_rationale_shown_count'] = Variable<int>(
        notificationRationaleShownCount.value,
      );
    }
    if (notificationRationaleDeclined.present) {
      map['notification_rationale_declined'] = Variable<bool>(
        notificationRationaleDeclined.value,
      );
    }
    if (appUpdateChecks.present) {
      map['app_update_checks'] = Variable<bool>(appUpdateChecks.value);
    }
    if (testVersions.present) {
      map['test_versions'] = Variable<bool>(testVersions.value);
    }
    if (endingNotices.present) {
      map['ending_notices'] = Variable<bool>(endingNotices.value);
    }
    if (announcementsEnabled.present) {
      map['announcements_enabled'] = Variable<bool>(announcementsEnabled.value);
    }
    if (lastAppUpdateCheckAt.present) {
      map['last_app_update_check_at'] = Variable<DateTime>(
        lastAppUpdateCheckAt.value,
      );
    }
    if (appUpdateShownVersion.present) {
      map['app_update_shown_version'] = Variable<String>(
        appUpdateShownVersion.value,
      );
    }
    if (startWithSystem.present) {
      map['start_with_system'] = Variable<bool>(startWithSystem.value);
    }
    if (connectOnLaunch.present) {
      map['connect_on_launch'] = Variable<bool>(connectOnLaunch.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('lightPalette: $lightPalette, ')
          ..write('interfaceScale: $interfaceScale, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('localeCode: $localeCode, ')
          ..write('homeStyle: $homeStyle, ')
          ..write('connectLook: $connectLook, ')
          ..write('engineMode: $engineMode, ')
          ..write('selectedServerId: $selectedServerId, ')
          ..write('selectedBalancerProviderId: $selectedBalancerProviderId, ')
          ..write('selectedAllProviders: $selectedAllProviders, ')
          ..write('selectedFavourites: $selectedFavourites, ')
          ..write(
            'selectedServerFromFavourites: $selectedServerFromFavourites, ',
          )
          ..write('xrayBalancerStrategy: $xrayBalancerStrategy, ')
          ..write('mihomoBalancerStrategy: $mihomoBalancerStrategy, ')
          ..write('catchAll: $catchAll, ')
          ..write('shareHwid: $shareHwid, ')
          ..write('hwid: $hwid, ')
          ..write('disableIpv6: $disableIpv6, ')
          ..write('disableUdp: $disableUdp, ')
          ..write('fakeIp: $fakeIp, ')
          ..write('standardDns: $standardDns, ')
          ..write('connectedServerIds: $connectedServerIds, ')
          ..write('connectedProxy: $connectedProxy, ')
          ..write('connectionMode: $connectionMode, ')
          ..write('proxyPort: $proxyPort, ')
          ..write('proxyAuth: $proxyAuth, ')
          ..write('proxyLogin: $proxyLogin, ')
          ..write('proxyPassword: $proxyPassword, ')
          ..write('tlsFingerprint: $tlsFingerprint, ')
          ..write('updateRoute: $updateRoute, ')
          ..write('updateProxy: $updateProxy, ')
          ..write('updateServerId: $updateServerId, ')
          ..write('updateBalancerProviderId: $updateBalancerProviderId, ')
          ..write('updateAllProviders: $updateAllProviders, ')
          ..write('updateServerProviderId: $updateServerProviderId, ')
          ..write('checkAddresses: $checkAddresses, ')
          ..write('probeAddress: $probeAddress, ')
          ..write('backgroundWifiOnly: $backgroundWifiOnly, ')
          ..write('desktopAdvanced: $desktopAdvanced, ')
          ..write('serversTableColumnWidths: $serversTableColumnWidths, ')
          ..write('inspectorColumnWidths: $inspectorColumnWidths, ')
          ..write('favouritesFolded: $favouritesFolded, ')
          ..write('hotspotEnabled: $hotspotEnabled, ')
          ..write('hotspotBlockWhileVpnOff: $hotspotBlockWhileVpnOff, ')
          ..write('hotspotName: $hotspotName, ')
          ..write('hotspotPassphrase: $hotspotPassphrase, ')
          ..write('hotspotBand: $hotspotBand, ')
          ..write('firstRunDone: $firstRunDone, ')
          ..write(
            'notificationRationaleShownCount: $notificationRationaleShownCount, ',
          )
          ..write(
            'notificationRationaleDeclined: $notificationRationaleDeclined, ',
          )
          ..write('appUpdateChecks: $appUpdateChecks, ')
          ..write('testVersions: $testVersions, ')
          ..write('endingNotices: $endingNotices, ')
          ..write('announcementsEnabled: $announcementsEnabled, ')
          ..write('lastAppUpdateCheckAt: $lastAppUpdateCheckAt, ')
          ..write('appUpdateShownVersion: $appUpdateShownVersion, ')
          ..write('startWithSystem: $startWithSystem, ')
          ..write('connectOnLaunch: $connectOnLaunch')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, Subscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<int> providerId = GeneratedColumn<int>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fallbackUrlMeta = const VerificationMeta(
    'fallbackUrl',
  );
  @override
  late final GeneratedColumn<String> fallbackUrl = GeneratedColumn<String>(
    'fallback_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moveUrlMeta = const VerificationMeta(
    'moveUrl',
  );
  @override
  late final GeneratedColumn<String> moveUrl = GeneratedColumn<String>(
    'move_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _autoroutingUrlMeta = const VerificationMeta(
    'autoroutingUrl',
  );
  @override
  late final GeneratedColumn<String> autoroutingUrl = GeneratedColumn<String>(
    'autorouting_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<String> lastModified = GeneratedColumn<String>(
    'last_modified',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updateIntervalHoursMeta =
      const VerificationMeta('updateIntervalHours');
  @override
  late final GeneratedColumn<int> updateIntervalHours = GeneratedColumn<int>(
    'update_interval_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refreshIntervalHoursMeta =
      const VerificationMeta('refreshIntervalHours');
  @override
  late final GeneratedColumn<int> refreshIntervalHours = GeneratedColumn<int>(
    'refresh_interval_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastFetchAtMeta = const VerificationMeta(
    'lastFetchAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastFetchAt = GeneratedColumn<DateTime>(
    'last_fetch_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessAtMeta = const VerificationMeta(
    'lastSuccessAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSuccessAt =
      GeneratedColumn<DateTime>(
        'last_success_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SubscriptionState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('ok'),
      ).withConverter<SubscriptionState>($SubscriptionsTable.$converterstate);
  @override
  late final GeneratedColumnWithTypeConverter<RefusalReason?, String>
  keptListReason = GeneratedColumn<String>(
    'kept_list_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<RefusalReason?>(
    $SubscriptionsTable.$converterkeptListReasonn,
  );
  static const VerificationMeta _refusalExpiresAtMeta = const VerificationMeta(
    'refusalExpiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> refusalExpiresAt =
      GeneratedColumn<DateTime>(
        'refusal_expires_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _refusalRefillAtMeta = const VerificationMeta(
    'refusalRefillAt',
  );
  @override
  late final GeneratedColumn<DateTime> refusalRefillAt =
      GeneratedColumn<DateTime>(
        'refusal_refill_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _supportUrlMeta = const VerificationMeta(
    'supportUrl',
  );
  @override
  late final GeneratedColumn<String> supportUrl = GeneratedColumn<String>(
    'support_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _webPageUrlMeta = const VerificationMeta(
    'webPageUrl',
  );
  @override
  late final GeneratedColumn<String> webPageUrl = GeneratedColumn<String>(
    'web_page_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trafficUpMeta = const VerificationMeta(
    'trafficUp',
  );
  @override
  late final GeneratedColumn<int> trafficUp = GeneratedColumn<int>(
    'traffic_up',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trafficDownMeta = const VerificationMeta(
    'trafficDown',
  );
  @override
  late final GeneratedColumn<int> trafficDown = GeneratedColumn<int>(
    'traffic_down',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trafficTotalMeta = const VerificationMeta(
    'trafficTotal',
  );
  @override
  late final GeneratedColumn<int> trafficTotal = GeneratedColumn<int>(
    'traffic_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refillAtMeta = const VerificationMeta(
    'refillAt',
  );
  @override
  late final GeneratedColumn<DateTime> refillAt = GeneratedColumn<DateTime>(
    'refill_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hideTrafficMeta = const VerificationMeta(
    'hideTraffic',
  );
  @override
  late final GeneratedColumn<bool> hideTraffic = GeneratedColumn<bool>(
    'hide_traffic',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hide_traffic" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _announceEnabledMeta = const VerificationMeta(
    'announceEnabled',
  );
  @override
  late final GeneratedColumn<bool> announceEnabled = GeneratedColumn<bool>(
    'announce_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("announce_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _expiresAtSeenAtMeta = const VerificationMeta(
    'expiresAtSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAtSeenAt =
      GeneratedColumn<DateTime>(
        'expires_at_seen_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    providerId,
    url,
    fallbackUrl,
    moveUrl,
    revision,
    autoroutingUrl,
    etag,
    lastModified,
    updateIntervalHours,
    refreshIntervalHours,
    lastFetchAt,
    lastSuccessAt,
    state,
    keptListReason,
    refusalExpiresAt,
    refusalRefillAt,
    supportUrl,
    webPageUrl,
    trafficUp,
    trafficDown,
    trafficTotal,
    expiresAt,
    refillAt,
    hideTraffic,
    announceEnabled,
    expiresAtSeenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subscription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('fallback_url')) {
      context.handle(
        _fallbackUrlMeta,
        fallbackUrl.isAcceptableOrUnknown(
          data['fallback_url']!,
          _fallbackUrlMeta,
        ),
      );
    }
    if (data.containsKey('move_url')) {
      context.handle(
        _moveUrlMeta,
        moveUrl.isAcceptableOrUnknown(data['move_url']!, _moveUrlMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('autorouting_url')) {
      context.handle(
        _autoroutingUrlMeta,
        autoroutingUrl.isAcceptableOrUnknown(
          data['autorouting_url']!,
          _autoroutingUrlMeta,
        ),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    }
    if (data.containsKey('update_interval_hours')) {
      context.handle(
        _updateIntervalHoursMeta,
        updateIntervalHours.isAcceptableOrUnknown(
          data['update_interval_hours']!,
          _updateIntervalHoursMeta,
        ),
      );
    }
    if (data.containsKey('refresh_interval_hours')) {
      context.handle(
        _refreshIntervalHoursMeta,
        refreshIntervalHours.isAcceptableOrUnknown(
          data['refresh_interval_hours']!,
          _refreshIntervalHoursMeta,
        ),
      );
    }
    if (data.containsKey('last_fetch_at')) {
      context.handle(
        _lastFetchAtMeta,
        lastFetchAt.isAcceptableOrUnknown(
          data['last_fetch_at']!,
          _lastFetchAtMeta,
        ),
      );
    }
    if (data.containsKey('last_success_at')) {
      context.handle(
        _lastSuccessAtMeta,
        lastSuccessAt.isAcceptableOrUnknown(
          data['last_success_at']!,
          _lastSuccessAtMeta,
        ),
      );
    }
    if (data.containsKey('refusal_expires_at')) {
      context.handle(
        _refusalExpiresAtMeta,
        refusalExpiresAt.isAcceptableOrUnknown(
          data['refusal_expires_at']!,
          _refusalExpiresAtMeta,
        ),
      );
    }
    if (data.containsKey('refusal_refill_at')) {
      context.handle(
        _refusalRefillAtMeta,
        refusalRefillAt.isAcceptableOrUnknown(
          data['refusal_refill_at']!,
          _refusalRefillAtMeta,
        ),
      );
    }
    if (data.containsKey('support_url')) {
      context.handle(
        _supportUrlMeta,
        supportUrl.isAcceptableOrUnknown(data['support_url']!, _supportUrlMeta),
      );
    }
    if (data.containsKey('web_page_url')) {
      context.handle(
        _webPageUrlMeta,
        webPageUrl.isAcceptableOrUnknown(
          data['web_page_url']!,
          _webPageUrlMeta,
        ),
      );
    }
    if (data.containsKey('traffic_up')) {
      context.handle(
        _trafficUpMeta,
        trafficUp.isAcceptableOrUnknown(data['traffic_up']!, _trafficUpMeta),
      );
    }
    if (data.containsKey('traffic_down')) {
      context.handle(
        _trafficDownMeta,
        trafficDown.isAcceptableOrUnknown(
          data['traffic_down']!,
          _trafficDownMeta,
        ),
      );
    }
    if (data.containsKey('traffic_total')) {
      context.handle(
        _trafficTotalMeta,
        trafficTotal.isAcceptableOrUnknown(
          data['traffic_total']!,
          _trafficTotalMeta,
        ),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('refill_at')) {
      context.handle(
        _refillAtMeta,
        refillAt.isAcceptableOrUnknown(data['refill_at']!, _refillAtMeta),
      );
    }
    if (data.containsKey('hide_traffic')) {
      context.handle(
        _hideTrafficMeta,
        hideTraffic.isAcceptableOrUnknown(
          data['hide_traffic']!,
          _hideTrafficMeta,
        ),
      );
    }
    if (data.containsKey('announce_enabled')) {
      context.handle(
        _announceEnabledMeta,
        announceEnabled.isAcceptableOrUnknown(
          data['announce_enabled']!,
          _announceEnabledMeta,
        ),
      );
    }
    if (data.containsKey('expires_at_seen_at')) {
      context.handle(
        _expiresAtSeenAtMeta,
        expiresAtSeenAt.isAcceptableOrUnknown(
          data['expires_at_seen_at']!,
          _expiresAtSeenAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {providerId};
  @override
  Subscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subscription(
      providerId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}provider_id'],
          )!,
      url:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}url'],
          )!,
      fallbackUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fallback_url'],
      ),
      moveUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}move_url'],
      ),
      revision:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}revision'],
          )!,
      autoroutingUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autorouting_url'],
      ),
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_modified'],
      ),
      updateIntervalHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}update_interval_hours'],
      ),
      refreshIntervalHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refresh_interval_hours'],
      ),
      lastFetchAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_fetch_at'],
      ),
      lastSuccessAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_success_at'],
      ),
      state: $SubscriptionsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      keptListReason: $SubscriptionsTable.$converterkeptListReasonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kept_list_reason'],
        ),
      ),
      refusalExpiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refusal_expires_at'],
      ),
      refusalRefillAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refusal_refill_at'],
      ),
      supportUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}support_url'],
      ),
      webPageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}web_page_url'],
      ),
      trafficUp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}traffic_up'],
      ),
      trafficDown: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}traffic_down'],
      ),
      trafficTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}traffic_total'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      refillAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refill_at'],
      ),
      hideTraffic:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}hide_traffic'],
          )!,
      announceEnabled:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}announce_enabled'],
          )!,
      expiresAtSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at_seen_at'],
      ),
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SubscriptionState, String, String> $converterstate =
      const EnumNameConverter<SubscriptionState>(SubscriptionState.values);
  static JsonTypeConverter2<RefusalReason, String, String>
  $converterkeptListReason = const EnumNameConverter<RefusalReason>(
    RefusalReason.values,
  );
  static JsonTypeConverter2<RefusalReason?, String?, String?>
  $converterkeptListReasonn = JsonTypeConverter2.asNullable(
    $converterkeptListReason,
  );
}

class Subscription extends DataClass implements Insertable<Subscription> {
  final int providerId;
  final String url;
  final String? fallbackUrl;
  final String? moveUrl;
  final int revision;

  /// The `autorouting` address the last response named, kept to be shown and to
  /// be read again when the subscription answers `304`. Null once a response
  /// names none.
  final String? autoroutingUrl;

  /// Both validators are stored exactly as the server sent them — an ETag keeps
  /// its quotes and any weak prefix — because they go back on the wire
  /// unchanged and any normalisation makes the conditional request miss.
  final String? etag;
  final String? lastModified;

  /// The cadence the provider asked for with `profile-update-interval`, as the
  /// last response named it.
  final int? updateIntervalHours;

  /// The user's own cadence, [RefreshInterval.hours]. Null is Auto: the
  /// provider's [updateIntervalHours], or `defaultRefreshInterval` when it names
  /// none.
  final int? refreshIntervalHours;
  final DateTime? lastFetchAt;
  final DateTime? lastSuccessAt;
  final SubscriptionState state;
  final RefusalReason? keptListReason;
  final DateTime? refusalExpiresAt;
  final DateTime? refusalRefillAt;
  final String? supportUrl;
  final String? webPageUrl;
  final int? trafficUp;
  final int? trafficDown;
  final int? trafficTotal;
  final DateTime? expiresAt;
  final DateTime? refillAt;
  final bool hideTraffic;

  /// The user's switch for this provider's announcement. It is theirs, so no
  /// response writes it.
  final bool announceEnabled;

  /// Read by nothing.
  final DateTime? expiresAtSeenAt;
  const Subscription({
    required this.providerId,
    required this.url,
    this.fallbackUrl,
    this.moveUrl,
    required this.revision,
    this.autoroutingUrl,
    this.etag,
    this.lastModified,
    this.updateIntervalHours,
    this.refreshIntervalHours,
    this.lastFetchAt,
    this.lastSuccessAt,
    required this.state,
    this.keptListReason,
    this.refusalExpiresAt,
    this.refusalRefillAt,
    this.supportUrl,
    this.webPageUrl,
    this.trafficUp,
    this.trafficDown,
    this.trafficTotal,
    this.expiresAt,
    this.refillAt,
    required this.hideTraffic,
    required this.announceEnabled,
    this.expiresAtSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['provider_id'] = Variable<int>(providerId);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || fallbackUrl != null) {
      map['fallback_url'] = Variable<String>(fallbackUrl);
    }
    if (!nullToAbsent || moveUrl != null) {
      map['move_url'] = Variable<String>(moveUrl);
    }
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || autoroutingUrl != null) {
      map['autorouting_url'] = Variable<String>(autoroutingUrl);
    }
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastModified != null) {
      map['last_modified'] = Variable<String>(lastModified);
    }
    if (!nullToAbsent || updateIntervalHours != null) {
      map['update_interval_hours'] = Variable<int>(updateIntervalHours);
    }
    if (!nullToAbsent || refreshIntervalHours != null) {
      map['refresh_interval_hours'] = Variable<int>(refreshIntervalHours);
    }
    if (!nullToAbsent || lastFetchAt != null) {
      map['last_fetch_at'] = Variable<DateTime>(lastFetchAt);
    }
    if (!nullToAbsent || lastSuccessAt != null) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt);
    }
    {
      map['state'] = Variable<String>(
        $SubscriptionsTable.$converterstate.toSql(state),
      );
    }
    if (!nullToAbsent || keptListReason != null) {
      map['kept_list_reason'] = Variable<String>(
        $SubscriptionsTable.$converterkeptListReasonn.toSql(keptListReason),
      );
    }
    if (!nullToAbsent || refusalExpiresAt != null) {
      map['refusal_expires_at'] = Variable<DateTime>(refusalExpiresAt);
    }
    if (!nullToAbsent || refusalRefillAt != null) {
      map['refusal_refill_at'] = Variable<DateTime>(refusalRefillAt);
    }
    if (!nullToAbsent || supportUrl != null) {
      map['support_url'] = Variable<String>(supportUrl);
    }
    if (!nullToAbsent || webPageUrl != null) {
      map['web_page_url'] = Variable<String>(webPageUrl);
    }
    if (!nullToAbsent || trafficUp != null) {
      map['traffic_up'] = Variable<int>(trafficUp);
    }
    if (!nullToAbsent || trafficDown != null) {
      map['traffic_down'] = Variable<int>(trafficDown);
    }
    if (!nullToAbsent || trafficTotal != null) {
      map['traffic_total'] = Variable<int>(trafficTotal);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    if (!nullToAbsent || refillAt != null) {
      map['refill_at'] = Variable<DateTime>(refillAt);
    }
    map['hide_traffic'] = Variable<bool>(hideTraffic);
    map['announce_enabled'] = Variable<bool>(announceEnabled);
    if (!nullToAbsent || expiresAtSeenAt != null) {
      map['expires_at_seen_at'] = Variable<DateTime>(expiresAtSeenAt);
    }
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      providerId: Value(providerId),
      url: Value(url),
      fallbackUrl:
          fallbackUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(fallbackUrl),
      moveUrl:
          moveUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(moveUrl),
      revision: Value(revision),
      autoroutingUrl:
          autoroutingUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(autoroutingUrl),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastModified:
          lastModified == null && nullToAbsent
              ? const Value.absent()
              : Value(lastModified),
      updateIntervalHours:
          updateIntervalHours == null && nullToAbsent
              ? const Value.absent()
              : Value(updateIntervalHours),
      refreshIntervalHours:
          refreshIntervalHours == null && nullToAbsent
              ? const Value.absent()
              : Value(refreshIntervalHours),
      lastFetchAt:
          lastFetchAt == null && nullToAbsent
              ? const Value.absent()
              : Value(lastFetchAt),
      lastSuccessAt:
          lastSuccessAt == null && nullToAbsent
              ? const Value.absent()
              : Value(lastSuccessAt),
      state: Value(state),
      keptListReason:
          keptListReason == null && nullToAbsent
              ? const Value.absent()
              : Value(keptListReason),
      refusalExpiresAt:
          refusalExpiresAt == null && nullToAbsent
              ? const Value.absent()
              : Value(refusalExpiresAt),
      refusalRefillAt:
          refusalRefillAt == null && nullToAbsent
              ? const Value.absent()
              : Value(refusalRefillAt),
      supportUrl:
          supportUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(supportUrl),
      webPageUrl:
          webPageUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(webPageUrl),
      trafficUp:
          trafficUp == null && nullToAbsent
              ? const Value.absent()
              : Value(trafficUp),
      trafficDown:
          trafficDown == null && nullToAbsent
              ? const Value.absent()
              : Value(trafficDown),
      trafficTotal:
          trafficTotal == null && nullToAbsent
              ? const Value.absent()
              : Value(trafficTotal),
      expiresAt:
          expiresAt == null && nullToAbsent
              ? const Value.absent()
              : Value(expiresAt),
      refillAt:
          refillAt == null && nullToAbsent
              ? const Value.absent()
              : Value(refillAt),
      hideTraffic: Value(hideTraffic),
      announceEnabled: Value(announceEnabled),
      expiresAtSeenAt:
          expiresAtSeenAt == null && nullToAbsent
              ? const Value.absent()
              : Value(expiresAtSeenAt),
    );
  }

  factory Subscription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subscription(
      providerId: serializer.fromJson<int>(json['providerId']),
      url: serializer.fromJson<String>(json['url']),
      fallbackUrl: serializer.fromJson<String?>(json['fallbackUrl']),
      moveUrl: serializer.fromJson<String?>(json['moveUrl']),
      revision: serializer.fromJson<int>(json['revision']),
      autoroutingUrl: serializer.fromJson<String?>(json['autoroutingUrl']),
      etag: serializer.fromJson<String?>(json['etag']),
      lastModified: serializer.fromJson<String?>(json['lastModified']),
      updateIntervalHours: serializer.fromJson<int?>(
        json['updateIntervalHours'],
      ),
      refreshIntervalHours: serializer.fromJson<int?>(
        json['refreshIntervalHours'],
      ),
      lastFetchAt: serializer.fromJson<DateTime?>(json['lastFetchAt']),
      lastSuccessAt: serializer.fromJson<DateTime?>(json['lastSuccessAt']),
      state: $SubscriptionsTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      keptListReason: $SubscriptionsTable.$converterkeptListReasonn.fromJson(
        serializer.fromJson<String?>(json['keptListReason']),
      ),
      refusalExpiresAt: serializer.fromJson<DateTime?>(
        json['refusalExpiresAt'],
      ),
      refusalRefillAt: serializer.fromJson<DateTime?>(json['refusalRefillAt']),
      supportUrl: serializer.fromJson<String?>(json['supportUrl']),
      webPageUrl: serializer.fromJson<String?>(json['webPageUrl']),
      trafficUp: serializer.fromJson<int?>(json['trafficUp']),
      trafficDown: serializer.fromJson<int?>(json['trafficDown']),
      trafficTotal: serializer.fromJson<int?>(json['trafficTotal']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      refillAt: serializer.fromJson<DateTime?>(json['refillAt']),
      hideTraffic: serializer.fromJson<bool>(json['hideTraffic']),
      announceEnabled: serializer.fromJson<bool>(json['announceEnabled']),
      expiresAtSeenAt: serializer.fromJson<DateTime?>(json['expiresAtSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'providerId': serializer.toJson<int>(providerId),
      'url': serializer.toJson<String>(url),
      'fallbackUrl': serializer.toJson<String?>(fallbackUrl),
      'moveUrl': serializer.toJson<String?>(moveUrl),
      'revision': serializer.toJson<int>(revision),
      'autoroutingUrl': serializer.toJson<String?>(autoroutingUrl),
      'etag': serializer.toJson<String?>(etag),
      'lastModified': serializer.toJson<String?>(lastModified),
      'updateIntervalHours': serializer.toJson<int?>(updateIntervalHours),
      'refreshIntervalHours': serializer.toJson<int?>(refreshIntervalHours),
      'lastFetchAt': serializer.toJson<DateTime?>(lastFetchAt),
      'lastSuccessAt': serializer.toJson<DateTime?>(lastSuccessAt),
      'state': serializer.toJson<String>(
        $SubscriptionsTable.$converterstate.toJson(state),
      ),
      'keptListReason': serializer.toJson<String?>(
        $SubscriptionsTable.$converterkeptListReasonn.toJson(keptListReason),
      ),
      'refusalExpiresAt': serializer.toJson<DateTime?>(refusalExpiresAt),
      'refusalRefillAt': serializer.toJson<DateTime?>(refusalRefillAt),
      'supportUrl': serializer.toJson<String?>(supportUrl),
      'webPageUrl': serializer.toJson<String?>(webPageUrl),
      'trafficUp': serializer.toJson<int?>(trafficUp),
      'trafficDown': serializer.toJson<int?>(trafficDown),
      'trafficTotal': serializer.toJson<int?>(trafficTotal),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'refillAt': serializer.toJson<DateTime?>(refillAt),
      'hideTraffic': serializer.toJson<bool>(hideTraffic),
      'announceEnabled': serializer.toJson<bool>(announceEnabled),
      'expiresAtSeenAt': serializer.toJson<DateTime?>(expiresAtSeenAt),
    };
  }

  Subscription copyWith({
    int? providerId,
    String? url,
    Value<String?> fallbackUrl = const Value.absent(),
    Value<String?> moveUrl = const Value.absent(),
    int? revision,
    Value<String?> autoroutingUrl = const Value.absent(),
    Value<String?> etag = const Value.absent(),
    Value<String?> lastModified = const Value.absent(),
    Value<int?> updateIntervalHours = const Value.absent(),
    Value<int?> refreshIntervalHours = const Value.absent(),
    Value<DateTime?> lastFetchAt = const Value.absent(),
    Value<DateTime?> lastSuccessAt = const Value.absent(),
    SubscriptionState? state,
    Value<RefusalReason?> keptListReason = const Value.absent(),
    Value<DateTime?> refusalExpiresAt = const Value.absent(),
    Value<DateTime?> refusalRefillAt = const Value.absent(),
    Value<String?> supportUrl = const Value.absent(),
    Value<String?> webPageUrl = const Value.absent(),
    Value<int?> trafficUp = const Value.absent(),
    Value<int?> trafficDown = const Value.absent(),
    Value<int?> trafficTotal = const Value.absent(),
    Value<DateTime?> expiresAt = const Value.absent(),
    Value<DateTime?> refillAt = const Value.absent(),
    bool? hideTraffic,
    bool? announceEnabled,
    Value<DateTime?> expiresAtSeenAt = const Value.absent(),
  }) => Subscription(
    providerId: providerId ?? this.providerId,
    url: url ?? this.url,
    fallbackUrl: fallbackUrl.present ? fallbackUrl.value : this.fallbackUrl,
    moveUrl: moveUrl.present ? moveUrl.value : this.moveUrl,
    revision: revision ?? this.revision,
    autoroutingUrl:
        autoroutingUrl.present ? autoroutingUrl.value : this.autoroutingUrl,
    etag: etag.present ? etag.value : this.etag,
    lastModified: lastModified.present ? lastModified.value : this.lastModified,
    updateIntervalHours:
        updateIntervalHours.present
            ? updateIntervalHours.value
            : this.updateIntervalHours,
    refreshIntervalHours:
        refreshIntervalHours.present
            ? refreshIntervalHours.value
            : this.refreshIntervalHours,
    lastFetchAt: lastFetchAt.present ? lastFetchAt.value : this.lastFetchAt,
    lastSuccessAt:
        lastSuccessAt.present ? lastSuccessAt.value : this.lastSuccessAt,
    state: state ?? this.state,
    keptListReason:
        keptListReason.present ? keptListReason.value : this.keptListReason,
    refusalExpiresAt:
        refusalExpiresAt.present
            ? refusalExpiresAt.value
            : this.refusalExpiresAt,
    refusalRefillAt:
        refusalRefillAt.present ? refusalRefillAt.value : this.refusalRefillAt,
    supportUrl: supportUrl.present ? supportUrl.value : this.supportUrl,
    webPageUrl: webPageUrl.present ? webPageUrl.value : this.webPageUrl,
    trafficUp: trafficUp.present ? trafficUp.value : this.trafficUp,
    trafficDown: trafficDown.present ? trafficDown.value : this.trafficDown,
    trafficTotal: trafficTotal.present ? trafficTotal.value : this.trafficTotal,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    refillAt: refillAt.present ? refillAt.value : this.refillAt,
    hideTraffic: hideTraffic ?? this.hideTraffic,
    announceEnabled: announceEnabled ?? this.announceEnabled,
    expiresAtSeenAt:
        expiresAtSeenAt.present ? expiresAtSeenAt.value : this.expiresAtSeenAt,
  );
  Subscription copyWithCompanion(SubscriptionsCompanion data) {
    return Subscription(
      providerId:
          data.providerId.present ? data.providerId.value : this.providerId,
      url: data.url.present ? data.url.value : this.url,
      fallbackUrl:
          data.fallbackUrl.present ? data.fallbackUrl.value : this.fallbackUrl,
      moveUrl: data.moveUrl.present ? data.moveUrl.value : this.moveUrl,
      revision: data.revision.present ? data.revision.value : this.revision,
      autoroutingUrl:
          data.autoroutingUrl.present
              ? data.autoroutingUrl.value
              : this.autoroutingUrl,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastModified:
          data.lastModified.present
              ? data.lastModified.value
              : this.lastModified,
      updateIntervalHours:
          data.updateIntervalHours.present
              ? data.updateIntervalHours.value
              : this.updateIntervalHours,
      refreshIntervalHours:
          data.refreshIntervalHours.present
              ? data.refreshIntervalHours.value
              : this.refreshIntervalHours,
      lastFetchAt:
          data.lastFetchAt.present ? data.lastFetchAt.value : this.lastFetchAt,
      lastSuccessAt:
          data.lastSuccessAt.present
              ? data.lastSuccessAt.value
              : this.lastSuccessAt,
      state: data.state.present ? data.state.value : this.state,
      keptListReason:
          data.keptListReason.present
              ? data.keptListReason.value
              : this.keptListReason,
      refusalExpiresAt:
          data.refusalExpiresAt.present
              ? data.refusalExpiresAt.value
              : this.refusalExpiresAt,
      refusalRefillAt:
          data.refusalRefillAt.present
              ? data.refusalRefillAt.value
              : this.refusalRefillAt,
      supportUrl:
          data.supportUrl.present ? data.supportUrl.value : this.supportUrl,
      webPageUrl:
          data.webPageUrl.present ? data.webPageUrl.value : this.webPageUrl,
      trafficUp: data.trafficUp.present ? data.trafficUp.value : this.trafficUp,
      trafficDown:
          data.trafficDown.present ? data.trafficDown.value : this.trafficDown,
      trafficTotal:
          data.trafficTotal.present
              ? data.trafficTotal.value
              : this.trafficTotal,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      refillAt: data.refillAt.present ? data.refillAt.value : this.refillAt,
      hideTraffic:
          data.hideTraffic.present ? data.hideTraffic.value : this.hideTraffic,
      announceEnabled:
          data.announceEnabled.present
              ? data.announceEnabled.value
              : this.announceEnabled,
      expiresAtSeenAt:
          data.expiresAtSeenAt.present
              ? data.expiresAtSeenAt.value
              : this.expiresAtSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subscription(')
          ..write('providerId: $providerId, ')
          ..write('url: $url, ')
          ..write('fallbackUrl: $fallbackUrl, ')
          ..write('moveUrl: $moveUrl, ')
          ..write('revision: $revision, ')
          ..write('autoroutingUrl: $autoroutingUrl, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('updateIntervalHours: $updateIntervalHours, ')
          ..write('refreshIntervalHours: $refreshIntervalHours, ')
          ..write('lastFetchAt: $lastFetchAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('state: $state, ')
          ..write('keptListReason: $keptListReason, ')
          ..write('refusalExpiresAt: $refusalExpiresAt, ')
          ..write('refusalRefillAt: $refusalRefillAt, ')
          ..write('supportUrl: $supportUrl, ')
          ..write('webPageUrl: $webPageUrl, ')
          ..write('trafficUp: $trafficUp, ')
          ..write('trafficDown: $trafficDown, ')
          ..write('trafficTotal: $trafficTotal, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('refillAt: $refillAt, ')
          ..write('hideTraffic: $hideTraffic, ')
          ..write('announceEnabled: $announceEnabled, ')
          ..write('expiresAtSeenAt: $expiresAtSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    providerId,
    url,
    fallbackUrl,
    moveUrl,
    revision,
    autoroutingUrl,
    etag,
    lastModified,
    updateIntervalHours,
    refreshIntervalHours,
    lastFetchAt,
    lastSuccessAt,
    state,
    keptListReason,
    refusalExpiresAt,
    refusalRefillAt,
    supportUrl,
    webPageUrl,
    trafficUp,
    trafficDown,
    trafficTotal,
    expiresAt,
    refillAt,
    hideTraffic,
    announceEnabled,
    expiresAtSeenAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subscription &&
          other.providerId == this.providerId &&
          other.url == this.url &&
          other.fallbackUrl == this.fallbackUrl &&
          other.moveUrl == this.moveUrl &&
          other.revision == this.revision &&
          other.autoroutingUrl == this.autoroutingUrl &&
          other.etag == this.etag &&
          other.lastModified == this.lastModified &&
          other.updateIntervalHours == this.updateIntervalHours &&
          other.refreshIntervalHours == this.refreshIntervalHours &&
          other.lastFetchAt == this.lastFetchAt &&
          other.lastSuccessAt == this.lastSuccessAt &&
          other.state == this.state &&
          other.keptListReason == this.keptListReason &&
          other.refusalExpiresAt == this.refusalExpiresAt &&
          other.refusalRefillAt == this.refusalRefillAt &&
          other.supportUrl == this.supportUrl &&
          other.webPageUrl == this.webPageUrl &&
          other.trafficUp == this.trafficUp &&
          other.trafficDown == this.trafficDown &&
          other.trafficTotal == this.trafficTotal &&
          other.expiresAt == this.expiresAt &&
          other.refillAt == this.refillAt &&
          other.hideTraffic == this.hideTraffic &&
          other.announceEnabled == this.announceEnabled &&
          other.expiresAtSeenAt == this.expiresAtSeenAt);
}

class SubscriptionsCompanion extends UpdateCompanion<Subscription> {
  final Value<int> providerId;
  final Value<String> url;
  final Value<String?> fallbackUrl;
  final Value<String?> moveUrl;
  final Value<int> revision;
  final Value<String?> autoroutingUrl;
  final Value<String?> etag;
  final Value<String?> lastModified;
  final Value<int?> updateIntervalHours;
  final Value<int?> refreshIntervalHours;
  final Value<DateTime?> lastFetchAt;
  final Value<DateTime?> lastSuccessAt;
  final Value<SubscriptionState> state;
  final Value<RefusalReason?> keptListReason;
  final Value<DateTime?> refusalExpiresAt;
  final Value<DateTime?> refusalRefillAt;
  final Value<String?> supportUrl;
  final Value<String?> webPageUrl;
  final Value<int?> trafficUp;
  final Value<int?> trafficDown;
  final Value<int?> trafficTotal;
  final Value<DateTime?> expiresAt;
  final Value<DateTime?> refillAt;
  final Value<bool> hideTraffic;
  final Value<bool> announceEnabled;
  final Value<DateTime?> expiresAtSeenAt;
  const SubscriptionsCompanion({
    this.providerId = const Value.absent(),
    this.url = const Value.absent(),
    this.fallbackUrl = const Value.absent(),
    this.moveUrl = const Value.absent(),
    this.revision = const Value.absent(),
    this.autoroutingUrl = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.updateIntervalHours = const Value.absent(),
    this.refreshIntervalHours = const Value.absent(),
    this.lastFetchAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.state = const Value.absent(),
    this.keptListReason = const Value.absent(),
    this.refusalExpiresAt = const Value.absent(),
    this.refusalRefillAt = const Value.absent(),
    this.supportUrl = const Value.absent(),
    this.webPageUrl = const Value.absent(),
    this.trafficUp = const Value.absent(),
    this.trafficDown = const Value.absent(),
    this.trafficTotal = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.refillAt = const Value.absent(),
    this.hideTraffic = const Value.absent(),
    this.announceEnabled = const Value.absent(),
    this.expiresAtSeenAt = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    this.providerId = const Value.absent(),
    required String url,
    this.fallbackUrl = const Value.absent(),
    this.moveUrl = const Value.absent(),
    this.revision = const Value.absent(),
    this.autoroutingUrl = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.updateIntervalHours = const Value.absent(),
    this.refreshIntervalHours = const Value.absent(),
    this.lastFetchAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.state = const Value.absent(),
    this.keptListReason = const Value.absent(),
    this.refusalExpiresAt = const Value.absent(),
    this.refusalRefillAt = const Value.absent(),
    this.supportUrl = const Value.absent(),
    this.webPageUrl = const Value.absent(),
    this.trafficUp = const Value.absent(),
    this.trafficDown = const Value.absent(),
    this.trafficTotal = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.refillAt = const Value.absent(),
    this.hideTraffic = const Value.absent(),
    this.announceEnabled = const Value.absent(),
    this.expiresAtSeenAt = const Value.absent(),
  }) : url = Value(url);
  static Insertable<Subscription> custom({
    Expression<int>? providerId,
    Expression<String>? url,
    Expression<String>? fallbackUrl,
    Expression<String>? moveUrl,
    Expression<int>? revision,
    Expression<String>? autoroutingUrl,
    Expression<String>? etag,
    Expression<String>? lastModified,
    Expression<int>? updateIntervalHours,
    Expression<int>? refreshIntervalHours,
    Expression<DateTime>? lastFetchAt,
    Expression<DateTime>? lastSuccessAt,
    Expression<String>? state,
    Expression<String>? keptListReason,
    Expression<DateTime>? refusalExpiresAt,
    Expression<DateTime>? refusalRefillAt,
    Expression<String>? supportUrl,
    Expression<String>? webPageUrl,
    Expression<int>? trafficUp,
    Expression<int>? trafficDown,
    Expression<int>? trafficTotal,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? refillAt,
    Expression<bool>? hideTraffic,
    Expression<bool>? announceEnabled,
    Expression<DateTime>? expiresAtSeenAt,
  }) {
    return RawValuesInsertable({
      if (providerId != null) 'provider_id': providerId,
      if (url != null) 'url': url,
      if (fallbackUrl != null) 'fallback_url': fallbackUrl,
      if (moveUrl != null) 'move_url': moveUrl,
      if (revision != null) 'revision': revision,
      if (autoroutingUrl != null) 'autorouting_url': autoroutingUrl,
      if (etag != null) 'etag': etag,
      if (lastModified != null) 'last_modified': lastModified,
      if (updateIntervalHours != null)
        'update_interval_hours': updateIntervalHours,
      if (refreshIntervalHours != null)
        'refresh_interval_hours': refreshIntervalHours,
      if (lastFetchAt != null) 'last_fetch_at': lastFetchAt,
      if (lastSuccessAt != null) 'last_success_at': lastSuccessAt,
      if (state != null) 'state': state,
      if (keptListReason != null) 'kept_list_reason': keptListReason,
      if (refusalExpiresAt != null) 'refusal_expires_at': refusalExpiresAt,
      if (refusalRefillAt != null) 'refusal_refill_at': refusalRefillAt,
      if (supportUrl != null) 'support_url': supportUrl,
      if (webPageUrl != null) 'web_page_url': webPageUrl,
      if (trafficUp != null) 'traffic_up': trafficUp,
      if (trafficDown != null) 'traffic_down': trafficDown,
      if (trafficTotal != null) 'traffic_total': trafficTotal,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (refillAt != null) 'refill_at': refillAt,
      if (hideTraffic != null) 'hide_traffic': hideTraffic,
      if (announceEnabled != null) 'announce_enabled': announceEnabled,
      if (expiresAtSeenAt != null) 'expires_at_seen_at': expiresAtSeenAt,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<int>? providerId,
    Value<String>? url,
    Value<String?>? fallbackUrl,
    Value<String?>? moveUrl,
    Value<int>? revision,
    Value<String?>? autoroutingUrl,
    Value<String?>? etag,
    Value<String?>? lastModified,
    Value<int?>? updateIntervalHours,
    Value<int?>? refreshIntervalHours,
    Value<DateTime?>? lastFetchAt,
    Value<DateTime?>? lastSuccessAt,
    Value<SubscriptionState>? state,
    Value<RefusalReason?>? keptListReason,
    Value<DateTime?>? refusalExpiresAt,
    Value<DateTime?>? refusalRefillAt,
    Value<String?>? supportUrl,
    Value<String?>? webPageUrl,
    Value<int?>? trafficUp,
    Value<int?>? trafficDown,
    Value<int?>? trafficTotal,
    Value<DateTime?>? expiresAt,
    Value<DateTime?>? refillAt,
    Value<bool>? hideTraffic,
    Value<bool>? announceEnabled,
    Value<DateTime?>? expiresAtSeenAt,
  }) {
    return SubscriptionsCompanion(
      providerId: providerId ?? this.providerId,
      url: url ?? this.url,
      fallbackUrl: fallbackUrl ?? this.fallbackUrl,
      moveUrl: moveUrl ?? this.moveUrl,
      revision: revision ?? this.revision,
      autoroutingUrl: autoroutingUrl ?? this.autoroutingUrl,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      updateIntervalHours: updateIntervalHours ?? this.updateIntervalHours,
      refreshIntervalHours: refreshIntervalHours ?? this.refreshIntervalHours,
      lastFetchAt: lastFetchAt ?? this.lastFetchAt,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
      state: state ?? this.state,
      keptListReason: keptListReason ?? this.keptListReason,
      refusalExpiresAt: refusalExpiresAt ?? this.refusalExpiresAt,
      refusalRefillAt: refusalRefillAt ?? this.refusalRefillAt,
      supportUrl: supportUrl ?? this.supportUrl,
      webPageUrl: webPageUrl ?? this.webPageUrl,
      trafficUp: trafficUp ?? this.trafficUp,
      trafficDown: trafficDown ?? this.trafficDown,
      trafficTotal: trafficTotal ?? this.trafficTotal,
      expiresAt: expiresAt ?? this.expiresAt,
      refillAt: refillAt ?? this.refillAt,
      hideTraffic: hideTraffic ?? this.hideTraffic,
      announceEnabled: announceEnabled ?? this.announceEnabled,
      expiresAtSeenAt: expiresAtSeenAt ?? this.expiresAtSeenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (providerId.present) {
      map['provider_id'] = Variable<int>(providerId.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (fallbackUrl.present) {
      map['fallback_url'] = Variable<String>(fallbackUrl.value);
    }
    if (moveUrl.present) {
      map['move_url'] = Variable<String>(moveUrl.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (autoroutingUrl.present) {
      map['autorouting_url'] = Variable<String>(autoroutingUrl.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<String>(lastModified.value);
    }
    if (updateIntervalHours.present) {
      map['update_interval_hours'] = Variable<int>(updateIntervalHours.value);
    }
    if (refreshIntervalHours.present) {
      map['refresh_interval_hours'] = Variable<int>(refreshIntervalHours.value);
    }
    if (lastFetchAt.present) {
      map['last_fetch_at'] = Variable<DateTime>(lastFetchAt.value);
    }
    if (lastSuccessAt.present) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $SubscriptionsTable.$converterstate.toSql(state.value),
      );
    }
    if (keptListReason.present) {
      map['kept_list_reason'] = Variable<String>(
        $SubscriptionsTable.$converterkeptListReasonn.toSql(
          keptListReason.value,
        ),
      );
    }
    if (refusalExpiresAt.present) {
      map['refusal_expires_at'] = Variable<DateTime>(refusalExpiresAt.value);
    }
    if (refusalRefillAt.present) {
      map['refusal_refill_at'] = Variable<DateTime>(refusalRefillAt.value);
    }
    if (supportUrl.present) {
      map['support_url'] = Variable<String>(supportUrl.value);
    }
    if (webPageUrl.present) {
      map['web_page_url'] = Variable<String>(webPageUrl.value);
    }
    if (trafficUp.present) {
      map['traffic_up'] = Variable<int>(trafficUp.value);
    }
    if (trafficDown.present) {
      map['traffic_down'] = Variable<int>(trafficDown.value);
    }
    if (trafficTotal.present) {
      map['traffic_total'] = Variable<int>(trafficTotal.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (refillAt.present) {
      map['refill_at'] = Variable<DateTime>(refillAt.value);
    }
    if (hideTraffic.present) {
      map['hide_traffic'] = Variable<bool>(hideTraffic.value);
    }
    if (announceEnabled.present) {
      map['announce_enabled'] = Variable<bool>(announceEnabled.value);
    }
    if (expiresAtSeenAt.present) {
      map['expires_at_seen_at'] = Variable<DateTime>(expiresAtSeenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('providerId: $providerId, ')
          ..write('url: $url, ')
          ..write('fallbackUrl: $fallbackUrl, ')
          ..write('moveUrl: $moveUrl, ')
          ..write('revision: $revision, ')
          ..write('autoroutingUrl: $autoroutingUrl, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('updateIntervalHours: $updateIntervalHours, ')
          ..write('refreshIntervalHours: $refreshIntervalHours, ')
          ..write('lastFetchAt: $lastFetchAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('state: $state, ')
          ..write('keptListReason: $keptListReason, ')
          ..write('refusalExpiresAt: $refusalExpiresAt, ')
          ..write('refusalRefillAt: $refusalRefillAt, ')
          ..write('supportUrl: $supportUrl, ')
          ..write('webPageUrl: $webPageUrl, ')
          ..write('trafficUp: $trafficUp, ')
          ..write('trafficDown: $trafficDown, ')
          ..write('trafficTotal: $trafficTotal, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('refillAt: $refillAt, ')
          ..write('hideTraffic: $hideTraffic, ')
          ..write('announceEnabled: $announceEnabled, ')
          ..write('expiresAtSeenAt: $expiresAtSeenAt')
          ..write(')'))
        .toString();
  }
}

class $RuleGroupsTable extends RuleGroups
    with TableInfo<$RuleGroupsTable, RuleGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<int> providerId = GeneratedColumn<int>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _geoipUrlMeta = const VerificationMeta(
    'geoipUrl',
  );
  @override
  late final GeneratedColumn<String> geoipUrl = GeneratedColumn<String>(
    'geoip_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _geositeUrlMeta = const VerificationMeta(
    'geositeUrl',
  );
  @override
  late final GeneratedColumn<String> geositeUrl = GeneratedColumn<String>(
    'geosite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _domainStrategyMeta = const VerificationMeta(
    'domainStrategy',
  );
  @override
  late final GeneratedColumn<String> domainStrategy = GeneratedColumn<String>(
    'domain_strategy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dnsServersMeta = const VerificationMeta(
    'dnsServers',
  );
  @override
  late final GeneratedColumn<String> dnsServers = GeneratedColumn<String>(
    'dns_servers',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dnsDirectServersMeta = const VerificationMeta(
    'dnsDirectServers',
  );
  @override
  late final GeneratedColumn<String> dnsDirectServers = GeneratedColumn<String>(
    'dns_direct_servers',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dnsHostsMeta = const VerificationMeta(
    'dnsHosts',
  );
  @override
  late final GeneratedColumn<String> dnsHosts = GeneratedColumn<String>(
    'dns_hosts',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveredByCurrentAddressMeta =
      const VerificationMeta('deliveredByCurrentAddress');
  @override
  late final GeneratedColumn<bool> deliveredByCurrentAddress =
      GeneratedColumn<bool>(
        'delivered_by_current_address',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("delivered_by_current_address" IN (0, 1))',
        ),
      );
  static const VerificationMeta _providerContentEditedMeta =
      const VerificationMeta('providerContentEdited');
  @override
  late final GeneratedColumn<bool> providerContentEdited =
      GeneratedColumn<bool>(
        'provider_content_edited',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("provider_content_edited" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _droppedEntryCountMeta = const VerificationMeta(
    'droppedEntryCount',
  );
  @override
  late final GeneratedColumn<int> droppedEntryCount = GeneratedColumn<int>(
    'dropped_entry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scopedToServerGroupsMeta =
      const VerificationMeta('scopedToServerGroups');
  @override
  late final GeneratedColumn<bool> scopedToServerGroups = GeneratedColumn<bool>(
    'scoped_to_server_groups',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scoped_to_server_groups" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    providerId,
    enabled,
    isDefault,
    name,
    geoipUrl,
    geositeUrl,
    domainStrategy,
    dnsServers,
    dnsDirectServers,
    dnsHosts,
    deliveredByCurrentAddress,
    providerContentEdited,
    droppedEntryCount,
    scopedToServerGroups,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('geoip_url')) {
      context.handle(
        _geoipUrlMeta,
        geoipUrl.isAcceptableOrUnknown(data['geoip_url']!, _geoipUrlMeta),
      );
    }
    if (data.containsKey('geosite_url')) {
      context.handle(
        _geositeUrlMeta,
        geositeUrl.isAcceptableOrUnknown(data['geosite_url']!, _geositeUrlMeta),
      );
    }
    if (data.containsKey('domain_strategy')) {
      context.handle(
        _domainStrategyMeta,
        domainStrategy.isAcceptableOrUnknown(
          data['domain_strategy']!,
          _domainStrategyMeta,
        ),
      );
    }
    if (data.containsKey('dns_servers')) {
      context.handle(
        _dnsServersMeta,
        dnsServers.isAcceptableOrUnknown(data['dns_servers']!, _dnsServersMeta),
      );
    }
    if (data.containsKey('dns_direct_servers')) {
      context.handle(
        _dnsDirectServersMeta,
        dnsDirectServers.isAcceptableOrUnknown(
          data['dns_direct_servers']!,
          _dnsDirectServersMeta,
        ),
      );
    }
    if (data.containsKey('dns_hosts')) {
      context.handle(
        _dnsHostsMeta,
        dnsHosts.isAcceptableOrUnknown(data['dns_hosts']!, _dnsHostsMeta),
      );
    }
    if (data.containsKey('delivered_by_current_address')) {
      context.handle(
        _deliveredByCurrentAddressMeta,
        deliveredByCurrentAddress.isAcceptableOrUnknown(
          data['delivered_by_current_address']!,
          _deliveredByCurrentAddressMeta,
        ),
      );
    }
    if (data.containsKey('provider_content_edited')) {
      context.handle(
        _providerContentEditedMeta,
        providerContentEdited.isAcceptableOrUnknown(
          data['provider_content_edited']!,
          _providerContentEditedMeta,
        ),
      );
    }
    if (data.containsKey('dropped_entry_count')) {
      context.handle(
        _droppedEntryCountMeta,
        droppedEntryCount.isAcceptableOrUnknown(
          data['dropped_entry_count']!,
          _droppedEntryCountMeta,
        ),
      );
    }
    if (data.containsKey('scoped_to_server_groups')) {
      context.handle(
        _scopedToServerGroupsMeta,
        scopedToServerGroups.isAcceptableOrUnknown(
          data['scoped_to_server_groups']!,
          _scopedToServerGroupsMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RuleGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleGroup(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}provider_id'],
      ),
      enabled:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}enabled'],
          )!,
      isDefault:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_default'],
          )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      geoipUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geoip_url'],
      ),
      geositeUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geosite_url'],
      ),
      domainStrategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain_strategy'],
      ),
      dnsServers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dns_servers'],
      ),
      dnsDirectServers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dns_direct_servers'],
      ),
      dnsHosts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dns_hosts'],
      ),
      deliveredByCurrentAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}delivered_by_current_address'],
      ),
      providerContentEdited:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}provider_content_edited'],
          )!,
      droppedEntryCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}dropped_entry_count'],
          )!,
      scopedToServerGroups:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}scoped_to_server_groups'],
          )!,
      position:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}position'],
          )!,
    );
  }

  @override
  $RuleGroupsTable createAlias(String alias) {
    return $RuleGroupsTable(attachedDatabase, alias);
  }
}

class RuleGroup extends DataClass implements Insertable<RuleGroup> {
  final int id;

  /// Null on every group of the user's own: the default one and each created
  /// from a routing link.
  final int? providerId;
  final bool enabled;

  /// The one group the user's rules are typed into. It is permanent, and
  /// labelled from i18n rather than from data, which is why [name] is nullable:
  /// a group created from a routing link is named by the user and is not it.
  final bool isDefault;
  final String? name;
  final String? geoipUrl;
  final String? geositeUrl;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final String? dnsHosts;

  /// Whose profile a provider's group holds: true for the address the
  /// subscription stands at (a withdrawal too, which leaves it empty), false for
  /// one it has moved from, null while no profile was delivered. The rules of an
  /// app list are always the current address's: the write that moves the
  /// subscription replaces them.
  final bool? deliveredByCurrentAddress;

  /// Whether the user changed a provider's group since its last profile.
  final bool providerContentEdited;

  /// How many entries of the profile a provider delivered were left out because
  /// the app would not apply them; zero on every group of the user's own.
  final int droppedEntryCount;

  /// A group of the user's own applies to the server groups [RuleGroupScopes]
  /// lists, and to none at all when it lists none; false applies it to every
  /// server. Always false on a provider's group, which applies to its own
  /// provider only. Only the user writes it.
  final bool scopedToServerGroups;

  /// The place in the one ordered list of groups; the lower is read first.
  final int position;
  const RuleGroup({
    required this.id,
    this.providerId,
    required this.enabled,
    required this.isDefault,
    this.name,
    this.geoipUrl,
    this.geositeUrl,
    this.domainStrategy,
    this.dnsServers,
    this.dnsDirectServers,
    this.dnsHosts,
    this.deliveredByCurrentAddress,
    required this.providerContentEdited,
    required this.droppedEntryCount,
    required this.scopedToServerGroups,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<int>(providerId);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['is_default'] = Variable<bool>(isDefault);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || geoipUrl != null) {
      map['geoip_url'] = Variable<String>(geoipUrl);
    }
    if (!nullToAbsent || geositeUrl != null) {
      map['geosite_url'] = Variable<String>(geositeUrl);
    }
    if (!nullToAbsent || domainStrategy != null) {
      map['domain_strategy'] = Variable<String>(domainStrategy);
    }
    if (!nullToAbsent || dnsServers != null) {
      map['dns_servers'] = Variable<String>(dnsServers);
    }
    if (!nullToAbsent || dnsDirectServers != null) {
      map['dns_direct_servers'] = Variable<String>(dnsDirectServers);
    }
    if (!nullToAbsent || dnsHosts != null) {
      map['dns_hosts'] = Variable<String>(dnsHosts);
    }
    if (!nullToAbsent || deliveredByCurrentAddress != null) {
      map['delivered_by_current_address'] = Variable<bool>(
        deliveredByCurrentAddress,
      );
    }
    map['provider_content_edited'] = Variable<bool>(providerContentEdited);
    map['dropped_entry_count'] = Variable<int>(droppedEntryCount);
    map['scoped_to_server_groups'] = Variable<bool>(scopedToServerGroups);
    map['position'] = Variable<int>(position);
    return map;
  }

  RuleGroupsCompanion toCompanion(bool nullToAbsent) {
    return RuleGroupsCompanion(
      id: Value(id),
      providerId:
          providerId == null && nullToAbsent
              ? const Value.absent()
              : Value(providerId),
      enabled: Value(enabled),
      isDefault: Value(isDefault),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      geoipUrl:
          geoipUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(geoipUrl),
      geositeUrl:
          geositeUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(geositeUrl),
      domainStrategy:
          domainStrategy == null && nullToAbsent
              ? const Value.absent()
              : Value(domainStrategy),
      dnsServers:
          dnsServers == null && nullToAbsent
              ? const Value.absent()
              : Value(dnsServers),
      dnsDirectServers:
          dnsDirectServers == null && nullToAbsent
              ? const Value.absent()
              : Value(dnsDirectServers),
      dnsHosts:
          dnsHosts == null && nullToAbsent
              ? const Value.absent()
              : Value(dnsHosts),
      deliveredByCurrentAddress:
          deliveredByCurrentAddress == null && nullToAbsent
              ? const Value.absent()
              : Value(deliveredByCurrentAddress),
      providerContentEdited: Value(providerContentEdited),
      droppedEntryCount: Value(droppedEntryCount),
      scopedToServerGroups: Value(scopedToServerGroups),
      position: Value(position),
    );
  }

  factory RuleGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleGroup(
      id: serializer.fromJson<int>(json['id']),
      providerId: serializer.fromJson<int?>(json['providerId']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      name: serializer.fromJson<String?>(json['name']),
      geoipUrl: serializer.fromJson<String?>(json['geoipUrl']),
      geositeUrl: serializer.fromJson<String?>(json['geositeUrl']),
      domainStrategy: serializer.fromJson<String?>(json['domainStrategy']),
      dnsServers: serializer.fromJson<String?>(json['dnsServers']),
      dnsDirectServers: serializer.fromJson<String?>(json['dnsDirectServers']),
      dnsHosts: serializer.fromJson<String?>(json['dnsHosts']),
      deliveredByCurrentAddress: serializer.fromJson<bool?>(
        json['deliveredByCurrentAddress'],
      ),
      providerContentEdited: serializer.fromJson<bool>(
        json['providerContentEdited'],
      ),
      droppedEntryCount: serializer.fromJson<int>(json['droppedEntryCount']),
      scopedToServerGroups: serializer.fromJson<bool>(
        json['scopedToServerGroups'],
      ),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'providerId': serializer.toJson<int?>(providerId),
      'enabled': serializer.toJson<bool>(enabled),
      'isDefault': serializer.toJson<bool>(isDefault),
      'name': serializer.toJson<String?>(name),
      'geoipUrl': serializer.toJson<String?>(geoipUrl),
      'geositeUrl': serializer.toJson<String?>(geositeUrl),
      'domainStrategy': serializer.toJson<String?>(domainStrategy),
      'dnsServers': serializer.toJson<String?>(dnsServers),
      'dnsDirectServers': serializer.toJson<String?>(dnsDirectServers),
      'dnsHosts': serializer.toJson<String?>(dnsHosts),
      'deliveredByCurrentAddress': serializer.toJson<bool?>(
        deliveredByCurrentAddress,
      ),
      'providerContentEdited': serializer.toJson<bool>(providerContentEdited),
      'droppedEntryCount': serializer.toJson<int>(droppedEntryCount),
      'scopedToServerGroups': serializer.toJson<bool>(scopedToServerGroups),
      'position': serializer.toJson<int>(position),
    };
  }

  RuleGroup copyWith({
    int? id,
    Value<int?> providerId = const Value.absent(),
    bool? enabled,
    bool? isDefault,
    Value<String?> name = const Value.absent(),
    Value<String?> geoipUrl = const Value.absent(),
    Value<String?> geositeUrl = const Value.absent(),
    Value<String?> domainStrategy = const Value.absent(),
    Value<String?> dnsServers = const Value.absent(),
    Value<String?> dnsDirectServers = const Value.absent(),
    Value<String?> dnsHosts = const Value.absent(),
    Value<bool?> deliveredByCurrentAddress = const Value.absent(),
    bool? providerContentEdited,
    int? droppedEntryCount,
    bool? scopedToServerGroups,
    int? position,
  }) => RuleGroup(
    id: id ?? this.id,
    providerId: providerId.present ? providerId.value : this.providerId,
    enabled: enabled ?? this.enabled,
    isDefault: isDefault ?? this.isDefault,
    name: name.present ? name.value : this.name,
    geoipUrl: geoipUrl.present ? geoipUrl.value : this.geoipUrl,
    geositeUrl: geositeUrl.present ? geositeUrl.value : this.geositeUrl,
    domainStrategy:
        domainStrategy.present ? domainStrategy.value : this.domainStrategy,
    dnsServers: dnsServers.present ? dnsServers.value : this.dnsServers,
    dnsDirectServers:
        dnsDirectServers.present
            ? dnsDirectServers.value
            : this.dnsDirectServers,
    dnsHosts: dnsHosts.present ? dnsHosts.value : this.dnsHosts,
    deliveredByCurrentAddress:
        deliveredByCurrentAddress.present
            ? deliveredByCurrentAddress.value
            : this.deliveredByCurrentAddress,
    providerContentEdited: providerContentEdited ?? this.providerContentEdited,
    droppedEntryCount: droppedEntryCount ?? this.droppedEntryCount,
    scopedToServerGroups: scopedToServerGroups ?? this.scopedToServerGroups,
    position: position ?? this.position,
  );
  RuleGroup copyWithCompanion(RuleGroupsCompanion data) {
    return RuleGroup(
      id: data.id.present ? data.id.value : this.id,
      providerId:
          data.providerId.present ? data.providerId.value : this.providerId,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      name: data.name.present ? data.name.value : this.name,
      geoipUrl: data.geoipUrl.present ? data.geoipUrl.value : this.geoipUrl,
      geositeUrl:
          data.geositeUrl.present ? data.geositeUrl.value : this.geositeUrl,
      domainStrategy:
          data.domainStrategy.present
              ? data.domainStrategy.value
              : this.domainStrategy,
      dnsServers:
          data.dnsServers.present ? data.dnsServers.value : this.dnsServers,
      dnsDirectServers:
          data.dnsDirectServers.present
              ? data.dnsDirectServers.value
              : this.dnsDirectServers,
      dnsHosts: data.dnsHosts.present ? data.dnsHosts.value : this.dnsHosts,
      deliveredByCurrentAddress:
          data.deliveredByCurrentAddress.present
              ? data.deliveredByCurrentAddress.value
              : this.deliveredByCurrentAddress,
      providerContentEdited:
          data.providerContentEdited.present
              ? data.providerContentEdited.value
              : this.providerContentEdited,
      droppedEntryCount:
          data.droppedEntryCount.present
              ? data.droppedEntryCount.value
              : this.droppedEntryCount,
      scopedToServerGroups:
          data.scopedToServerGroups.present
              ? data.scopedToServerGroups.value
              : this.scopedToServerGroups,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleGroup(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('enabled: $enabled, ')
          ..write('isDefault: $isDefault, ')
          ..write('name: $name, ')
          ..write('geoipUrl: $geoipUrl, ')
          ..write('geositeUrl: $geositeUrl, ')
          ..write('domainStrategy: $domainStrategy, ')
          ..write('dnsServers: $dnsServers, ')
          ..write('dnsDirectServers: $dnsDirectServers, ')
          ..write('dnsHosts: $dnsHosts, ')
          ..write('deliveredByCurrentAddress: $deliveredByCurrentAddress, ')
          ..write('providerContentEdited: $providerContentEdited, ')
          ..write('droppedEntryCount: $droppedEntryCount, ')
          ..write('scopedToServerGroups: $scopedToServerGroups, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    providerId,
    enabled,
    isDefault,
    name,
    geoipUrl,
    geositeUrl,
    domainStrategy,
    dnsServers,
    dnsDirectServers,
    dnsHosts,
    deliveredByCurrentAddress,
    providerContentEdited,
    droppedEntryCount,
    scopedToServerGroups,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleGroup &&
          other.id == this.id &&
          other.providerId == this.providerId &&
          other.enabled == this.enabled &&
          other.isDefault == this.isDefault &&
          other.name == this.name &&
          other.geoipUrl == this.geoipUrl &&
          other.geositeUrl == this.geositeUrl &&
          other.domainStrategy == this.domainStrategy &&
          other.dnsServers == this.dnsServers &&
          other.dnsDirectServers == this.dnsDirectServers &&
          other.dnsHosts == this.dnsHosts &&
          other.deliveredByCurrentAddress == this.deliveredByCurrentAddress &&
          other.providerContentEdited == this.providerContentEdited &&
          other.droppedEntryCount == this.droppedEntryCount &&
          other.scopedToServerGroups == this.scopedToServerGroups &&
          other.position == this.position);
}

class RuleGroupsCompanion extends UpdateCompanion<RuleGroup> {
  final Value<int> id;
  final Value<int?> providerId;
  final Value<bool> enabled;
  final Value<bool> isDefault;
  final Value<String?> name;
  final Value<String?> geoipUrl;
  final Value<String?> geositeUrl;
  final Value<String?> domainStrategy;
  final Value<String?> dnsServers;
  final Value<String?> dnsDirectServers;
  final Value<String?> dnsHosts;
  final Value<bool?> deliveredByCurrentAddress;
  final Value<bool> providerContentEdited;
  final Value<int> droppedEntryCount;
  final Value<bool> scopedToServerGroups;
  final Value<int> position;
  const RuleGroupsCompanion({
    this.id = const Value.absent(),
    this.providerId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.name = const Value.absent(),
    this.geoipUrl = const Value.absent(),
    this.geositeUrl = const Value.absent(),
    this.domainStrategy = const Value.absent(),
    this.dnsServers = const Value.absent(),
    this.dnsDirectServers = const Value.absent(),
    this.dnsHosts = const Value.absent(),
    this.deliveredByCurrentAddress = const Value.absent(),
    this.providerContentEdited = const Value.absent(),
    this.droppedEntryCount = const Value.absent(),
    this.scopedToServerGroups = const Value.absent(),
    this.position = const Value.absent(),
  });
  RuleGroupsCompanion.insert({
    this.id = const Value.absent(),
    this.providerId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.name = const Value.absent(),
    this.geoipUrl = const Value.absent(),
    this.geositeUrl = const Value.absent(),
    this.domainStrategy = const Value.absent(),
    this.dnsServers = const Value.absent(),
    this.dnsDirectServers = const Value.absent(),
    this.dnsHosts = const Value.absent(),
    this.deliveredByCurrentAddress = const Value.absent(),
    this.providerContentEdited = const Value.absent(),
    this.droppedEntryCount = const Value.absent(),
    this.scopedToServerGroups = const Value.absent(),
    this.position = const Value.absent(),
  });
  static Insertable<RuleGroup> custom({
    Expression<int>? id,
    Expression<int>? providerId,
    Expression<bool>? enabled,
    Expression<bool>? isDefault,
    Expression<String>? name,
    Expression<String>? geoipUrl,
    Expression<String>? geositeUrl,
    Expression<String>? domainStrategy,
    Expression<String>? dnsServers,
    Expression<String>? dnsDirectServers,
    Expression<String>? dnsHosts,
    Expression<bool>? deliveredByCurrentAddress,
    Expression<bool>? providerContentEdited,
    Expression<int>? droppedEntryCount,
    Expression<bool>? scopedToServerGroups,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (enabled != null) 'enabled': enabled,
      if (isDefault != null) 'is_default': isDefault,
      if (name != null) 'name': name,
      if (geoipUrl != null) 'geoip_url': geoipUrl,
      if (geositeUrl != null) 'geosite_url': geositeUrl,
      if (domainStrategy != null) 'domain_strategy': domainStrategy,
      if (dnsServers != null) 'dns_servers': dnsServers,
      if (dnsDirectServers != null) 'dns_direct_servers': dnsDirectServers,
      if (dnsHosts != null) 'dns_hosts': dnsHosts,
      if (deliveredByCurrentAddress != null)
        'delivered_by_current_address': deliveredByCurrentAddress,
      if (providerContentEdited != null)
        'provider_content_edited': providerContentEdited,
      if (droppedEntryCount != null) 'dropped_entry_count': droppedEntryCount,
      if (scopedToServerGroups != null)
        'scoped_to_server_groups': scopedToServerGroups,
      if (position != null) 'position': position,
    });
  }

  RuleGroupsCompanion copyWith({
    Value<int>? id,
    Value<int?>? providerId,
    Value<bool>? enabled,
    Value<bool>? isDefault,
    Value<String?>? name,
    Value<String?>? geoipUrl,
    Value<String?>? geositeUrl,
    Value<String?>? domainStrategy,
    Value<String?>? dnsServers,
    Value<String?>? dnsDirectServers,
    Value<String?>? dnsHosts,
    Value<bool?>? deliveredByCurrentAddress,
    Value<bool>? providerContentEdited,
    Value<int>? droppedEntryCount,
    Value<bool>? scopedToServerGroups,
    Value<int>? position,
  }) {
    return RuleGroupsCompanion(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      enabled: enabled ?? this.enabled,
      isDefault: isDefault ?? this.isDefault,
      name: name ?? this.name,
      geoipUrl: geoipUrl ?? this.geoipUrl,
      geositeUrl: geositeUrl ?? this.geositeUrl,
      domainStrategy: domainStrategy ?? this.domainStrategy,
      dnsServers: dnsServers ?? this.dnsServers,
      dnsDirectServers: dnsDirectServers ?? this.dnsDirectServers,
      dnsHosts: dnsHosts ?? this.dnsHosts,
      deliveredByCurrentAddress:
          deliveredByCurrentAddress ?? this.deliveredByCurrentAddress,
      providerContentEdited:
          providerContentEdited ?? this.providerContentEdited,
      droppedEntryCount: droppedEntryCount ?? this.droppedEntryCount,
      scopedToServerGroups: scopedToServerGroups ?? this.scopedToServerGroups,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<int>(providerId.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (geoipUrl.present) {
      map['geoip_url'] = Variable<String>(geoipUrl.value);
    }
    if (geositeUrl.present) {
      map['geosite_url'] = Variable<String>(geositeUrl.value);
    }
    if (domainStrategy.present) {
      map['domain_strategy'] = Variable<String>(domainStrategy.value);
    }
    if (dnsServers.present) {
      map['dns_servers'] = Variable<String>(dnsServers.value);
    }
    if (dnsDirectServers.present) {
      map['dns_direct_servers'] = Variable<String>(dnsDirectServers.value);
    }
    if (dnsHosts.present) {
      map['dns_hosts'] = Variable<String>(dnsHosts.value);
    }
    if (deliveredByCurrentAddress.present) {
      map['delivered_by_current_address'] = Variable<bool>(
        deliveredByCurrentAddress.value,
      );
    }
    if (providerContentEdited.present) {
      map['provider_content_edited'] = Variable<bool>(
        providerContentEdited.value,
      );
    }
    if (droppedEntryCount.present) {
      map['dropped_entry_count'] = Variable<int>(droppedEntryCount.value);
    }
    if (scopedToServerGroups.present) {
      map['scoped_to_server_groups'] = Variable<bool>(
        scopedToServerGroups.value,
      );
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleGroupsCompanion(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('enabled: $enabled, ')
          ..write('isDefault: $isDefault, ')
          ..write('name: $name, ')
          ..write('geoipUrl: $geoipUrl, ')
          ..write('geositeUrl: $geositeUrl, ')
          ..write('domainStrategy: $domainStrategy, ')
          ..write('dnsServers: $dnsServers, ')
          ..write('dnsDirectServers: $dnsDirectServers, ')
          ..write('dnsHosts: $dnsHosts, ')
          ..write('deliveredByCurrentAddress: $deliveredByCurrentAddress, ')
          ..write('providerContentEdited: $providerContentEdited, ')
          ..write('droppedEntryCount: $droppedEntryCount, ')
          ..write('scopedToServerGroups: $scopedToServerGroups, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $RuleGroupScopesTable extends RuleGroupScopes
    with TableInfo<$RuleGroupScopesTable, RuleGroupScope> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleGroupScopesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rule_groups (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<int> providerId = GeneratedColumn<int>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [groupId, providerId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule_group_scopes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleGroupScope> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId, providerId};
  @override
  RuleGroupScope map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleGroupScope(
      groupId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}group_id'],
          )!,
      providerId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}provider_id'],
          )!,
    );
  }

  @override
  $RuleGroupScopesTable createAlias(String alias) {
    return $RuleGroupScopesTable(attachedDatabase, alias);
  }
}

class RuleGroupScope extends DataClass implements Insertable<RuleGroupScope> {
  final int groupId;
  final int providerId;
  const RuleGroupScope({required this.groupId, required this.providerId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_id'] = Variable<int>(groupId);
    map['provider_id'] = Variable<int>(providerId);
    return map;
  }

  RuleGroupScopesCompanion toCompanion(bool nullToAbsent) {
    return RuleGroupScopesCompanion(
      groupId: Value(groupId),
      providerId: Value(providerId),
    );
  }

  factory RuleGroupScope.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleGroupScope(
      groupId: serializer.fromJson<int>(json['groupId']),
      providerId: serializer.fromJson<int>(json['providerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupId': serializer.toJson<int>(groupId),
      'providerId': serializer.toJson<int>(providerId),
    };
  }

  RuleGroupScope copyWith({int? groupId, int? providerId}) => RuleGroupScope(
    groupId: groupId ?? this.groupId,
    providerId: providerId ?? this.providerId,
  );
  RuleGroupScope copyWithCompanion(RuleGroupScopesCompanion data) {
    return RuleGroupScope(
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      providerId:
          data.providerId.present ? data.providerId.value : this.providerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleGroupScope(')
          ..write('groupId: $groupId, ')
          ..write('providerId: $providerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(groupId, providerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleGroupScope &&
          other.groupId == this.groupId &&
          other.providerId == this.providerId);
}

class RuleGroupScopesCompanion extends UpdateCompanion<RuleGroupScope> {
  final Value<int> groupId;
  final Value<int> providerId;
  final Value<int> rowid;
  const RuleGroupScopesCompanion({
    this.groupId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RuleGroupScopesCompanion.insert({
    required int groupId,
    required int providerId,
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       providerId = Value(providerId);
  static Insertable<RuleGroupScope> custom({
    Expression<int>? groupId,
    Expression<int>? providerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (providerId != null) 'provider_id': providerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RuleGroupScopesCompanion copyWith({
    Value<int>? groupId,
    Value<int>? providerId,
    Value<int>? rowid,
  }) {
    return RuleGroupScopesCompanion(
      groupId: groupId ?? this.groupId,
      providerId: providerId ?? this.providerId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<int>(providerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleGroupScopesCompanion(')
          ..write('groupId: $groupId, ')
          ..write('providerId: $providerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RulesTable extends Rules with TableInfo<$RulesTable, RoutingRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rule_groups (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RuleKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RuleKind>($RulesTable.$converterkind);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RuleOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RuleOutcome>($RulesTable.$converteroutcome);
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _geoTagPresentMeta = const VerificationMeta(
    'geoTagPresent',
  );
  @override
  late final GeneratedColumn<bool> geoTagPresent = GeneratedColumn<bool>(
    'geo_tag_present',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("geo_tag_present" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fromAppListMeta = const VerificationMeta(
    'fromAppList',
  );
  @override
  late final GeneratedColumn<bool> fromAppList = GeneratedColumn<bool>(
    'from_app_list',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_app_list" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    kind,
    value,
    outcome,
    sortIndex,
    geoTagPresent,
    fromAppList,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutingRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    }
    if (data.containsKey('geo_tag_present')) {
      context.handle(
        _geoTagPresentMeta,
        geoTagPresent.isAcceptableOrUnknown(
          data['geo_tag_present']!,
          _geoTagPresentMeta,
        ),
      );
    }
    if (data.containsKey('from_app_list')) {
      context.handle(
        _fromAppListMeta,
        fromAppList.isAcceptableOrUnknown(
          data['from_app_list']!,
          _fromAppListMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutingRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutingRule(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      groupId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}group_id'],
          )!,
      kind: $RulesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      value:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}value'],
          )!,
      outcome: $RulesTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      sortIndex:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sort_index'],
          )!,
      geoTagPresent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}geo_tag_present'],
      ),
      fromAppList:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}from_app_list'],
          )!,
    );
  }

  @override
  $RulesTable createAlias(String alias) {
    return $RulesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RuleKind, String, String> $converterkind =
      const EnumNameConverter<RuleKind>(RuleKind.values);
  static JsonTypeConverter2<RuleOutcome, String, String> $converteroutcome =
      const EnumNameConverter<RuleOutcome>(RuleOutcome.values);
}

class RoutingRule extends DataClass implements Insertable<RoutingRule> {
  final int id;
  final int groupId;
  final RuleKind kind;
  final String value;
  final RuleOutcome outcome;
  final int sortIndex;

  /// What the check of a `geoip:` or `geosite:` tag against its group's geo file
  /// found: true when the file carries the tag, false when it does not, null
  /// while the file's inventory is unknown and for every other kind of rule. It
  /// is written when a rule or its group's addresses arrive or change, and when
  /// a file's inventory is recorded — never worked out on the way to the screen.
  final bool? geoTagPresent;

  /// True on a rule made from a provider's `per-app-proxy-list` header rather
  /// than from its routing profile. A new profile replaces the profile's rules
  /// and leaves these; a response without the list removes them and leaves the
  /// profile's.
  final bool fromAppList;
  const RoutingRule({
    required this.id,
    required this.groupId,
    required this.kind,
    required this.value,
    required this.outcome,
    required this.sortIndex,
    this.geoTagPresent,
    required this.fromAppList,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    {
      map['kind'] = Variable<String>($RulesTable.$converterkind.toSql(kind));
    }
    map['value'] = Variable<String>(value);
    {
      map['outcome'] = Variable<String>(
        $RulesTable.$converteroutcome.toSql(outcome),
      );
    }
    map['sort_index'] = Variable<int>(sortIndex);
    if (!nullToAbsent || geoTagPresent != null) {
      map['geo_tag_present'] = Variable<bool>(geoTagPresent);
    }
    map['from_app_list'] = Variable<bool>(fromAppList);
    return map;
  }

  RulesCompanion toCompanion(bool nullToAbsent) {
    return RulesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      kind: Value(kind),
      value: Value(value),
      outcome: Value(outcome),
      sortIndex: Value(sortIndex),
      geoTagPresent:
          geoTagPresent == null && nullToAbsent
              ? const Value.absent()
              : Value(geoTagPresent),
      fromAppList: Value(fromAppList),
    );
  }

  factory RoutingRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutingRule(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      kind: $RulesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      value: serializer.fromJson<String>(json['value']),
      outcome: $RulesTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
      geoTagPresent: serializer.fromJson<bool?>(json['geoTagPresent']),
      fromAppList: serializer.fromJson<bool>(json['fromAppList']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'kind': serializer.toJson<String>(
        $RulesTable.$converterkind.toJson(kind),
      ),
      'value': serializer.toJson<String>(value),
      'outcome': serializer.toJson<String>(
        $RulesTable.$converteroutcome.toJson(outcome),
      ),
      'sortIndex': serializer.toJson<int>(sortIndex),
      'geoTagPresent': serializer.toJson<bool?>(geoTagPresent),
      'fromAppList': serializer.toJson<bool>(fromAppList),
    };
  }

  RoutingRule copyWith({
    int? id,
    int? groupId,
    RuleKind? kind,
    String? value,
    RuleOutcome? outcome,
    int? sortIndex,
    Value<bool?> geoTagPresent = const Value.absent(),
    bool? fromAppList,
  }) => RoutingRule(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    kind: kind ?? this.kind,
    value: value ?? this.value,
    outcome: outcome ?? this.outcome,
    sortIndex: sortIndex ?? this.sortIndex,
    geoTagPresent:
        geoTagPresent.present ? geoTagPresent.value : this.geoTagPresent,
    fromAppList: fromAppList ?? this.fromAppList,
  );
  RoutingRule copyWithCompanion(RulesCompanion data) {
    return RoutingRule(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      geoTagPresent:
          data.geoTagPresent.present
              ? data.geoTagPresent.value
              : this.geoTagPresent,
      fromAppList:
          data.fromAppList.present ? data.fromAppList.value : this.fromAppList,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutingRule(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('outcome: $outcome, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('geoTagPresent: $geoTagPresent, ')
          ..write('fromAppList: $fromAppList')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    kind,
    value,
    outcome,
    sortIndex,
    geoTagPresent,
    fromAppList,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutingRule &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.kind == this.kind &&
          other.value == this.value &&
          other.outcome == this.outcome &&
          other.sortIndex == this.sortIndex &&
          other.geoTagPresent == this.geoTagPresent &&
          other.fromAppList == this.fromAppList);
}

class RulesCompanion extends UpdateCompanion<RoutingRule> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<RuleKind> kind;
  final Value<String> value;
  final Value<RuleOutcome> outcome;
  final Value<int> sortIndex;
  final Value<bool?> geoTagPresent;
  final Value<bool> fromAppList;
  const RulesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.outcome = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.geoTagPresent = const Value.absent(),
    this.fromAppList = const Value.absent(),
  });
  RulesCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required RuleKind kind,
    required String value,
    required RuleOutcome outcome,
    this.sortIndex = const Value.absent(),
    this.geoTagPresent = const Value.absent(),
    this.fromAppList = const Value.absent(),
  }) : groupId = Value(groupId),
       kind = Value(kind),
       value = Value(value),
       outcome = Value(outcome);
  static Insertable<RoutingRule> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<String>? kind,
    Expression<String>? value,
    Expression<String>? outcome,
    Expression<int>? sortIndex,
    Expression<bool>? geoTagPresent,
    Expression<bool>? fromAppList,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (outcome != null) 'outcome': outcome,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (geoTagPresent != null) 'geo_tag_present': geoTagPresent,
      if (fromAppList != null) 'from_app_list': fromAppList,
    });
  }

  RulesCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<RuleKind>? kind,
    Value<String>? value,
    Value<RuleOutcome>? outcome,
    Value<int>? sortIndex,
    Value<bool?>? geoTagPresent,
    Value<bool>? fromAppList,
  }) {
    return RulesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      outcome: outcome ?? this.outcome,
      sortIndex: sortIndex ?? this.sortIndex,
      geoTagPresent: geoTagPresent ?? this.geoTagPresent,
      fromAppList: fromAppList ?? this.fromAppList,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RulesTable.$converterkind.toSql(kind.value),
      );
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $RulesTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (geoTagPresent.present) {
      map['geo_tag_present'] = Variable<bool>(geoTagPresent.value);
    }
    if (fromAppList.present) {
      map['from_app_list'] = Variable<bool>(fromAppList.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RulesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('outcome: $outcome, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('geoTagPresent: $geoTagPresent, ')
          ..write('fromAppList: $fromAppList')
          ..write(')'))
        .toString();
  }
}

class $RuleTargetsTable extends RuleTargets
    with TableInfo<$RuleTargetsTable, RuleTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<int> ruleId = GeneratedColumn<int>(
    'rule_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rules (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RuleTargetKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RuleTargetKind>($RuleTargetsTable.$converterkind);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<int> providerId = GeneratedColumn<int>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    ruleId,
    kind,
    serverId,
    providerId,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ruleId};
  @override
  RuleTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleTarget(
      ruleId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}rule_id'],
          )!,
      kind: $RuleTargetsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}provider_id'],
      ),
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
    );
  }

  @override
  $RuleTargetsTable createAlias(String alias) {
    return $RuleTargetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RuleTargetKind, String, String> $converterkind =
      const EnumNameConverter<RuleTargetKind>(RuleTargetKind.values);
}

class RuleTarget extends DataClass implements Insertable<RuleTarget> {
  final int ruleId;
  final RuleTargetKind kind;

  /// The server of a [RuleTargetKind.server] target.
  final int? serverId;

  /// The provider of a [RuleTargetKind.group] or [RuleTargetKind.providerName]
  /// target, and of a [RuleTargetKind.chain] whose servers a profile named.
  final int? providerId;

  /// The label the target had when it was chosen, or the name a profile gave.
  final String name;
  const RuleTarget({
    required this.ruleId,
    required this.kind,
    this.serverId,
    this.providerId,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rule_id'] = Variable<int>(ruleId);
    {
      map['kind'] = Variable<String>(
        $RuleTargetsTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<int>(providerId);
    }
    map['name'] = Variable<String>(name);
    return map;
  }

  RuleTargetsCompanion toCompanion(bool nullToAbsent) {
    return RuleTargetsCompanion(
      ruleId: Value(ruleId),
      kind: Value(kind),
      serverId:
          serverId == null && nullToAbsent
              ? const Value.absent()
              : Value(serverId),
      providerId:
          providerId == null && nullToAbsent
              ? const Value.absent()
              : Value(providerId),
      name: Value(name),
    );
  }

  factory RuleTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleTarget(
      ruleId: serializer.fromJson<int>(json['ruleId']),
      kind: $RuleTargetsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      serverId: serializer.fromJson<int?>(json['serverId']),
      providerId: serializer.fromJson<int?>(json['providerId']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ruleId': serializer.toJson<int>(ruleId),
      'kind': serializer.toJson<String>(
        $RuleTargetsTable.$converterkind.toJson(kind),
      ),
      'serverId': serializer.toJson<int?>(serverId),
      'providerId': serializer.toJson<int?>(providerId),
      'name': serializer.toJson<String>(name),
    };
  }

  RuleTarget copyWith({
    int? ruleId,
    RuleTargetKind? kind,
    Value<int?> serverId = const Value.absent(),
    Value<int?> providerId = const Value.absent(),
    String? name,
  }) => RuleTarget(
    ruleId: ruleId ?? this.ruleId,
    kind: kind ?? this.kind,
    serverId: serverId.present ? serverId.value : this.serverId,
    providerId: providerId.present ? providerId.value : this.providerId,
    name: name ?? this.name,
  );
  RuleTarget copyWithCompanion(RuleTargetsCompanion data) {
    return RuleTarget(
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      providerId:
          data.providerId.present ? data.providerId.value : this.providerId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleTarget(')
          ..write('ruleId: $ruleId, ')
          ..write('kind: $kind, ')
          ..write('serverId: $serverId, ')
          ..write('providerId: $providerId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ruleId, kind, serverId, providerId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleTarget &&
          other.ruleId == this.ruleId &&
          other.kind == this.kind &&
          other.serverId == this.serverId &&
          other.providerId == this.providerId &&
          other.name == this.name);
}

class RuleTargetsCompanion extends UpdateCompanion<RuleTarget> {
  final Value<int> ruleId;
  final Value<RuleTargetKind> kind;
  final Value<int?> serverId;
  final Value<int?> providerId;
  final Value<String> name;
  const RuleTargetsCompanion({
    this.ruleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.serverId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.name = const Value.absent(),
  });
  RuleTargetsCompanion.insert({
    this.ruleId = const Value.absent(),
    required RuleTargetKind kind,
    this.serverId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.name = const Value.absent(),
  }) : kind = Value(kind);
  static Insertable<RuleTarget> custom({
    Expression<int>? ruleId,
    Expression<String>? kind,
    Expression<int>? serverId,
    Expression<int>? providerId,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (ruleId != null) 'rule_id': ruleId,
      if (kind != null) 'kind': kind,
      if (serverId != null) 'server_id': serverId,
      if (providerId != null) 'provider_id': providerId,
      if (name != null) 'name': name,
    });
  }

  RuleTargetsCompanion copyWith({
    Value<int>? ruleId,
    Value<RuleTargetKind>? kind,
    Value<int?>? serverId,
    Value<int?>? providerId,
    Value<String>? name,
  }) {
    return RuleTargetsCompanion(
      ruleId: ruleId ?? this.ruleId,
      kind: kind ?? this.kind,
      serverId: serverId ?? this.serverId,
      providerId: providerId ?? this.providerId,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ruleId.present) {
      map['rule_id'] = Variable<int>(ruleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RuleTargetsTable.$converterkind.toSql(kind.value),
      );
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<int>(providerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleTargetsCompanion(')
          ..write('ruleId: $ruleId, ')
          ..write('kind: $kind, ')
          ..write('serverId: $serverId, ')
          ..write('providerId: $providerId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $RuleTargetHopsTable extends RuleTargetHops
    with TableInfo<$RuleTargetHopsTable, RuleTargetHop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleTargetHopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<int> ruleId = GeneratedColumn<int>(
    'rule_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rules (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [ruleId, position, serverId, label];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule_target_hops';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleTargetHop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ruleId, position};
  @override
  RuleTargetHop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleTargetHop(
      ruleId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}rule_id'],
          )!,
      position:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}position'],
          )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      label:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}label'],
          )!,
    );
  }

  @override
  $RuleTargetHopsTable createAlias(String alias) {
    return $RuleTargetHopsTable(attachedDatabase, alias);
  }
}

class RuleTargetHop extends DataClass implements Insertable<RuleTargetHop> {
  final int ruleId;
  final int position;
  final int? serverId;
  final String label;
  const RuleTargetHop({
    required this.ruleId,
    required this.position,
    this.serverId,
    required this.label,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rule_id'] = Variable<int>(ruleId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['label'] = Variable<String>(label);
    return map;
  }

  RuleTargetHopsCompanion toCompanion(bool nullToAbsent) {
    return RuleTargetHopsCompanion(
      ruleId: Value(ruleId),
      position: Value(position),
      serverId:
          serverId == null && nullToAbsent
              ? const Value.absent()
              : Value(serverId),
      label: Value(label),
    );
  }

  factory RuleTargetHop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleTargetHop(
      ruleId: serializer.fromJson<int>(json['ruleId']),
      position: serializer.fromJson<int>(json['position']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      label: serializer.fromJson<String>(json['label']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ruleId': serializer.toJson<int>(ruleId),
      'position': serializer.toJson<int>(position),
      'serverId': serializer.toJson<int?>(serverId),
      'label': serializer.toJson<String>(label),
    };
  }

  RuleTargetHop copyWith({
    int? ruleId,
    int? position,
    Value<int?> serverId = const Value.absent(),
    String? label,
  }) => RuleTargetHop(
    ruleId: ruleId ?? this.ruleId,
    position: position ?? this.position,
    serverId: serverId.present ? serverId.value : this.serverId,
    label: label ?? this.label,
  );
  RuleTargetHop copyWithCompanion(RuleTargetHopsCompanion data) {
    return RuleTargetHop(
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
      position: data.position.present ? data.position.value : this.position,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      label: data.label.present ? data.label.value : this.label,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleTargetHop(')
          ..write('ruleId: $ruleId, ')
          ..write('position: $position, ')
          ..write('serverId: $serverId, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ruleId, position, serverId, label);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleTargetHop &&
          other.ruleId == this.ruleId &&
          other.position == this.position &&
          other.serverId == this.serverId &&
          other.label == this.label);
}

class RuleTargetHopsCompanion extends UpdateCompanion<RuleTargetHop> {
  final Value<int> ruleId;
  final Value<int> position;
  final Value<int?> serverId;
  final Value<String> label;
  final Value<int> rowid;
  const RuleTargetHopsCompanion({
    this.ruleId = const Value.absent(),
    this.position = const Value.absent(),
    this.serverId = const Value.absent(),
    this.label = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RuleTargetHopsCompanion.insert({
    required int ruleId,
    required int position,
    this.serverId = const Value.absent(),
    this.label = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ruleId = Value(ruleId),
       position = Value(position);
  static Insertable<RuleTargetHop> custom({
    Expression<int>? ruleId,
    Expression<int>? position,
    Expression<int>? serverId,
    Expression<String>? label,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ruleId != null) 'rule_id': ruleId,
      if (position != null) 'position': position,
      if (serverId != null) 'server_id': serverId,
      if (label != null) 'label': label,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RuleTargetHopsCompanion copyWith({
    Value<int>? ruleId,
    Value<int>? position,
    Value<int?>? serverId,
    Value<String>? label,
    Value<int>? rowid,
  }) {
    return RuleTargetHopsCompanion(
      ruleId: ruleId ?? this.ruleId,
      position: position ?? this.position,
      serverId: serverId ?? this.serverId,
      label: label ?? this.label,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ruleId.present) {
      map['rule_id'] = Variable<int>(ruleId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleTargetHopsCompanion(')
          ..write('ruleId: $ruleId, ')
          ..write('position: $position, ')
          ..write('serverId: $serverId, ')
          ..write('label: $label, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GeoSourcesTable extends GeoSources
    with TableInfo<$GeoSourcesTable, GeoSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeoSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _upstreamSha256Meta = const VerificationMeta(
    'upstreamSha256',
  );
  @override
  late final GeneratedColumn<String> upstreamSha256 = GeneratedColumn<String>(
    'upstream_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _upstreamBytesMeta = const VerificationMeta(
    'upstreamBytes',
  );
  @override
  late final GeneratedColumn<int> upstreamBytes = GeneratedColumn<int>(
    'upstream_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<String> lastModified = GeneratedColumn<String>(
    'last_modified',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heldAtMeta = const VerificationMeta('heldAt');
  @override
  late final GeneratedColumn<DateTime> heldAt = GeneratedColumn<DateTime>(
    'held_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextTryAtMeta = const VerificationMeta(
    'nextTryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextTryAt = GeneratedColumn<DateTime>(
    'next_try_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refusedTooLargeMeta = const VerificationMeta(
    'refusedTooLarge',
  );
  @override
  late final GeneratedColumn<bool> refusedTooLarge = GeneratedColumn<bool>(
    'refused_too_large',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("refused_too_large" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    url,
    sha256,
    bytes,
    upstreamSha256,
    upstreamBytes,
    etag,
    lastModified,
    fetchedAt,
    heldAt,
    nextTryAt,
    refusedTooLarge,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'geo_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<GeoSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    }
    if (data.containsKey('upstream_sha256')) {
      context.handle(
        _upstreamSha256Meta,
        upstreamSha256.isAcceptableOrUnknown(
          data['upstream_sha256']!,
          _upstreamSha256Meta,
        ),
      );
    }
    if (data.containsKey('upstream_bytes')) {
      context.handle(
        _upstreamBytesMeta,
        upstreamBytes.isAcceptableOrUnknown(
          data['upstream_bytes']!,
          _upstreamBytesMeta,
        ),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    if (data.containsKey('held_at')) {
      context.handle(
        _heldAtMeta,
        heldAt.isAcceptableOrUnknown(data['held_at']!, _heldAtMeta),
      );
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
        _nextTryAtMeta,
        nextTryAt.isAcceptableOrUnknown(data['next_try_at']!, _nextTryAtMeta),
      );
    }
    if (data.containsKey('refused_too_large')) {
      context.handle(
        _refusedTooLargeMeta,
        refusedTooLarge.isAcceptableOrUnknown(
          data['refused_too_large']!,
          _refusedTooLargeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GeoSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GeoSource(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      url:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}url'],
          )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      ),
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      ),
      upstreamSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upstream_sha256'],
      ),
      upstreamBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upstream_bytes'],
      ),
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_modified'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      ),
      heldAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}held_at'],
      ),
      nextTryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_try_at'],
      ),
      refusedTooLarge:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}refused_too_large'],
          )!,
    );
  }

  @override
  $GeoSourcesTable createAlias(String alias) {
    return $GeoSourcesTable(attachedDatabase, alias);
  }
}

class GeoSource extends DataClass implements Insertable<GeoSource> {
  final int id;
  final String url;

  /// The digest and size of the file held on disk: the upstream file cut down
  /// to the categories the rules use, which may be nothing. Null until a fetch
  /// lands. `sha256` names the blob and the namespace of its tags.
  final String? sha256;
  final int? bytes;

  /// The digest and size of the file the address served, which the held file
  /// was cut from. The published `.sha256` sidecar is checked against this one.
  /// For a file refused for size, the size that refused it.
  final String? upstreamSha256;
  final int? upstreamBytes;
  final String? etag;
  final String? lastModified;
  final DateTime? fetchedAt;

  /// When the held file was fetched: `fetchedAt` is also stamped by an attempt
  /// that gave nothing to keep, a refusal included, and this is not.
  final DateTime? heldAt;

  /// Until when nobody but a person looks for a newer release of a file the app
  /// carries. Only the row of such a file has it. That row holds the fetched
  /// release, whole, or null in [sha256] while there is none.
  final DateTime? nextTryAt;
  final bool refusedTooLarge;
  const GeoSource({
    required this.id,
    required this.url,
    this.sha256,
    this.bytes,
    this.upstreamSha256,
    this.upstreamBytes,
    this.etag,
    this.lastModified,
    this.fetchedAt,
    this.heldAt,
    this.nextTryAt,
    required this.refusedTooLarge,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || sha256 != null) {
      map['sha256'] = Variable<String>(sha256);
    }
    if (!nullToAbsent || bytes != null) {
      map['bytes'] = Variable<int>(bytes);
    }
    if (!nullToAbsent || upstreamSha256 != null) {
      map['upstream_sha256'] = Variable<String>(upstreamSha256);
    }
    if (!nullToAbsent || upstreamBytes != null) {
      map['upstream_bytes'] = Variable<int>(upstreamBytes);
    }
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastModified != null) {
      map['last_modified'] = Variable<String>(lastModified);
    }
    if (!nullToAbsent || fetchedAt != null) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt);
    }
    if (!nullToAbsent || heldAt != null) {
      map['held_at'] = Variable<DateTime>(heldAt);
    }
    if (!nullToAbsent || nextTryAt != null) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt);
    }
    map['refused_too_large'] = Variable<bool>(refusedTooLarge);
    return map;
  }

  GeoSourcesCompanion toCompanion(bool nullToAbsent) {
    return GeoSourcesCompanion(
      id: Value(id),
      url: Value(url),
      sha256:
          sha256 == null && nullToAbsent ? const Value.absent() : Value(sha256),
      bytes:
          bytes == null && nullToAbsent ? const Value.absent() : Value(bytes),
      upstreamSha256:
          upstreamSha256 == null && nullToAbsent
              ? const Value.absent()
              : Value(upstreamSha256),
      upstreamBytes:
          upstreamBytes == null && nullToAbsent
              ? const Value.absent()
              : Value(upstreamBytes),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastModified:
          lastModified == null && nullToAbsent
              ? const Value.absent()
              : Value(lastModified),
      fetchedAt:
          fetchedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(fetchedAt),
      heldAt:
          heldAt == null && nullToAbsent ? const Value.absent() : Value(heldAt),
      nextTryAt:
          nextTryAt == null && nullToAbsent
              ? const Value.absent()
              : Value(nextTryAt),
      refusedTooLarge: Value(refusedTooLarge),
    );
  }

  factory GeoSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GeoSource(
      id: serializer.fromJson<int>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      sha256: serializer.fromJson<String?>(json['sha256']),
      bytes: serializer.fromJson<int?>(json['bytes']),
      upstreamSha256: serializer.fromJson<String?>(json['upstreamSha256']),
      upstreamBytes: serializer.fromJson<int?>(json['upstreamBytes']),
      etag: serializer.fromJson<String?>(json['etag']),
      lastModified: serializer.fromJson<String?>(json['lastModified']),
      fetchedAt: serializer.fromJson<DateTime?>(json['fetchedAt']),
      heldAt: serializer.fromJson<DateTime?>(json['heldAt']),
      nextTryAt: serializer.fromJson<DateTime?>(json['nextTryAt']),
      refusedTooLarge: serializer.fromJson<bool>(json['refusedTooLarge']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'url': serializer.toJson<String>(url),
      'sha256': serializer.toJson<String?>(sha256),
      'bytes': serializer.toJson<int?>(bytes),
      'upstreamSha256': serializer.toJson<String?>(upstreamSha256),
      'upstreamBytes': serializer.toJson<int?>(upstreamBytes),
      'etag': serializer.toJson<String?>(etag),
      'lastModified': serializer.toJson<String?>(lastModified),
      'fetchedAt': serializer.toJson<DateTime?>(fetchedAt),
      'heldAt': serializer.toJson<DateTime?>(heldAt),
      'nextTryAt': serializer.toJson<DateTime?>(nextTryAt),
      'refusedTooLarge': serializer.toJson<bool>(refusedTooLarge),
    };
  }

  GeoSource copyWith({
    int? id,
    String? url,
    Value<String?> sha256 = const Value.absent(),
    Value<int?> bytes = const Value.absent(),
    Value<String?> upstreamSha256 = const Value.absent(),
    Value<int?> upstreamBytes = const Value.absent(),
    Value<String?> etag = const Value.absent(),
    Value<String?> lastModified = const Value.absent(),
    Value<DateTime?> fetchedAt = const Value.absent(),
    Value<DateTime?> heldAt = const Value.absent(),
    Value<DateTime?> nextTryAt = const Value.absent(),
    bool? refusedTooLarge,
  }) => GeoSource(
    id: id ?? this.id,
    url: url ?? this.url,
    sha256: sha256.present ? sha256.value : this.sha256,
    bytes: bytes.present ? bytes.value : this.bytes,
    upstreamSha256:
        upstreamSha256.present ? upstreamSha256.value : this.upstreamSha256,
    upstreamBytes:
        upstreamBytes.present ? upstreamBytes.value : this.upstreamBytes,
    etag: etag.present ? etag.value : this.etag,
    lastModified: lastModified.present ? lastModified.value : this.lastModified,
    fetchedAt: fetchedAt.present ? fetchedAt.value : this.fetchedAt,
    heldAt: heldAt.present ? heldAt.value : this.heldAt,
    nextTryAt: nextTryAt.present ? nextTryAt.value : this.nextTryAt,
    refusedTooLarge: refusedTooLarge ?? this.refusedTooLarge,
  );
  GeoSource copyWithCompanion(GeoSourcesCompanion data) {
    return GeoSource(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      upstreamSha256:
          data.upstreamSha256.present
              ? data.upstreamSha256.value
              : this.upstreamSha256,
      upstreamBytes:
          data.upstreamBytes.present
              ? data.upstreamBytes.value
              : this.upstreamBytes,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastModified:
          data.lastModified.present
              ? data.lastModified.value
              : this.lastModified,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      heldAt: data.heldAt.present ? data.heldAt.value : this.heldAt,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
      refusedTooLarge:
          data.refusedTooLarge.present
              ? data.refusedTooLarge.value
              : this.refusedTooLarge,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GeoSource(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('sha256: $sha256, ')
          ..write('bytes: $bytes, ')
          ..write('upstreamSha256: $upstreamSha256, ')
          ..write('upstreamBytes: $upstreamBytes, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('heldAt: $heldAt, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('refusedTooLarge: $refusedTooLarge')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    url,
    sha256,
    bytes,
    upstreamSha256,
    upstreamBytes,
    etag,
    lastModified,
    fetchedAt,
    heldAt,
    nextTryAt,
    refusedTooLarge,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoSource &&
          other.id == this.id &&
          other.url == this.url &&
          other.sha256 == this.sha256 &&
          other.bytes == this.bytes &&
          other.upstreamSha256 == this.upstreamSha256 &&
          other.upstreamBytes == this.upstreamBytes &&
          other.etag == this.etag &&
          other.lastModified == this.lastModified &&
          other.fetchedAt == this.fetchedAt &&
          other.heldAt == this.heldAt &&
          other.nextTryAt == this.nextTryAt &&
          other.refusedTooLarge == this.refusedTooLarge);
}

class GeoSourcesCompanion extends UpdateCompanion<GeoSource> {
  final Value<int> id;
  final Value<String> url;
  final Value<String?> sha256;
  final Value<int?> bytes;
  final Value<String?> upstreamSha256;
  final Value<int?> upstreamBytes;
  final Value<String?> etag;
  final Value<String?> lastModified;
  final Value<DateTime?> fetchedAt;
  final Value<DateTime?> heldAt;
  final Value<DateTime?> nextTryAt;
  final Value<bool> refusedTooLarge;
  const GeoSourcesCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.bytes = const Value.absent(),
    this.upstreamSha256 = const Value.absent(),
    this.upstreamBytes = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.heldAt = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.refusedTooLarge = const Value.absent(),
  });
  GeoSourcesCompanion.insert({
    this.id = const Value.absent(),
    required String url,
    this.sha256 = const Value.absent(),
    this.bytes = const Value.absent(),
    this.upstreamSha256 = const Value.absent(),
    this.upstreamBytes = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.heldAt = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.refusedTooLarge = const Value.absent(),
  }) : url = Value(url);
  static Insertable<GeoSource> custom({
    Expression<int>? id,
    Expression<String>? url,
    Expression<String>? sha256,
    Expression<int>? bytes,
    Expression<String>? upstreamSha256,
    Expression<int>? upstreamBytes,
    Expression<String>? etag,
    Expression<String>? lastModified,
    Expression<DateTime>? fetchedAt,
    Expression<DateTime>? heldAt,
    Expression<DateTime>? nextTryAt,
    Expression<bool>? refusedTooLarge,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (sha256 != null) 'sha256': sha256,
      if (bytes != null) 'bytes': bytes,
      if (upstreamSha256 != null) 'upstream_sha256': upstreamSha256,
      if (upstreamBytes != null) 'upstream_bytes': upstreamBytes,
      if (etag != null) 'etag': etag,
      if (lastModified != null) 'last_modified': lastModified,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (heldAt != null) 'held_at': heldAt,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (refusedTooLarge != null) 'refused_too_large': refusedTooLarge,
    });
  }

  GeoSourcesCompanion copyWith({
    Value<int>? id,
    Value<String>? url,
    Value<String?>? sha256,
    Value<int?>? bytes,
    Value<String?>? upstreamSha256,
    Value<int?>? upstreamBytes,
    Value<String?>? etag,
    Value<String?>? lastModified,
    Value<DateTime?>? fetchedAt,
    Value<DateTime?>? heldAt,
    Value<DateTime?>? nextTryAt,
    Value<bool>? refusedTooLarge,
  }) {
    return GeoSourcesCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      sha256: sha256 ?? this.sha256,
      bytes: bytes ?? this.bytes,
      upstreamSha256: upstreamSha256 ?? this.upstreamSha256,
      upstreamBytes: upstreamBytes ?? this.upstreamBytes,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      heldAt: heldAt ?? this.heldAt,
      nextTryAt: nextTryAt ?? this.nextTryAt,
      refusedTooLarge: refusedTooLarge ?? this.refusedTooLarge,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (upstreamSha256.present) {
      map['upstream_sha256'] = Variable<String>(upstreamSha256.value);
    }
    if (upstreamBytes.present) {
      map['upstream_bytes'] = Variable<int>(upstreamBytes.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<String>(lastModified.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (heldAt.present) {
      map['held_at'] = Variable<DateTime>(heldAt.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt.value);
    }
    if (refusedTooLarge.present) {
      map['refused_too_large'] = Variable<bool>(refusedTooLarge.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeoSourcesCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('sha256: $sha256, ')
          ..write('bytes: $bytes, ')
          ..write('upstreamSha256: $upstreamSha256, ')
          ..write('upstreamBytes: $upstreamBytes, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('heldAt: $heldAt, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('refusedTooLarge: $refusedTooLarge')
          ..write(')'))
        .toString();
  }
}

class $GeoTagsTable extends GeoTags with TableInfo<$GeoTagsTable, GeoTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeoTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES geo_sources (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<GeoTagKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GeoTagKind>($GeoTagsTable.$converterkind);
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entriesMeta = const VerificationMeta(
    'entries',
  );
  @override
  late final GeneratedColumn<int> entries = GeneratedColumn<int>(
    'entries',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heldMeta = const VerificationMeta('held');
  @override
  late final GeneratedColumn<bool> held = GeneratedColumn<bool>(
    'held',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("held" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    kind,
    tag,
    entries,
    bytes,
    held,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'geo_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<GeoTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('entries')) {
      context.handle(
        _entriesMeta,
        entries.isAcceptableOrUnknown(data['entries']!, _entriesMeta),
      );
    } else if (isInserting) {
      context.missing(_entriesMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('held')) {
      context.handle(
        _heldMeta,
        held.isAcceptableOrUnknown(data['held']!, _heldMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GeoTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GeoTag(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      sourceId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}source_id'],
          )!,
      kind: $GeoTagsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      tag:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tag'],
          )!,
      entries:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}entries'],
          )!,
      bytes:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}bytes'],
          )!,
      held:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}held'],
          )!,
    );
  }

  @override
  $GeoTagsTable createAlias(String alias) {
    return $GeoTagsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GeoTagKind, String, String> $converterkind =
      const EnumNameConverter<GeoTagKind>(GeoTagKind.values);
}

class GeoTag extends DataClass implements Insertable<GeoTag> {
  final int id;
  final int sourceId;
  final GeoTagKind kind;
  final String tag;
  final int entries;
  final int bytes;

  /// Whether the held file carries this record. The rows list every tag the
  /// upstream file had, so a rule is checked against the whole list and a tag
  /// the held file lacks is fetched rather than reported missing.
  final bool held;
  const GeoTag({
    required this.id,
    required this.sourceId,
    required this.kind,
    required this.tag,
    required this.entries,
    required this.bytes,
    required this.held,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<int>(sourceId);
    {
      map['kind'] = Variable<String>($GeoTagsTable.$converterkind.toSql(kind));
    }
    map['tag'] = Variable<String>(tag);
    map['entries'] = Variable<int>(entries);
    map['bytes'] = Variable<int>(bytes);
    map['held'] = Variable<bool>(held);
    return map;
  }

  GeoTagsCompanion toCompanion(bool nullToAbsent) {
    return GeoTagsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      kind: Value(kind),
      tag: Value(tag),
      entries: Value(entries),
      bytes: Value(bytes),
      held: Value(held),
    );
  }

  factory GeoTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GeoTag(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<int>(json['sourceId']),
      kind: $GeoTagsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      tag: serializer.fromJson<String>(json['tag']),
      entries: serializer.fromJson<int>(json['entries']),
      bytes: serializer.fromJson<int>(json['bytes']),
      held: serializer.fromJson<bool>(json['held']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<int>(sourceId),
      'kind': serializer.toJson<String>(
        $GeoTagsTable.$converterkind.toJson(kind),
      ),
      'tag': serializer.toJson<String>(tag),
      'entries': serializer.toJson<int>(entries),
      'bytes': serializer.toJson<int>(bytes),
      'held': serializer.toJson<bool>(held),
    };
  }

  GeoTag copyWith({
    int? id,
    int? sourceId,
    GeoTagKind? kind,
    String? tag,
    int? entries,
    int? bytes,
    bool? held,
  }) => GeoTag(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    kind: kind ?? this.kind,
    tag: tag ?? this.tag,
    entries: entries ?? this.entries,
    bytes: bytes ?? this.bytes,
    held: held ?? this.held,
  );
  GeoTag copyWithCompanion(GeoTagsCompanion data) {
    return GeoTag(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      tag: data.tag.present ? data.tag.value : this.tag,
      entries: data.entries.present ? data.entries.value : this.entries,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      held: data.held.present ? data.held.value : this.held,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GeoTag(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('tag: $tag, ')
          ..write('entries: $entries, ')
          ..write('bytes: $bytes, ')
          ..write('held: $held')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sourceId, kind, tag, entries, bytes, held);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoTag &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.kind == this.kind &&
          other.tag == this.tag &&
          other.entries == this.entries &&
          other.bytes == this.bytes &&
          other.held == this.held);
}

class GeoTagsCompanion extends UpdateCompanion<GeoTag> {
  final Value<int> id;
  final Value<int> sourceId;
  final Value<GeoTagKind> kind;
  final Value<String> tag;
  final Value<int> entries;
  final Value<int> bytes;
  final Value<bool> held;
  const GeoTagsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.tag = const Value.absent(),
    this.entries = const Value.absent(),
    this.bytes = const Value.absent(),
    this.held = const Value.absent(),
  });
  GeoTagsCompanion.insert({
    this.id = const Value.absent(),
    required int sourceId,
    required GeoTagKind kind,
    required String tag,
    required int entries,
    required int bytes,
    this.held = const Value.absent(),
  }) : sourceId = Value(sourceId),
       kind = Value(kind),
       tag = Value(tag),
       entries = Value(entries),
       bytes = Value(bytes);
  static Insertable<GeoTag> custom({
    Expression<int>? id,
    Expression<int>? sourceId,
    Expression<String>? kind,
    Expression<String>? tag,
    Expression<int>? entries,
    Expression<int>? bytes,
    Expression<bool>? held,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (kind != null) 'kind': kind,
      if (tag != null) 'tag': tag,
      if (entries != null) 'entries': entries,
      if (bytes != null) 'bytes': bytes,
      if (held != null) 'held': held,
    });
  }

  GeoTagsCompanion copyWith({
    Value<int>? id,
    Value<int>? sourceId,
    Value<GeoTagKind>? kind,
    Value<String>? tag,
    Value<int>? entries,
    Value<int>? bytes,
    Value<bool>? held,
  }) {
    return GeoTagsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      kind: kind ?? this.kind,
      tag: tag ?? this.tag,
      entries: entries ?? this.entries,
      bytes: bytes ?? this.bytes,
      held: held ?? this.held,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $GeoTagsTable.$converterkind.toSql(kind.value),
      );
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (entries.present) {
      map['entries'] = Variable<int>(entries.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (held.present) {
      map['held'] = Variable<bool>(held.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeoTagsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('tag: $tag, ')
          ..write('entries: $entries, ')
          ..write('bytes: $bytes, ')
          ..write('held: $held')
          ..write(')'))
        .toString();
  }
}

class $HotspotBlockedDevicesTable extends HotspotBlockedDevices
    with TableInfo<$HotspotBlockedDevicesTable, HotspotBlockedDevice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotspotBlockedDevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _macMeta = const VerificationMeta('mac');
  @override
  late final GeneratedColumn<String> mac = GeneratedColumn<String>(
    'mac',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [mac, lastName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotspot_blocked_devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<HotspotBlockedDevice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mac')) {
      context.handle(
        _macMeta,
        mac.isAcceptableOrUnknown(data['mac']!, _macMeta),
      );
    } else if (isInserting) {
      context.missing(_macMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mac};
  @override
  HotspotBlockedDevice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotspotBlockedDevice(
      mac:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}mac'],
          )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      ),
    );
  }

  @override
  $HotspotBlockedDevicesTable createAlias(String alias) {
    return $HotspotBlockedDevicesTable(attachedDatabase, alias);
  }
}

class HotspotBlockedDevice extends DataClass
    implements Insertable<HotspotBlockedDevice> {
  /// Upper case, colon-separated.
  final String mac;
  final String? lastName;
  const HotspotBlockedDevice({required this.mac, this.lastName});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mac'] = Variable<String>(mac);
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    return map;
  }

  HotspotBlockedDevicesCompanion toCompanion(bool nullToAbsent) {
    return HotspotBlockedDevicesCompanion(
      mac: Value(mac),
      lastName:
          lastName == null && nullToAbsent
              ? const Value.absent()
              : Value(lastName),
    );
  }

  factory HotspotBlockedDevice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotspotBlockedDevice(
      mac: serializer.fromJson<String>(json['mac']),
      lastName: serializer.fromJson<String?>(json['lastName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mac': serializer.toJson<String>(mac),
      'lastName': serializer.toJson<String?>(lastName),
    };
  }

  HotspotBlockedDevice copyWith({
    String? mac,
    Value<String?> lastName = const Value.absent(),
  }) => HotspotBlockedDevice(
    mac: mac ?? this.mac,
    lastName: lastName.present ? lastName.value : this.lastName,
  );
  HotspotBlockedDevice copyWithCompanion(HotspotBlockedDevicesCompanion data) {
    return HotspotBlockedDevice(
      mac: data.mac.present ? data.mac.value : this.mac,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotspotBlockedDevice(')
          ..write('mac: $mac, ')
          ..write('lastName: $lastName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mac, lastName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotspotBlockedDevice &&
          other.mac == this.mac &&
          other.lastName == this.lastName);
}

class HotspotBlockedDevicesCompanion
    extends UpdateCompanion<HotspotBlockedDevice> {
  final Value<String> mac;
  final Value<String?> lastName;
  final Value<int> rowid;
  const HotspotBlockedDevicesCompanion({
    this.mac = const Value.absent(),
    this.lastName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotspotBlockedDevicesCompanion.insert({
    required String mac,
    this.lastName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mac = Value(mac);
  static Insertable<HotspotBlockedDevice> custom({
    Expression<String>? mac,
    Expression<String>? lastName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mac != null) 'mac': mac,
      if (lastName != null) 'last_name': lastName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotspotBlockedDevicesCompanion copyWith({
    Value<String>? mac,
    Value<String?>? lastName,
    Value<int>? rowid,
  }) {
    return HotspotBlockedDevicesCompanion(
      mac: mac ?? this.mac,
      lastName: lastName ?? this.lastName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mac.present) {
      map['mac'] = Variable<String>(mac.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotspotBlockedDevicesCompanion(')
          ..write('mac: $mac, ')
          ..write('lastName: $lastName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoticesTable extends Notices with TableInfo<$NoticesTable, Notice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoticesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<NoticeKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<NoticeKind>($NoticesTable.$converterkind);
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<int> providerId = GeneratedColumn<int>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _securityMeta = const VerificationMeta(
    'security',
  );
  @override
  late final GeneratedColumn<bool> security = GeneratedColumn<bool>(
    'security',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("security" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusCodeMeta = const VerificationMeta(
    'statusCode',
  );
  @override
  late final GeneratedColumn<int> statusCode = GeneratedColumn<int>(
    'status_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RefusalReason?, String>
  refusalReason = GeneratedColumn<String>(
    'refusal_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<RefusalReason?>($NoticesTable.$converterrefusalReasonn);
  static const VerificationMeta _dedupeKeyMeta = const VerificationMeta(
    'dedupeKey',
  );
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
    'dedupe_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arrivedAtMeta = const VerificationMeta(
    'arrivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> arrivedAt = GeneratedColumn<DateTime>(
    'arrived_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _withdrawnAtMeta = const VerificationMeta(
    'withdrawnAt',
  );
  @override
  late final GeneratedColumn<DateTime> withdrawnAt = GeneratedColumn<DateTime>(
    'withdrawn_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dismissedAtMeta = const VerificationMeta(
    'dismissedAt',
  );
  @override
  late final GeneratedColumn<DateTime> dismissedAt = GeneratedColumn<DateTime>(
    'dismissed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pushedAtMeta = const VerificationMeta(
    'pushedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pushedAt = GeneratedColumn<DateTime>(
    'pushed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    providerId,
    body,
    endsAt,
    version,
    security,
    statusCode,
    refusalReason,
    dedupeKey,
    arrivedAt,
    withdrawnAt,
    readAt,
    dismissedAt,
    pushedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Notice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('security')) {
      context.handle(
        _securityMeta,
        security.isAcceptableOrUnknown(data['security']!, _securityMeta),
      );
    }
    if (data.containsKey('status_code')) {
      context.handle(
        _statusCodeMeta,
        statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta),
      );
    }
    if (data.containsKey('dedupe_key')) {
      context.handle(
        _dedupeKeyMeta,
        dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupeKeyMeta);
    }
    if (data.containsKey('arrived_at')) {
      context.handle(
        _arrivedAtMeta,
        arrivedAt.isAcceptableOrUnknown(data['arrived_at']!, _arrivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_arrivedAtMeta);
    }
    if (data.containsKey('withdrawn_at')) {
      context.handle(
        _withdrawnAtMeta,
        withdrawnAt.isAcceptableOrUnknown(
          data['withdrawn_at']!,
          _withdrawnAtMeta,
        ),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    if (data.containsKey('dismissed_at')) {
      context.handle(
        _dismissedAtMeta,
        dismissedAt.isAcceptableOrUnknown(
          data['dismissed_at']!,
          _dismissedAtMeta,
        ),
      );
    }
    if (data.containsKey('pushed_at')) {
      context.handle(
        _pushedAtMeta,
        pushedAt.isAcceptableOrUnknown(data['pushed_at']!, _pushedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Notice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Notice(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      kind: $NoticesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}provider_id'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      ),
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      ),
      security:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}security'],
          )!,
      statusCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status_code'],
      ),
      refusalReason: $NoticesTable.$converterrefusalReasonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}refusal_reason'],
        ),
      ),
      dedupeKey:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}dedupe_key'],
          )!,
      arrivedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}arrived_at'],
          )!,
      withdrawnAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}withdrawn_at'],
      ),
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
      dismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dismissed_at'],
      ),
      pushedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}pushed_at'],
      ),
    );
  }

  @override
  $NoticesTable createAlias(String alias) {
    return $NoticesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NoticeKind, String, String> $converterkind =
      const EnumNameConverter<NoticeKind>(NoticeKind.values);
  static JsonTypeConverter2<RefusalReason, String, String>
  $converterrefusalReason = const EnumNameConverter<RefusalReason>(
    RefusalReason.values,
  );
  static JsonTypeConverter2<RefusalReason?, String?, String?>
  $converterrefusalReasonn = JsonTypeConverter2.asNullable(
    $converterrefusalReason,
  );
}

class Notice extends DataClass implements Insertable<Notice> {
  final int id;
  final NoticeKind kind;

  /// Null only on [NoticeKind.newVersion], which belongs to the app.
  final int? providerId;

  /// An announcement's text, or the response text of an update refusal. Null on
  /// the kinds that say nothing of their own.
  final String? body;

  /// Read by nothing.
  final DateTime? endsAt;

  /// The release a [NoticeKind.newVersion] names, and whether it carries a
  /// security fix.
  final String? version;
  final bool security;

  /// The status of the refusal an [NoticeKind.updateRefused] reports.
  final int? statusCode;

  /// Null where the refusal gave none.
  final RefusalReason? refusalReason;
  final String dedupeKey;
  final DateTime arrivedAt;

  /// When the source stopped standing behind the notice: the provider sent
  /// another text or none, or the refusals ended. The row stays as history.
  final DateTime? withdrawnAt;
  final DateTime? readAt;
  final DateTime? dismissedAt;

  /// When the system notification was posted, or decided against.
  final DateTime? pushedAt;
  const Notice({
    required this.id,
    required this.kind,
    this.providerId,
    this.body,
    this.endsAt,
    this.version,
    required this.security,
    this.statusCode,
    this.refusalReason,
    required this.dedupeKey,
    required this.arrivedAt,
    this.withdrawnAt,
    this.readAt,
    this.dismissedAt,
    this.pushedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>($NoticesTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<int>(providerId);
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<DateTime>(endsAt);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<String>(version);
    }
    map['security'] = Variable<bool>(security);
    if (!nullToAbsent || statusCode != null) {
      map['status_code'] = Variable<int>(statusCode);
    }
    if (!nullToAbsent || refusalReason != null) {
      map['refusal_reason'] = Variable<String>(
        $NoticesTable.$converterrefusalReasonn.toSql(refusalReason),
      );
    }
    map['dedupe_key'] = Variable<String>(dedupeKey);
    map['arrived_at'] = Variable<DateTime>(arrivedAt);
    if (!nullToAbsent || withdrawnAt != null) {
      map['withdrawn_at'] = Variable<DateTime>(withdrawnAt);
    }
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    if (!nullToAbsent || dismissedAt != null) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt);
    }
    if (!nullToAbsent || pushedAt != null) {
      map['pushed_at'] = Variable<DateTime>(pushedAt);
    }
    return map;
  }

  NoticesCompanion toCompanion(bool nullToAbsent) {
    return NoticesCompanion(
      id: Value(id),
      kind: Value(kind),
      providerId:
          providerId == null && nullToAbsent
              ? const Value.absent()
              : Value(providerId),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      endsAt:
          endsAt == null && nullToAbsent ? const Value.absent() : Value(endsAt),
      version:
          version == null && nullToAbsent
              ? const Value.absent()
              : Value(version),
      security: Value(security),
      statusCode:
          statusCode == null && nullToAbsent
              ? const Value.absent()
              : Value(statusCode),
      refusalReason:
          refusalReason == null && nullToAbsent
              ? const Value.absent()
              : Value(refusalReason),
      dedupeKey: Value(dedupeKey),
      arrivedAt: Value(arrivedAt),
      withdrawnAt:
          withdrawnAt == null && nullToAbsent
              ? const Value.absent()
              : Value(withdrawnAt),
      readAt:
          readAt == null && nullToAbsent ? const Value.absent() : Value(readAt),
      dismissedAt:
          dismissedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(dismissedAt),
      pushedAt:
          pushedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(pushedAt),
    );
  }

  factory Notice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Notice(
      id: serializer.fromJson<int>(json['id']),
      kind: $NoticesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      providerId: serializer.fromJson<int?>(json['providerId']),
      body: serializer.fromJson<String?>(json['body']),
      endsAt: serializer.fromJson<DateTime?>(json['endsAt']),
      version: serializer.fromJson<String?>(json['version']),
      security: serializer.fromJson<bool>(json['security']),
      statusCode: serializer.fromJson<int?>(json['statusCode']),
      refusalReason: $NoticesTable.$converterrefusalReasonn.fromJson(
        serializer.fromJson<String?>(json['refusalReason']),
      ),
      dedupeKey: serializer.fromJson<String>(json['dedupeKey']),
      arrivedAt: serializer.fromJson<DateTime>(json['arrivedAt']),
      withdrawnAt: serializer.fromJson<DateTime?>(json['withdrawnAt']),
      readAt: serializer.fromJson<DateTime?>(json['readAt']),
      dismissedAt: serializer.fromJson<DateTime?>(json['dismissedAt']),
      pushedAt: serializer.fromJson<DateTime?>(json['pushedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $NoticesTable.$converterkind.toJson(kind),
      ),
      'providerId': serializer.toJson<int?>(providerId),
      'body': serializer.toJson<String?>(body),
      'endsAt': serializer.toJson<DateTime?>(endsAt),
      'version': serializer.toJson<String?>(version),
      'security': serializer.toJson<bool>(security),
      'statusCode': serializer.toJson<int?>(statusCode),
      'refusalReason': serializer.toJson<String?>(
        $NoticesTable.$converterrefusalReasonn.toJson(refusalReason),
      ),
      'dedupeKey': serializer.toJson<String>(dedupeKey),
      'arrivedAt': serializer.toJson<DateTime>(arrivedAt),
      'withdrawnAt': serializer.toJson<DateTime?>(withdrawnAt),
      'readAt': serializer.toJson<DateTime?>(readAt),
      'dismissedAt': serializer.toJson<DateTime?>(dismissedAt),
      'pushedAt': serializer.toJson<DateTime?>(pushedAt),
    };
  }

  Notice copyWith({
    int? id,
    NoticeKind? kind,
    Value<int?> providerId = const Value.absent(),
    Value<String?> body = const Value.absent(),
    Value<DateTime?> endsAt = const Value.absent(),
    Value<String?> version = const Value.absent(),
    bool? security,
    Value<int?> statusCode = const Value.absent(),
    Value<RefusalReason?> refusalReason = const Value.absent(),
    String? dedupeKey,
    DateTime? arrivedAt,
    Value<DateTime?> withdrawnAt = const Value.absent(),
    Value<DateTime?> readAt = const Value.absent(),
    Value<DateTime?> dismissedAt = const Value.absent(),
    Value<DateTime?> pushedAt = const Value.absent(),
  }) => Notice(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    providerId: providerId.present ? providerId.value : this.providerId,
    body: body.present ? body.value : this.body,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    version: version.present ? version.value : this.version,
    security: security ?? this.security,
    statusCode: statusCode.present ? statusCode.value : this.statusCode,
    refusalReason:
        refusalReason.present ? refusalReason.value : this.refusalReason,
    dedupeKey: dedupeKey ?? this.dedupeKey,
    arrivedAt: arrivedAt ?? this.arrivedAt,
    withdrawnAt: withdrawnAt.present ? withdrawnAt.value : this.withdrawnAt,
    readAt: readAt.present ? readAt.value : this.readAt,
    dismissedAt: dismissedAt.present ? dismissedAt.value : this.dismissedAt,
    pushedAt: pushedAt.present ? pushedAt.value : this.pushedAt,
  );
  Notice copyWithCompanion(NoticesCompanion data) {
    return Notice(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      providerId:
          data.providerId.present ? data.providerId.value : this.providerId,
      body: data.body.present ? data.body.value : this.body,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      version: data.version.present ? data.version.value : this.version,
      security: data.security.present ? data.security.value : this.security,
      statusCode:
          data.statusCode.present ? data.statusCode.value : this.statusCode,
      refusalReason:
          data.refusalReason.present
              ? data.refusalReason.value
              : this.refusalReason,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
      arrivedAt: data.arrivedAt.present ? data.arrivedAt.value : this.arrivedAt,
      withdrawnAt:
          data.withdrawnAt.present ? data.withdrawnAt.value : this.withdrawnAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      dismissedAt:
          data.dismissedAt.present ? data.dismissedAt.value : this.dismissedAt,
      pushedAt: data.pushedAt.present ? data.pushedAt.value : this.pushedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Notice(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('providerId: $providerId, ')
          ..write('body: $body, ')
          ..write('endsAt: $endsAt, ')
          ..write('version: $version, ')
          ..write('security: $security, ')
          ..write('statusCode: $statusCode, ')
          ..write('refusalReason: $refusalReason, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('arrivedAt: $arrivedAt, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('readAt: $readAt, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('pushedAt: $pushedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    providerId,
    body,
    endsAt,
    version,
    security,
    statusCode,
    refusalReason,
    dedupeKey,
    arrivedAt,
    withdrawnAt,
    readAt,
    dismissedAt,
    pushedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Notice &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.providerId == this.providerId &&
          other.body == this.body &&
          other.endsAt == this.endsAt &&
          other.version == this.version &&
          other.security == this.security &&
          other.statusCode == this.statusCode &&
          other.refusalReason == this.refusalReason &&
          other.dedupeKey == this.dedupeKey &&
          other.arrivedAt == this.arrivedAt &&
          other.withdrawnAt == this.withdrawnAt &&
          other.readAt == this.readAt &&
          other.dismissedAt == this.dismissedAt &&
          other.pushedAt == this.pushedAt);
}

class NoticesCompanion extends UpdateCompanion<Notice> {
  final Value<int> id;
  final Value<NoticeKind> kind;
  final Value<int?> providerId;
  final Value<String?> body;
  final Value<DateTime?> endsAt;
  final Value<String?> version;
  final Value<bool> security;
  final Value<int?> statusCode;
  final Value<RefusalReason?> refusalReason;
  final Value<String> dedupeKey;
  final Value<DateTime> arrivedAt;
  final Value<DateTime?> withdrawnAt;
  final Value<DateTime?> readAt;
  final Value<DateTime?> dismissedAt;
  final Value<DateTime?> pushedAt;
  const NoticesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.providerId = const Value.absent(),
    this.body = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.version = const Value.absent(),
    this.security = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.refusalReason = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.arrivedAt = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.pushedAt = const Value.absent(),
  });
  NoticesCompanion.insert({
    this.id = const Value.absent(),
    required NoticeKind kind,
    this.providerId = const Value.absent(),
    this.body = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.version = const Value.absent(),
    this.security = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.refusalReason = const Value.absent(),
    required String dedupeKey,
    required DateTime arrivedAt,
    this.withdrawnAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.pushedAt = const Value.absent(),
  }) : kind = Value(kind),
       dedupeKey = Value(dedupeKey),
       arrivedAt = Value(arrivedAt);
  static Insertable<Notice> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? providerId,
    Expression<String>? body,
    Expression<DateTime>? endsAt,
    Expression<String>? version,
    Expression<bool>? security,
    Expression<int>? statusCode,
    Expression<String>? refusalReason,
    Expression<String>? dedupeKey,
    Expression<DateTime>? arrivedAt,
    Expression<DateTime>? withdrawnAt,
    Expression<DateTime>? readAt,
    Expression<DateTime>? dismissedAt,
    Expression<DateTime>? pushedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (providerId != null) 'provider_id': providerId,
      if (body != null) 'body': body,
      if (endsAt != null) 'ends_at': endsAt,
      if (version != null) 'version': version,
      if (security != null) 'security': security,
      if (statusCode != null) 'status_code': statusCode,
      if (refusalReason != null) 'refusal_reason': refusalReason,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (arrivedAt != null) 'arrived_at': arrivedAt,
      if (withdrawnAt != null) 'withdrawn_at': withdrawnAt,
      if (readAt != null) 'read_at': readAt,
      if (dismissedAt != null) 'dismissed_at': dismissedAt,
      if (pushedAt != null) 'pushed_at': pushedAt,
    });
  }

  NoticesCompanion copyWith({
    Value<int>? id,
    Value<NoticeKind>? kind,
    Value<int?>? providerId,
    Value<String?>? body,
    Value<DateTime?>? endsAt,
    Value<String?>? version,
    Value<bool>? security,
    Value<int?>? statusCode,
    Value<RefusalReason?>? refusalReason,
    Value<String>? dedupeKey,
    Value<DateTime>? arrivedAt,
    Value<DateTime?>? withdrawnAt,
    Value<DateTime?>? readAt,
    Value<DateTime?>? dismissedAt,
    Value<DateTime?>? pushedAt,
  }) {
    return NoticesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      providerId: providerId ?? this.providerId,
      body: body ?? this.body,
      endsAt: endsAt ?? this.endsAt,
      version: version ?? this.version,
      security: security ?? this.security,
      statusCode: statusCode ?? this.statusCode,
      refusalReason: refusalReason ?? this.refusalReason,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      arrivedAt: arrivedAt ?? this.arrivedAt,
      withdrawnAt: withdrawnAt ?? this.withdrawnAt,
      readAt: readAt ?? this.readAt,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      pushedAt: pushedAt ?? this.pushedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $NoticesTable.$converterkind.toSql(kind.value),
      );
    }
    if (providerId.present) {
      map['provider_id'] = Variable<int>(providerId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (security.present) {
      map['security'] = Variable<bool>(security.value);
    }
    if (statusCode.present) {
      map['status_code'] = Variable<int>(statusCode.value);
    }
    if (refusalReason.present) {
      map['refusal_reason'] = Variable<String>(
        $NoticesTable.$converterrefusalReasonn.toSql(refusalReason.value),
      );
    }
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (arrivedAt.present) {
      map['arrived_at'] = Variable<DateTime>(arrivedAt.value);
    }
    if (withdrawnAt.present) {
      map['withdrawn_at'] = Variable<DateTime>(withdrawnAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (dismissedAt.present) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt.value);
    }
    if (pushedAt.present) {
      map['pushed_at'] = Variable<DateTime>(pushedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoticesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('providerId: $providerId, ')
          ..write('body: $body, ')
          ..write('endsAt: $endsAt, ')
          ..write('version: $version, ')
          ..write('security: $security, ')
          ..write('statusCode: $statusCode, ')
          ..write('refusalReason: $refusalReason, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('arrivedAt: $arrivedAt, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('readAt: $readAt, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('pushedAt: $pushedAt')
          ..write(')'))
        .toString();
  }
}

class $AutomaticStartsTable extends AutomaticStarts
    with TableInfo<$AutomaticStartsTable, AutomaticStartRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AutomaticStartsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AutomaticStartTrigger, String>
  trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<AutomaticStartTrigger>(
    $AutomaticStartsTable.$convertertrigger,
  );
  static const VerificationMeta _connectedMeta = const VerificationMeta(
    'connected',
  );
  @override
  late final GeneratedColumn<bool> connected = GeneratedColumn<bool>(
    'connected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("connected" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, at, trigger, connected, reason];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'automatic_starts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AutomaticStartRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('connected')) {
      context.handle(
        _connectedMeta,
        connected.isAcceptableOrUnknown(data['connected']!, _connectedMeta),
      );
    } else if (isInserting) {
      context.missing(_connectedMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AutomaticStartRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AutomaticStartRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}at'],
          )!,
      trigger: $AutomaticStartsTable.$convertertrigger.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}trigger'],
        )!,
      ),
      connected:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}connected'],
          )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
    );
  }

  @override
  $AutomaticStartsTable createAlias(String alias) {
    return $AutomaticStartsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AutomaticStartTrigger, String, String>
  $convertertrigger = const EnumNameConverter<AutomaticStartTrigger>(
    AutomaticStartTrigger.values,
  );
}

class AutomaticStartRow extends DataClass
    implements Insertable<AutomaticStartRow> {
  final int id;

  /// Epoch milliseconds, so two events in one second stay ordered.
  final int at;
  final AutomaticStartTrigger trigger;
  final bool connected;

  /// Null when [connected]. The log's reason, with no address and no server.
  final String? reason;
  const AutomaticStartRow({
    required this.id,
    required this.at,
    required this.trigger,
    required this.connected,
    this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<int>(at);
    {
      map['trigger'] = Variable<String>(
        $AutomaticStartsTable.$convertertrigger.toSql(trigger),
      );
    }
    map['connected'] = Variable<bool>(connected);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    return map;
  }

  AutomaticStartsCompanion toCompanion(bool nullToAbsent) {
    return AutomaticStartsCompanion(
      id: Value(id),
      at: Value(at),
      trigger: Value(trigger),
      connected: Value(connected),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
    );
  }

  factory AutomaticStartRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AutomaticStartRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<int>(json['at']),
      trigger: $AutomaticStartsTable.$convertertrigger.fromJson(
        serializer.fromJson<String>(json['trigger']),
      ),
      connected: serializer.fromJson<bool>(json['connected']),
      reason: serializer.fromJson<String?>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<int>(at),
      'trigger': serializer.toJson<String>(
        $AutomaticStartsTable.$convertertrigger.toJson(trigger),
      ),
      'connected': serializer.toJson<bool>(connected),
      'reason': serializer.toJson<String?>(reason),
    };
  }

  AutomaticStartRow copyWith({
    int? id,
    int? at,
    AutomaticStartTrigger? trigger,
    bool? connected,
    Value<String?> reason = const Value.absent(),
  }) => AutomaticStartRow(
    id: id ?? this.id,
    at: at ?? this.at,
    trigger: trigger ?? this.trigger,
    connected: connected ?? this.connected,
    reason: reason.present ? reason.value : this.reason,
  );
  AutomaticStartRow copyWithCompanion(AutomaticStartsCompanion data) {
    return AutomaticStartRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      connected: data.connected.present ? data.connected.value : this.connected,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AutomaticStartRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('trigger: $trigger, ')
          ..write('connected: $connected, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, trigger, connected, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AutomaticStartRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.trigger == this.trigger &&
          other.connected == this.connected &&
          other.reason == this.reason);
}

class AutomaticStartsCompanion extends UpdateCompanion<AutomaticStartRow> {
  final Value<int> id;
  final Value<int> at;
  final Value<AutomaticStartTrigger> trigger;
  final Value<bool> connected;
  final Value<String?> reason;
  const AutomaticStartsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.trigger = const Value.absent(),
    this.connected = const Value.absent(),
    this.reason = const Value.absent(),
  });
  AutomaticStartsCompanion.insert({
    this.id = const Value.absent(),
    required int at,
    required AutomaticStartTrigger trigger,
    required bool connected,
    this.reason = const Value.absent(),
  }) : at = Value(at),
       trigger = Value(trigger),
       connected = Value(connected);
  static Insertable<AutomaticStartRow> custom({
    Expression<int>? id,
    Expression<int>? at,
    Expression<String>? trigger,
    Expression<bool>? connected,
    Expression<String>? reason,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (trigger != null) 'trigger': trigger,
      if (connected != null) 'connected': connected,
      if (reason != null) 'reason': reason,
    });
  }

  AutomaticStartsCompanion copyWith({
    Value<int>? id,
    Value<int>? at,
    Value<AutomaticStartTrigger>? trigger,
    Value<bool>? connected,
    Value<String?>? reason,
  }) {
    return AutomaticStartsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      trigger: trigger ?? this.trigger,
      connected: connected ?? this.connected,
      reason: reason ?? this.reason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(
        $AutomaticStartsTable.$convertertrigger.toSql(trigger.value),
      );
    }
    if (connected.present) {
      map['connected'] = Variable<bool>(connected.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AutomaticStartsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('trigger: $trigger, ')
          ..write('connected: $connected, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProvidersTable providers = $ProvidersTable(this);
  late final $ServersTable servers = $ServersTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $RuleGroupsTable ruleGroups = $RuleGroupsTable(this);
  late final $RuleGroupScopesTable ruleGroupScopes = $RuleGroupScopesTable(
    this,
  );
  late final $RulesTable rules = $RulesTable(this);
  late final $RuleTargetsTable ruleTargets = $RuleTargetsTable(this);
  late final $RuleTargetHopsTable ruleTargetHops = $RuleTargetHopsTable(this);
  late final $GeoSourcesTable geoSources = $GeoSourcesTable(this);
  late final $GeoTagsTable geoTags = $GeoTagsTable(this);
  late final $HotspotBlockedDevicesTable hotspotBlockedDevices =
      $HotspotBlockedDevicesTable(this);
  late final $NoticesTable notices = $NoticesTable(this);
  late final $AutomaticStartsTable automaticStarts = $AutomaticStartsTable(
    this,
  );
  late final Index serversProviderLink = Index(
    'servers_provider_link',
    'CREATE UNIQUE INDEX servers_provider_link ON servers (provider_id, raw_link)',
  );
  late final Index geoTagsSourceKindTag = Index(
    'geo_tags_source_kind_tag',
    'CREATE UNIQUE INDEX geo_tags_source_kind_tag ON geo_tags (source_id, kind, tag)',
  );
  late final Index noticesStanding = Index(
    'notices_standing',
    'CREATE UNIQUE INDEX notices_standing ON notices (kind, IFNULL(provider_id, 0), dedupe_key) WHERE withdrawn_at IS NULL',
  );
  late final Index noticesProviderArrived = Index(
    'notices_provider_arrived',
    'CREATE INDEX notices_provider_arrived ON notices (provider_id, arrived_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    providers,
    servers,
    appSettings,
    subscriptions,
    ruleGroups,
    ruleGroupScopes,
    rules,
    ruleTargets,
    ruleTargetHops,
    geoSources,
    geoTags,
    hotspotBlockedDevices,
    notices,
    automaticStarts,
    serversProviderLink,
    geoTagsSourceKindTag,
    noticesStanding,
    noticesProviderArrived,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('servers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_settings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_settings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_settings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_settings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_settings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subscriptions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_groups', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rule_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_group_scopes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_group_scopes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rule_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_targets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_targets', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_targets', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_target_hops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule_target_hops', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'geo_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('geo_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notices', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProvidersTableCreateCompanionBuilder =
    ProvidersCompanion Function({
      Value<int> id,
      required String name,
      required ProviderKind kind,
      Value<bool> pinned,
      Value<int> sortIndex,
      Value<DateTime?> updatedAt,
      Value<bool> deletable,
      Value<DateTime?> lastUsedAt,
      Value<String?> fingerprint,
      Value<bool> folded,
    });
typedef $$ProvidersTableUpdateCompanionBuilder =
    ProvidersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<ProviderKind> kind,
      Value<bool> pinned,
      Value<int> sortIndex,
      Value<DateTime?> updatedAt,
      Value<bool> deletable,
      Value<DateTime?> lastUsedAt,
      Value<String?> fingerprint,
      Value<bool> folded,
    });

final class $$ProvidersTableReferences
    extends BaseReferences<_$AppDatabase, $ProvidersTable, ConfigProvider> {
  $$ProvidersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ServersTable, List<SavedServer>>
  _serversRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.servers,
    aliasName: 'providers__id__servers__provider_id',
  );

  $$ServersTableProcessedTableManager get serversRefs {
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_serversRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppSettingsTable, List<Settings>>
  _appSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettings,
    aliasName: 'providers__id__app_settings__selected_balancer_provider_id',
  );

  $$AppSettingsTableProcessedTableManager get appSettingsRefs {
    final manager = $$AppSettingsTableTableManager(
      $_db,
      $_db.appSettings,
    ).filter(
      (f) =>
          f.selectedBalancerProviderId.id.sqlEquals($_itemColumn<int>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_appSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppSettingsTable, List<Settings>>
  _updateBalancerSettingsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.appSettings,
        aliasName: 'providers__id__app_settings__update_balancer_provider_id',
      );

  $$AppSettingsTableProcessedTableManager get updateBalancerSettings {
    final manager = $$AppSettingsTableTableManager(
      $_db,
      $_db.appSettings,
    ).filter(
      (f) => f.updateBalancerProviderId.id.sqlEquals($_itemColumn<int>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(
      _updateBalancerSettingsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppSettingsTable, List<Settings>>
  _updateServerProviderSettingsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.appSettings,
        aliasName: 'providers__id__app_settings__update_server_provider_id',
      );

  $$AppSettingsTableProcessedTableManager get updateServerProviderSettings {
    final manager = $$AppSettingsTableTableManager(
      $_db,
      $_db.appSettings,
    ).filter(
      (f) => f.updateServerProviderId.id.sqlEquals($_itemColumn<int>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(
      _updateServerProviderSettingsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SubscriptionsTable, List<Subscription>>
  _subscriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subscriptions,
    aliasName: 'providers__id__subscriptions__provider_id',
  );

  $$SubscriptionsTableProcessedTableManager get subscriptionsRefs {
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_subscriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RuleGroupsTable, List<RuleGroup>>
  _ruleGroupsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleGroups,
    aliasName: 'providers__id__rule_groups__provider_id',
  );

  $$RuleGroupsTableProcessedTableManager get ruleGroupsRefs {
    final manager = $$RuleGroupsTableTableManager(
      $_db,
      $_db.ruleGroups,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ruleGroupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RuleGroupScopesTable, List<RuleGroupScope>>
  _ruleGroupScopesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleGroupScopes,
    aliasName: 'providers__id__rule_group_scopes__provider_id',
  );

  $$RuleGroupScopesTableProcessedTableManager get ruleGroupScopesRefs {
    final manager = $$RuleGroupScopesTableTableManager(
      $_db,
      $_db.ruleGroupScopes,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _ruleGroupScopesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RuleTargetsTable, List<RuleTarget>>
  _ruleTargetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleTargets,
    aliasName: 'providers__id__rule_targets__provider_id',
  );

  $$RuleTargetsTableProcessedTableManager get ruleTargetsRefs {
    final manager = $$RuleTargetsTableTableManager(
      $_db,
      $_db.ruleTargets,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ruleTargetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoticesTable, List<Notice>> _noticesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notices,
    aliasName: 'providers__id__notices__provider_id',
  );

  $$NoticesTableProcessedTableManager get noticesRefs {
    final manager = $$NoticesTableTableManager(
      $_db,
      $_db.notices,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_noticesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProvidersTableFilterComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProviderKind, ProviderKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deletable => $composableBuilder(
    column: $table.deletable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> serversRefs(
    Expression<bool> Function($$ServersTableFilterComposer f) f,
  ) {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appSettingsRefs(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.selectedBalancerProviderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> updateBalancerSettings(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.updateBalancerProviderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> updateServerProviderSettings(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.updateServerProviderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> subscriptionsRefs(
    Expression<bool> Function($$SubscriptionsTableFilterComposer f) f,
  ) {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ruleGroupsRefs(
    Expression<bool> Function($$RuleGroupsTableFilterComposer f) f,
  ) {
    final $$RuleGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableFilterComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ruleGroupScopesRefs(
    Expression<bool> Function($$RuleGroupScopesTableFilterComposer f) f,
  ) {
    final $$RuleGroupScopesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleGroupScopes,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupScopesTableFilterComposer(
            $db: $db,
            $table: $db.ruleGroupScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ruleTargetsRefs(
    Expression<bool> Function($$RuleTargetsTableFilterComposer f) f,
  ) {
    final $$RuleTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargets,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetsTableFilterComposer(
            $db: $db,
            $table: $db.ruleTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noticesRefs(
    Expression<bool> Function($$NoticesTableFilterComposer f) f,
  ) {
    final $$NoticesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notices,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoticesTableFilterComposer(
            $db: $db,
            $table: $db.notices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProvidersTableOrderingComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deletable => $composableBuilder(
    column: $table.deletable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProvidersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProviderKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deletable =>
      $composableBuilder(column: $table.deletable, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get folded =>
      $composableBuilder(column: $table.folded, builder: (column) => column);

  Expression<T> serversRefs<T extends Object>(
    Expression<T> Function($$ServersTableAnnotationComposer a) f,
  ) {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appSettingsRefs<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.selectedBalancerProviderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> updateBalancerSettings<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.updateBalancerProviderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> updateServerProviderSettings<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.updateServerProviderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> subscriptionsRefs<T extends Object>(
    Expression<T> Function($$SubscriptionsTableAnnotationComposer a) f,
  ) {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ruleGroupsRefs<T extends Object>(
    Expression<T> Function($$RuleGroupsTableAnnotationComposer a) f,
  ) {
    final $$RuleGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ruleGroupScopesRefs<T extends Object>(
    Expression<T> Function($$RuleGroupScopesTableAnnotationComposer a) f,
  ) {
    final $$RuleGroupScopesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleGroupScopes,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupScopesTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleGroupScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ruleTargetsRefs<T extends Object>(
    Expression<T> Function($$RuleTargetsTableAnnotationComposer a) f,
  ) {
    final $$RuleTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargets,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noticesRefs<T extends Object>(
    Expression<T> Function($$NoticesTableAnnotationComposer a) f,
  ) {
    final $$NoticesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notices,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoticesTableAnnotationComposer(
            $db: $db,
            $table: $db.notices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProvidersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProvidersTable,
          ConfigProvider,
          $$ProvidersTableFilterComposer,
          $$ProvidersTableOrderingComposer,
          $$ProvidersTableAnnotationComposer,
          $$ProvidersTableCreateCompanionBuilder,
          $$ProvidersTableUpdateCompanionBuilder,
          (ConfigProvider, $$ProvidersTableReferences),
          ConfigProvider,
          PrefetchHooks Function({
            bool serversRefs,
            bool appSettingsRefs,
            bool updateBalancerSettings,
            bool updateServerProviderSettings,
            bool subscriptionsRefs,
            bool ruleGroupsRefs,
            bool ruleGroupScopesRefs,
            bool ruleTargetsRefs,
            bool noticesRefs,
          })
        > {
  $$ProvidersTableTableManager(_$AppDatabase db, $ProvidersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProvidersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ProvidersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ProvidersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<ProviderKind> kind = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> deletable = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<bool> folded = const Value.absent(),
              }) => ProvidersCompanion(
                id: id,
                name: name,
                kind: kind,
                pinned: pinned,
                sortIndex: sortIndex,
                updatedAt: updatedAt,
                deletable: deletable,
                lastUsedAt: lastUsedAt,
                fingerprint: fingerprint,
                folded: folded,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required ProviderKind kind,
                Value<bool> pinned = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> deletable = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<bool> folded = const Value.absent(),
              }) => ProvidersCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                pinned: pinned,
                sortIndex: sortIndex,
                updatedAt: updatedAt,
                deletable: deletable,
                lastUsedAt: lastUsedAt,
                fingerprint: fingerprint,
                folded: folded,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$ProvidersTable, ConfigProvider>(table),
                          $$ProvidersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            serversRefs = false,
            appSettingsRefs = false,
            updateBalancerSettings = false,
            updateServerProviderSettings = false,
            subscriptionsRefs = false,
            ruleGroupsRefs = false,
            ruleGroupScopesRefs = false,
            ruleTargetsRefs = false,
            noticesRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (serversRefs) db.servers,
                if (appSettingsRefs) db.appSettings,
                if (updateBalancerSettings) db.appSettings,
                if (updateServerProviderSettings) db.appSettings,
                if (subscriptionsRefs) db.subscriptions,
                if (ruleGroupsRefs) db.ruleGroups,
                if (ruleGroupScopesRefs) db.ruleGroupScopes,
                if (ruleTargetsRefs) db.ruleTargets,
                if (noticesRefs) db.notices,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (serversRefs)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      SavedServer
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._serversRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).serversRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.providerId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (appSettingsRefs)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      Settings
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._appSettingsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).appSettingsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.selectedBalancerProviderId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (updateBalancerSettings)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      Settings
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._updateBalancerSettingsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).updateBalancerSettings,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.updateBalancerProviderId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (updateServerProviderSettings)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      Settings
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._updateServerProviderSettingsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).updateServerProviderSettings,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.updateServerProviderId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (subscriptionsRefs)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      Subscription
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._subscriptionsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).subscriptionsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.providerId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (ruleGroupsRefs)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      RuleGroup
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._ruleGroupsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleGroupsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.providerId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (ruleGroupScopesRefs)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      RuleGroupScope
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._ruleGroupScopesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleGroupScopesRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.providerId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (ruleTargetsRefs)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      RuleTarget
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._ruleTargetsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleTargetsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.providerId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (noticesRefs)
                    await $_getPrefetchedData<
                      ConfigProvider,
                      $ProvidersTable,
                      Notice
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._noticesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).noticesRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.providerId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProvidersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProvidersTable,
      ConfigProvider,
      $$ProvidersTableFilterComposer,
      $$ProvidersTableOrderingComposer,
      $$ProvidersTableAnnotationComposer,
      $$ProvidersTableCreateCompanionBuilder,
      $$ProvidersTableUpdateCompanionBuilder,
      (ConfigProvider, $$ProvidersTableReferences),
      ConfigProvider,
      PrefetchHooks Function({
        bool serversRefs,
        bool appSettingsRefs,
        bool updateBalancerSettings,
        bool updateServerProviderSettings,
        bool subscriptionsRefs,
        bool ruleGroupsRefs,
        bool ruleGroupScopesRefs,
        bool ruleTargetsRefs,
        bool noticesRefs,
      })
    >;
typedef $$ServersTableCreateCompanionBuilder =
    ServersCompanion Function({
      Value<int> id,
      required int providerId,
      required String rawLink,
      required ServerProtocol protocol,
      Value<String?> transport,
      required String name,
      required String host,
      required int port,
      Value<String?> countryCode,
      Value<int> sortIndex,
      required DateTime addedAt,
      Value<int?> lastPingMs,
      Value<DateTime?> lastPingAt,
      Value<bool?> alive,
      Value<bool> pendingRemoval,
      Value<bool> favourite,
    });
typedef $$ServersTableUpdateCompanionBuilder =
    ServersCompanion Function({
      Value<int> id,
      Value<int> providerId,
      Value<String> rawLink,
      Value<ServerProtocol> protocol,
      Value<String?> transport,
      Value<String> name,
      Value<String> host,
      Value<int> port,
      Value<String?> countryCode,
      Value<int> sortIndex,
      Value<DateTime> addedAt,
      Value<int?> lastPingMs,
      Value<DateTime?> lastPingAt,
      Value<bool?> alive,
      Value<bool> pendingRemoval,
      Value<bool> favourite,
    });

final class $$ServersTableReferences
    extends BaseReferences<_$AppDatabase, $ServersTable, SavedServer> {
  $$ServersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('servers__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager get providerId {
    final $_column = $_itemColumn<int>('provider_id')!;

    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AppSettingsTable, List<Settings>>
  _appSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettings,
    aliasName: 'servers__id__app_settings__selected_server_id',
  );

  $$AppSettingsTableProcessedTableManager get appSettingsRefs {
    final manager = $$AppSettingsTableTableManager(
      $_db,
      $_db.appSettings,
    ).filter((f) => f.selectedServerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_appSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppSettingsTable, List<Settings>>
  _updateServerSettingsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettings,
    aliasName: 'servers__id__app_settings__update_server_id',
  );

  $$AppSettingsTableProcessedTableManager get updateServerSettings {
    final manager = $$AppSettingsTableTableManager(
      $_db,
      $_db.appSettings,
    ).filter((f) => f.updateServerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _updateServerSettingsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RuleTargetsTable, List<RuleTarget>>
  _ruleTargetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleTargets,
    aliasName: 'servers__id__rule_targets__server_id',
  );

  $$RuleTargetsTableProcessedTableManager get ruleTargetsRefs {
    final manager = $$RuleTargetsTableTableManager(
      $_db,
      $_db.ruleTargets,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ruleTargetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RuleTargetHopsTable, List<RuleTargetHop>>
  _ruleTargetHopsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleTargetHops,
    aliasName: 'servers__id__rule_target_hops__server_id',
  );

  $$RuleTargetHopsTableProcessedTableManager get ruleTargetHopsRefs {
    final manager = $$RuleTargetHopsTableTableManager(
      $_db,
      $_db.ruleTargetHops,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ruleTargetHopsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ServersTableFilterComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawLink => $composableBuilder(
    column: $table.rawLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ServerProtocol, ServerProtocol, String>
  get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPingMs => $composableBuilder(
    column: $table.lastPingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPingAt => $composableBuilder(
    column: $table.lastPingAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alive => $composableBuilder(
    column: $table.alive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingRemoval => $composableBuilder(
    column: $table.pendingRemoval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnFilters(column),
  );

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> appSettingsRefs(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.selectedServerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> updateServerSettings(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.updateServerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ruleTargetsRefs(
    Expression<bool> Function($$RuleTargetsTableFilterComposer f) f,
  ) {
    final $$RuleTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargets,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetsTableFilterComposer(
            $db: $db,
            $table: $db.ruleTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ruleTargetHopsRefs(
    Expression<bool> Function($$RuleTargetHopsTableFilterComposer f) f,
  ) {
    final $$RuleTargetHopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargetHops,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetHopsTableFilterComposer(
            $db: $db,
            $table: $db.ruleTargetHops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServersTableOrderingComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawLink => $composableBuilder(
    column: $table.rawLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPingMs => $composableBuilder(
    column: $table.lastPingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPingAt => $composableBuilder(
    column: $table.lastPingAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alive => $composableBuilder(
    column: $table.alive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingRemoval => $composableBuilder(
    column: $table.pendingRemoval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawLink =>
      $composableBuilder(column: $table.rawLink, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ServerProtocol, String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<String> get transport =>
      $composableBuilder(column: $table.transport, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<int> get lastPingMs => $composableBuilder(
    column: $table.lastPingMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPingAt => $composableBuilder(
    column: $table.lastPingAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get alive =>
      $composableBuilder(column: $table.alive, builder: (column) => column);

  GeneratedColumn<bool> get pendingRemoval => $composableBuilder(
    column: $table.pendingRemoval,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favourite =>
      $composableBuilder(column: $table.favourite, builder: (column) => column);

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> appSettingsRefs<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.selectedServerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> updateServerSettings<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.updateServerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ruleTargetsRefs<T extends Object>(
    Expression<T> Function($$RuleTargetsTableAnnotationComposer a) f,
  ) {
    final $$RuleTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargets,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ruleTargetHopsRefs<T extends Object>(
    Expression<T> Function($$RuleTargetHopsTableAnnotationComposer a) f,
  ) {
    final $$RuleTargetHopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargetHops,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetHopsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleTargetHops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServersTable,
          SavedServer,
          $$ServersTableFilterComposer,
          $$ServersTableOrderingComposer,
          $$ServersTableAnnotationComposer,
          $$ServersTableCreateCompanionBuilder,
          $$ServersTableUpdateCompanionBuilder,
          (SavedServer, $$ServersTableReferences),
          SavedServer,
          PrefetchHooks Function({
            bool providerId,
            bool appSettingsRefs,
            bool updateServerSettings,
            bool ruleTargetsRefs,
            bool ruleTargetHopsRefs,
          })
        > {
  $$ServersTableTableManager(_$AppDatabase db, $ServersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> providerId = const Value.absent(),
                Value<String> rawLink = const Value.absent(),
                Value<ServerProtocol> protocol = const Value.absent(),
                Value<String?> transport = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<String?> countryCode = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int?> lastPingMs = const Value.absent(),
                Value<DateTime?> lastPingAt = const Value.absent(),
                Value<bool?> alive = const Value.absent(),
                Value<bool> pendingRemoval = const Value.absent(),
                Value<bool> favourite = const Value.absent(),
              }) => ServersCompanion(
                id: id,
                providerId: providerId,
                rawLink: rawLink,
                protocol: protocol,
                transport: transport,
                name: name,
                host: host,
                port: port,
                countryCode: countryCode,
                sortIndex: sortIndex,
                addedAt: addedAt,
                lastPingMs: lastPingMs,
                lastPingAt: lastPingAt,
                alive: alive,
                pendingRemoval: pendingRemoval,
                favourite: favourite,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int providerId,
                required String rawLink,
                required ServerProtocol protocol,
                Value<String?> transport = const Value.absent(),
                required String name,
                required String host,
                required int port,
                Value<String?> countryCode = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                required DateTime addedAt,
                Value<int?> lastPingMs = const Value.absent(),
                Value<DateTime?> lastPingAt = const Value.absent(),
                Value<bool?> alive = const Value.absent(),
                Value<bool> pendingRemoval = const Value.absent(),
                Value<bool> favourite = const Value.absent(),
              }) => ServersCompanion.insert(
                id: id,
                providerId: providerId,
                rawLink: rawLink,
                protocol: protocol,
                transport: transport,
                name: name,
                host: host,
                port: port,
                countryCode: countryCode,
                sortIndex: sortIndex,
                addedAt: addedAt,
                lastPingMs: lastPingMs,
                lastPingAt: lastPingAt,
                alive: alive,
                pendingRemoval: pendingRemoval,
                favourite: favourite,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$ServersTable, SavedServer>(table),
                          $$ServersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            providerId = false,
            appSettingsRefs = false,
            updateServerSettings = false,
            ruleTargetsRefs = false,
            ruleTargetHopsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (appSettingsRefs) db.appSettings,
                if (updateServerSettings) db.appSettings,
                if (ruleTargetsRefs) db.ruleTargets,
                if (ruleTargetHopsRefs) db.ruleTargetHops,
              ],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (providerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.providerId,
                            referencedTable: $$ServersTableReferences
                                ._providerIdTable(db),
                            referencedColumn:
                                $$ServersTableReferences
                                    ._providerIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (appSettingsRefs)
                    await $_getPrefetchedData<
                      SavedServer,
                      $ServersTable,
                      Settings
                    >(
                      currentTable: table,
                      referencedTable: $$ServersTableReferences
                          ._appSettingsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).appSettingsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.selectedServerId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (updateServerSettings)
                    await $_getPrefetchedData<
                      SavedServer,
                      $ServersTable,
                      Settings
                    >(
                      currentTable: table,
                      referencedTable: $$ServersTableReferences
                          ._updateServerSettingsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).updateServerSettings,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.updateServerId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (ruleTargetsRefs)
                    await $_getPrefetchedData<
                      SavedServer,
                      $ServersTable,
                      RuleTarget
                    >(
                      currentTable: table,
                      referencedTable: $$ServersTableReferences
                          ._ruleTargetsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleTargetsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.serverId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (ruleTargetHopsRefs)
                    await $_getPrefetchedData<
                      SavedServer,
                      $ServersTable,
                      RuleTargetHop
                    >(
                      currentTable: table,
                      referencedTable: $$ServersTableReferences
                          ._ruleTargetHopsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleTargetHopsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.serverId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServersTable,
      SavedServer,
      $$ServersTableFilterComposer,
      $$ServersTableOrderingComposer,
      $$ServersTableAnnotationComposer,
      $$ServersTableCreateCompanionBuilder,
      $$ServersTableUpdateCompanionBuilder,
      (SavedServer, $$ServersTableReferences),
      SavedServer,
      PrefetchHooks Function({
        bool providerId,
        bool appSettingsRefs,
        bool updateServerSettings,
        bool ruleTargetsRefs,
        bool ruleTargetHopsRefs,
      })
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<AppThemeMode> themeMode,
      Value<LightPalette> lightPalette,
      Value<double> interfaceScale,
      Value<bool?> reduceMotion,
      Value<String?> localeCode,
      Value<HomeStyle> homeStyle,
      Value<ConnectLookChoice?> connectLook,
      Value<EngineMode> engineMode,
      Value<int?> selectedServerId,
      Value<int?> selectedBalancerProviderId,
      Value<bool> selectedAllProviders,
      Value<bool> selectedFavourites,
      Value<bool> selectedServerFromFavourites,
      Value<String?> xrayBalancerStrategy,
      Value<String?> mihomoBalancerStrategy,
      Value<CatchAll> catchAll,
      Value<bool> shareHwid,
      Value<String?> hwid,
      Value<bool> disableIpv6,
      Value<bool> disableUdp,
      Value<bool> fakeIp,
      Value<StandardDns> standardDns,
      Value<String?> connectedServerIds,
      Value<String?> connectedProxy,
      Value<ConnectionMode> connectionMode,
      Value<int> proxyPort,
      Value<bool> proxyAuth,
      Value<String?> proxyLogin,
      Value<String?> proxyPassword,
      Value<String?> tlsFingerprint,
      Value<UpdateRouteChoice> updateRoute,
      Value<String?> updateProxy,
      Value<int?> updateServerId,
      Value<int?> updateBalancerProviderId,
      Value<bool> updateAllProviders,
      Value<int?> updateServerProviderId,
      Value<String?> checkAddresses,
      Value<String?> probeAddress,
      Value<bool> backgroundWifiOnly,
      Value<bool> desktopAdvanced,
      Value<String?> serversTableColumnWidths,
      Value<String?> inspectorColumnWidths,
      Value<bool> favouritesFolded,
      Value<bool> hotspotEnabled,
      Value<bool> hotspotBlockWhileVpnOff,
      Value<String?> hotspotName,
      Value<String?> hotspotPassphrase,
      Value<HotspotBandChoice> hotspotBand,
      Value<bool> firstRunDone,
      Value<int> notificationRationaleShownCount,
      Value<bool> notificationRationaleDeclined,
      Value<bool> appUpdateChecks,
      Value<bool?> testVersions,
      Value<bool> endingNotices,
      Value<bool> announcementsEnabled,
      Value<DateTime?> lastAppUpdateCheckAt,
      Value<String?> appUpdateShownVersion,
      Value<bool> startWithSystem,
      Value<bool> connectOnLaunch,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<AppThemeMode> themeMode,
      Value<LightPalette> lightPalette,
      Value<double> interfaceScale,
      Value<bool?> reduceMotion,
      Value<String?> localeCode,
      Value<HomeStyle> homeStyle,
      Value<ConnectLookChoice?> connectLook,
      Value<EngineMode> engineMode,
      Value<int?> selectedServerId,
      Value<int?> selectedBalancerProviderId,
      Value<bool> selectedAllProviders,
      Value<bool> selectedFavourites,
      Value<bool> selectedServerFromFavourites,
      Value<String?> xrayBalancerStrategy,
      Value<String?> mihomoBalancerStrategy,
      Value<CatchAll> catchAll,
      Value<bool> shareHwid,
      Value<String?> hwid,
      Value<bool> disableIpv6,
      Value<bool> disableUdp,
      Value<bool> fakeIp,
      Value<StandardDns> standardDns,
      Value<String?> connectedServerIds,
      Value<String?> connectedProxy,
      Value<ConnectionMode> connectionMode,
      Value<int> proxyPort,
      Value<bool> proxyAuth,
      Value<String?> proxyLogin,
      Value<String?> proxyPassword,
      Value<String?> tlsFingerprint,
      Value<UpdateRouteChoice> updateRoute,
      Value<String?> updateProxy,
      Value<int?> updateServerId,
      Value<int?> updateBalancerProviderId,
      Value<bool> updateAllProviders,
      Value<int?> updateServerProviderId,
      Value<String?> checkAddresses,
      Value<String?> probeAddress,
      Value<bool> backgroundWifiOnly,
      Value<bool> desktopAdvanced,
      Value<String?> serversTableColumnWidths,
      Value<String?> inspectorColumnWidths,
      Value<bool> favouritesFolded,
      Value<bool> hotspotEnabled,
      Value<bool> hotspotBlockWhileVpnOff,
      Value<String?> hotspotName,
      Value<String?> hotspotPassphrase,
      Value<HotspotBandChoice> hotspotBand,
      Value<bool> firstRunDone,
      Value<int> notificationRationaleShownCount,
      Value<bool> notificationRationaleDeclined,
      Value<bool> appUpdateChecks,
      Value<bool?> testVersions,
      Value<bool> endingNotices,
      Value<bool> announcementsEnabled,
      Value<DateTime?> lastAppUpdateCheckAt,
      Value<String?> appUpdateShownVersion,
      Value<bool> startWithSystem,
      Value<bool> connectOnLaunch,
    });

final class $$AppSettingsTableReferences
    extends BaseReferences<_$AppDatabase, $AppSettingsTable, Settings> {
  $$AppSettingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServersTable _selectedServerIdTable(_$AppDatabase db) =>
      db.servers.createAlias('app_settings__selected_server_id__servers__id');

  $$ServersTableProcessedTableManager? get selectedServerId {
    final $_column = $_itemColumn<int>('selected_server_id');
    if ($_column == null) return null;
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_selectedServerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProvidersTable _selectedBalancerProviderIdTable(_$AppDatabase db) =>
      db.providers.createAlias(
        'app_settings__selected_balancer_provider_id__providers__id',
      );

  $$ProvidersTableProcessedTableManager? get selectedBalancerProviderId {
    final $_column = $_itemColumn<int>('selected_balancer_provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _selectedBalancerProviderIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ServersTable _updateServerIdTable(_$AppDatabase db) =>
      db.servers.createAlias('app_settings__update_server_id__servers__id');

  $$ServersTableProcessedTableManager? get updateServerId {
    final $_column = $_itemColumn<int>('update_server_id');
    if ($_column == null) return null;
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_updateServerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProvidersTable _updateBalancerProviderIdTable(_$AppDatabase db) => db
      .providers
      .createAlias('app_settings__update_balancer_provider_id__providers__id');

  $$ProvidersTableProcessedTableManager? get updateBalancerProviderId {
    final $_column = $_itemColumn<int>('update_balancer_provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _updateBalancerProviderIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProvidersTable _updateServerProviderIdTable(_$AppDatabase db) => db
      .providers
      .createAlias('app_settings__update_server_provider_id__providers__id');

  $$ProvidersTableProcessedTableManager? get updateServerProviderId {
    final $_column = $_itemColumn<int>('update_server_provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _updateServerProviderIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AppThemeMode, AppThemeMode, String>
  get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LightPalette, LightPalette, String>
  get lightPalette => $composableBuilder(
    column: $table.lightPalette,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get interfaceScale => $composableBuilder(
    column: $table.interfaceScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<HomeStyle, HomeStyle, String> get homeStyle =>
      $composableBuilder(
        column: $table.homeStyle,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ConnectLookChoice?, ConnectLookChoice, String>
  get connectLook => $composableBuilder(
    column: $table.connectLook,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EngineMode, EngineMode, String>
  get engineMode => $composableBuilder(
    column: $table.engineMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get selectedAllProviders => $composableBuilder(
    column: $table.selectedAllProviders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get selectedFavourites => $composableBuilder(
    column: $table.selectedFavourites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get selectedServerFromFavourites => $composableBuilder(
    column: $table.selectedServerFromFavourites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get xrayBalancerStrategy => $composableBuilder(
    column: $table.xrayBalancerStrategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mihomoBalancerStrategy => $composableBuilder(
    column: $table.mihomoBalancerStrategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CatchAll, CatchAll, String> get catchAll =>
      $composableBuilder(
        column: $table.catchAll,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get shareHwid => $composableBuilder(
    column: $table.shareHwid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hwid => $composableBuilder(
    column: $table.hwid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get disableIpv6 => $composableBuilder(
    column: $table.disableIpv6,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get disableUdp => $composableBuilder(
    column: $table.disableUdp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fakeIp => $composableBuilder(
    column: $table.fakeIp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StandardDns, StandardDns, String>
  get standardDns => $composableBuilder(
    column: $table.standardDns,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get connectedServerIds => $composableBuilder(
    column: $table.connectedServerIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get connectedProxy => $composableBuilder(
    column: $table.connectedProxy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ConnectionMode, ConnectionMode, String>
  get connectionMode => $composableBuilder(
    column: $table.connectionMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get proxyPort => $composableBuilder(
    column: $table.proxyPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get proxyAuth => $composableBuilder(
    column: $table.proxyAuth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proxyLogin => $composableBuilder(
    column: $table.proxyLogin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proxyPassword => $composableBuilder(
    column: $table.proxyPassword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tlsFingerprint => $composableBuilder(
    column: $table.tlsFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UpdateRouteChoice, UpdateRouteChoice, String>
  get updateRoute => $composableBuilder(
    column: $table.updateRoute,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get updateProxy => $composableBuilder(
    column: $table.updateProxy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get updateAllProviders => $composableBuilder(
    column: $table.updateAllProviders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkAddresses => $composableBuilder(
    column: $table.checkAddresses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get probeAddress => $composableBuilder(
    column: $table.probeAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get backgroundWifiOnly => $composableBuilder(
    column: $table.backgroundWifiOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get desktopAdvanced => $composableBuilder(
    column: $table.desktopAdvanced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serversTableColumnWidths => $composableBuilder(
    column: $table.serversTableColumnWidths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inspectorColumnWidths => $composableBuilder(
    column: $table.inspectorColumnWidths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favouritesFolded => $composableBuilder(
    column: $table.favouritesFolded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hotspotEnabled => $composableBuilder(
    column: $table.hotspotEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hotspotBlockWhileVpnOff => $composableBuilder(
    column: $table.hotspotBlockWhileVpnOff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hotspotName => $composableBuilder(
    column: $table.hotspotName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hotspotPassphrase => $composableBuilder(
    column: $table.hotspotPassphrase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<HotspotBandChoice, HotspotBandChoice, String>
  get hotspotBand => $composableBuilder(
    column: $table.hotspotBand,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get firstRunDone => $composableBuilder(
    column: $table.firstRunDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationRationaleShownCount => $composableBuilder(
    column: $table.notificationRationaleShownCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationRationaleDeclined => $composableBuilder(
    column: $table.notificationRationaleDeclined,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get appUpdateChecks => $composableBuilder(
    column: $table.appUpdateChecks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get testVersions => $composableBuilder(
    column: $table.testVersions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get endingNotices => $composableBuilder(
    column: $table.endingNotices,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get announcementsEnabled => $composableBuilder(
    column: $table.announcementsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAppUpdateCheckAt => $composableBuilder(
    column: $table.lastAppUpdateCheckAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appUpdateShownVersion => $composableBuilder(
    column: $table.appUpdateShownVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get startWithSystem => $composableBuilder(
    column: $table.startWithSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get connectOnLaunch => $composableBuilder(
    column: $table.connectOnLaunch,
    builder: (column) => ColumnFilters(column),
  );

  $$ServersTableFilterComposer get selectedServerId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableFilterComposer get selectedBalancerProviderId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedBalancerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableFilterComposer get updateServerId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableFilterComposer get updateBalancerProviderId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateBalancerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableFilterComposer get updateServerProviderId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateServerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lightPalette => $composableBuilder(
    column: $table.lightPalette,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get interfaceScale => $composableBuilder(
    column: $table.interfaceScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homeStyle => $composableBuilder(
    column: $table.homeStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get connectLook => $composableBuilder(
    column: $table.connectLook,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineMode => $composableBuilder(
    column: $table.engineMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selectedAllProviders => $composableBuilder(
    column: $table.selectedAllProviders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selectedFavourites => $composableBuilder(
    column: $table.selectedFavourites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selectedServerFromFavourites => $composableBuilder(
    column: $table.selectedServerFromFavourites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get xrayBalancerStrategy => $composableBuilder(
    column: $table.xrayBalancerStrategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mihomoBalancerStrategy => $composableBuilder(
    column: $table.mihomoBalancerStrategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catchAll => $composableBuilder(
    column: $table.catchAll,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get shareHwid => $composableBuilder(
    column: $table.shareHwid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hwid => $composableBuilder(
    column: $table.hwid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get disableIpv6 => $composableBuilder(
    column: $table.disableIpv6,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get disableUdp => $composableBuilder(
    column: $table.disableUdp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fakeIp => $composableBuilder(
    column: $table.fakeIp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get standardDns => $composableBuilder(
    column: $table.standardDns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get connectedServerIds => $composableBuilder(
    column: $table.connectedServerIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get connectedProxy => $composableBuilder(
    column: $table.connectedProxy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get connectionMode => $composableBuilder(
    column: $table.connectionMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proxyPort => $composableBuilder(
    column: $table.proxyPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get proxyAuth => $composableBuilder(
    column: $table.proxyAuth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proxyLogin => $composableBuilder(
    column: $table.proxyLogin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proxyPassword => $composableBuilder(
    column: $table.proxyPassword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tlsFingerprint => $composableBuilder(
    column: $table.tlsFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updateRoute => $composableBuilder(
    column: $table.updateRoute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updateProxy => $composableBuilder(
    column: $table.updateProxy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get updateAllProviders => $composableBuilder(
    column: $table.updateAllProviders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkAddresses => $composableBuilder(
    column: $table.checkAddresses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get probeAddress => $composableBuilder(
    column: $table.probeAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get backgroundWifiOnly => $composableBuilder(
    column: $table.backgroundWifiOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get desktopAdvanced => $composableBuilder(
    column: $table.desktopAdvanced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serversTableColumnWidths => $composableBuilder(
    column: $table.serversTableColumnWidths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inspectorColumnWidths => $composableBuilder(
    column: $table.inspectorColumnWidths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favouritesFolded => $composableBuilder(
    column: $table.favouritesFolded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hotspotEnabled => $composableBuilder(
    column: $table.hotspotEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hotspotBlockWhileVpnOff => $composableBuilder(
    column: $table.hotspotBlockWhileVpnOff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hotspotName => $composableBuilder(
    column: $table.hotspotName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hotspotPassphrase => $composableBuilder(
    column: $table.hotspotPassphrase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hotspotBand => $composableBuilder(
    column: $table.hotspotBand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get firstRunDone => $composableBuilder(
    column: $table.firstRunDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationRationaleShownCount =>
      $composableBuilder(
        column: $table.notificationRationaleShownCount,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get notificationRationaleDeclined => $composableBuilder(
    column: $table.notificationRationaleDeclined,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get appUpdateChecks => $composableBuilder(
    column: $table.appUpdateChecks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get testVersions => $composableBuilder(
    column: $table.testVersions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get endingNotices => $composableBuilder(
    column: $table.endingNotices,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get announcementsEnabled => $composableBuilder(
    column: $table.announcementsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAppUpdateCheckAt => $composableBuilder(
    column: $table.lastAppUpdateCheckAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appUpdateShownVersion => $composableBuilder(
    column: $table.appUpdateShownVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get startWithSystem => $composableBuilder(
    column: $table.startWithSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get connectOnLaunch => $composableBuilder(
    column: $table.connectOnLaunch,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServersTableOrderingComposer get selectedServerId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableOrderingComposer get selectedBalancerProviderId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedBalancerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableOrderingComposer get updateServerId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableOrderingComposer get updateBalancerProviderId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateBalancerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableOrderingComposer get updateServerProviderId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateServerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AppThemeMode, String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LightPalette, String> get lightPalette =>
      $composableBuilder(
        column: $table.lightPalette,
        builder: (column) => column,
      );

  GeneratedColumn<double> get interfaceScale => $composableBuilder(
    column: $table.interfaceScale,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<HomeStyle, String> get homeStyle =>
      $composableBuilder(column: $table.homeStyle, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ConnectLookChoice?, String>
  get connectLook => $composableBuilder(
    column: $table.connectLook,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EngineMode, String> get engineMode =>
      $composableBuilder(
        column: $table.engineMode,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get selectedAllProviders => $composableBuilder(
    column: $table.selectedAllProviders,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get selectedFavourites => $composableBuilder(
    column: $table.selectedFavourites,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get selectedServerFromFavourites => $composableBuilder(
    column: $table.selectedServerFromFavourites,
    builder: (column) => column,
  );

  GeneratedColumn<String> get xrayBalancerStrategy => $composableBuilder(
    column: $table.xrayBalancerStrategy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mihomoBalancerStrategy => $composableBuilder(
    column: $table.mihomoBalancerStrategy,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CatchAll, String> get catchAll =>
      $composableBuilder(column: $table.catchAll, builder: (column) => column);

  GeneratedColumn<bool> get shareHwid =>
      $composableBuilder(column: $table.shareHwid, builder: (column) => column);

  GeneratedColumn<String> get hwid =>
      $composableBuilder(column: $table.hwid, builder: (column) => column);

  GeneratedColumn<bool> get disableIpv6 => $composableBuilder(
    column: $table.disableIpv6,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get disableUdp => $composableBuilder(
    column: $table.disableUdp,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get fakeIp =>
      $composableBuilder(column: $table.fakeIp, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StandardDns, String> get standardDns =>
      $composableBuilder(
        column: $table.standardDns,
        builder: (column) => column,
      );

  GeneratedColumn<String> get connectedServerIds => $composableBuilder(
    column: $table.connectedServerIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get connectedProxy => $composableBuilder(
    column: $table.connectedProxy,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ConnectionMode, String> get connectionMode =>
      $composableBuilder(
        column: $table.connectionMode,
        builder: (column) => column,
      );

  GeneratedColumn<int> get proxyPort =>
      $composableBuilder(column: $table.proxyPort, builder: (column) => column);

  GeneratedColumn<bool> get proxyAuth =>
      $composableBuilder(column: $table.proxyAuth, builder: (column) => column);

  GeneratedColumn<String> get proxyLogin => $composableBuilder(
    column: $table.proxyLogin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get proxyPassword => $composableBuilder(
    column: $table.proxyPassword,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tlsFingerprint => $composableBuilder(
    column: $table.tlsFingerprint,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<UpdateRouteChoice, String> get updateRoute =>
      $composableBuilder(
        column: $table.updateRoute,
        builder: (column) => column,
      );

  GeneratedColumn<String> get updateProxy => $composableBuilder(
    column: $table.updateProxy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get updateAllProviders => $composableBuilder(
    column: $table.updateAllProviders,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkAddresses => $composableBuilder(
    column: $table.checkAddresses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get probeAddress => $composableBuilder(
    column: $table.probeAddress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get backgroundWifiOnly => $composableBuilder(
    column: $table.backgroundWifiOnly,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get desktopAdvanced => $composableBuilder(
    column: $table.desktopAdvanced,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serversTableColumnWidths => $composableBuilder(
    column: $table.serversTableColumnWidths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inspectorColumnWidths => $composableBuilder(
    column: $table.inspectorColumnWidths,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favouritesFolded => $composableBuilder(
    column: $table.favouritesFolded,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hotspotEnabled => $composableBuilder(
    column: $table.hotspotEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hotspotBlockWhileVpnOff => $composableBuilder(
    column: $table.hotspotBlockWhileVpnOff,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hotspotName => $composableBuilder(
    column: $table.hotspotName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hotspotPassphrase => $composableBuilder(
    column: $table.hotspotPassphrase,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<HotspotBandChoice, String> get hotspotBand =>
      $composableBuilder(
        column: $table.hotspotBand,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get firstRunDone => $composableBuilder(
    column: $table.firstRunDone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationRationaleShownCount =>
      $composableBuilder(
        column: $table.notificationRationaleShownCount,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get notificationRationaleDeclined => $composableBuilder(
    column: $table.notificationRationaleDeclined,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get appUpdateChecks => $composableBuilder(
    column: $table.appUpdateChecks,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get testVersions => $composableBuilder(
    column: $table.testVersions,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get endingNotices => $composableBuilder(
    column: $table.endingNotices,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get announcementsEnabled => $composableBuilder(
    column: $table.announcementsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAppUpdateCheckAt => $composableBuilder(
    column: $table.lastAppUpdateCheckAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appUpdateShownVersion => $composableBuilder(
    column: $table.appUpdateShownVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get startWithSystem => $composableBuilder(
    column: $table.startWithSystem,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get connectOnLaunch => $composableBuilder(
    column: $table.connectOnLaunch,
    builder: (column) => column,
  );

  $$ServersTableAnnotationComposer get selectedServerId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableAnnotationComposer get selectedBalancerProviderId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedBalancerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableAnnotationComposer get updateServerId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableAnnotationComposer get updateBalancerProviderId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateBalancerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableAnnotationComposer get updateServerProviderId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.updateServerProviderId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          Settings,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (Settings, $$AppSettingsTableReferences),
          Settings,
          PrefetchHooks Function({
            bool selectedServerId,
            bool selectedBalancerProviderId,
            bool updateServerId,
            bool updateBalancerProviderId,
            bool updateServerProviderId,
          })
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<AppThemeMode> themeMode = const Value.absent(),
                Value<LightPalette> lightPalette = const Value.absent(),
                Value<double> interfaceScale = const Value.absent(),
                Value<bool?> reduceMotion = const Value.absent(),
                Value<String?> localeCode = const Value.absent(),
                Value<HomeStyle> homeStyle = const Value.absent(),
                Value<ConnectLookChoice?> connectLook = const Value.absent(),
                Value<EngineMode> engineMode = const Value.absent(),
                Value<int?> selectedServerId = const Value.absent(),
                Value<int?> selectedBalancerProviderId = const Value.absent(),
                Value<bool> selectedAllProviders = const Value.absent(),
                Value<bool> selectedFavourites = const Value.absent(),
                Value<bool> selectedServerFromFavourites = const Value.absent(),
                Value<String?> xrayBalancerStrategy = const Value.absent(),
                Value<String?> mihomoBalancerStrategy = const Value.absent(),
                Value<CatchAll> catchAll = const Value.absent(),
                Value<bool> shareHwid = const Value.absent(),
                Value<String?> hwid = const Value.absent(),
                Value<bool> disableIpv6 = const Value.absent(),
                Value<bool> disableUdp = const Value.absent(),
                Value<bool> fakeIp = const Value.absent(),
                Value<StandardDns> standardDns = const Value.absent(),
                Value<String?> connectedServerIds = const Value.absent(),
                Value<String?> connectedProxy = const Value.absent(),
                Value<ConnectionMode> connectionMode = const Value.absent(),
                Value<int> proxyPort = const Value.absent(),
                Value<bool> proxyAuth = const Value.absent(),
                Value<String?> proxyLogin = const Value.absent(),
                Value<String?> proxyPassword = const Value.absent(),
                Value<String?> tlsFingerprint = const Value.absent(),
                Value<UpdateRouteChoice> updateRoute = const Value.absent(),
                Value<String?> updateProxy = const Value.absent(),
                Value<int?> updateServerId = const Value.absent(),
                Value<int?> updateBalancerProviderId = const Value.absent(),
                Value<bool> updateAllProviders = const Value.absent(),
                Value<int?> updateServerProviderId = const Value.absent(),
                Value<String?> checkAddresses = const Value.absent(),
                Value<String?> probeAddress = const Value.absent(),
                Value<bool> backgroundWifiOnly = const Value.absent(),
                Value<bool> desktopAdvanced = const Value.absent(),
                Value<String?> serversTableColumnWidths = const Value.absent(),
                Value<String?> inspectorColumnWidths = const Value.absent(),
                Value<bool> favouritesFolded = const Value.absent(),
                Value<bool> hotspotEnabled = const Value.absent(),
                Value<bool> hotspotBlockWhileVpnOff = const Value.absent(),
                Value<String?> hotspotName = const Value.absent(),
                Value<String?> hotspotPassphrase = const Value.absent(),
                Value<HotspotBandChoice> hotspotBand = const Value.absent(),
                Value<bool> firstRunDone = const Value.absent(),
                Value<int> notificationRationaleShownCount =
                    const Value.absent(),
                Value<bool> notificationRationaleDeclined =
                    const Value.absent(),
                Value<bool> appUpdateChecks = const Value.absent(),
                Value<bool?> testVersions = const Value.absent(),
                Value<bool> endingNotices = const Value.absent(),
                Value<bool> announcementsEnabled = const Value.absent(),
                Value<DateTime?> lastAppUpdateCheckAt = const Value.absent(),
                Value<String?> appUpdateShownVersion = const Value.absent(),
                Value<bool> startWithSystem = const Value.absent(),
                Value<bool> connectOnLaunch = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                themeMode: themeMode,
                lightPalette: lightPalette,
                interfaceScale: interfaceScale,
                reduceMotion: reduceMotion,
                localeCode: localeCode,
                homeStyle: homeStyle,
                connectLook: connectLook,
                engineMode: engineMode,
                selectedServerId: selectedServerId,
                selectedBalancerProviderId: selectedBalancerProviderId,
                selectedAllProviders: selectedAllProviders,
                selectedFavourites: selectedFavourites,
                selectedServerFromFavourites: selectedServerFromFavourites,
                xrayBalancerStrategy: xrayBalancerStrategy,
                mihomoBalancerStrategy: mihomoBalancerStrategy,
                catchAll: catchAll,
                shareHwid: shareHwid,
                hwid: hwid,
                disableIpv6: disableIpv6,
                disableUdp: disableUdp,
                fakeIp: fakeIp,
                standardDns: standardDns,
                connectedServerIds: connectedServerIds,
                connectedProxy: connectedProxy,
                connectionMode: connectionMode,
                proxyPort: proxyPort,
                proxyAuth: proxyAuth,
                proxyLogin: proxyLogin,
                proxyPassword: proxyPassword,
                tlsFingerprint: tlsFingerprint,
                updateRoute: updateRoute,
                updateProxy: updateProxy,
                updateServerId: updateServerId,
                updateBalancerProviderId: updateBalancerProviderId,
                updateAllProviders: updateAllProviders,
                updateServerProviderId: updateServerProviderId,
                checkAddresses: checkAddresses,
                probeAddress: probeAddress,
                backgroundWifiOnly: backgroundWifiOnly,
                desktopAdvanced: desktopAdvanced,
                serversTableColumnWidths: serversTableColumnWidths,
                inspectorColumnWidths: inspectorColumnWidths,
                favouritesFolded: favouritesFolded,
                hotspotEnabled: hotspotEnabled,
                hotspotBlockWhileVpnOff: hotspotBlockWhileVpnOff,
                hotspotName: hotspotName,
                hotspotPassphrase: hotspotPassphrase,
                hotspotBand: hotspotBand,
                firstRunDone: firstRunDone,
                notificationRationaleShownCount:
                    notificationRationaleShownCount,
                notificationRationaleDeclined: notificationRationaleDeclined,
                appUpdateChecks: appUpdateChecks,
                testVersions: testVersions,
                endingNotices: endingNotices,
                announcementsEnabled: announcementsEnabled,
                lastAppUpdateCheckAt: lastAppUpdateCheckAt,
                appUpdateShownVersion: appUpdateShownVersion,
                startWithSystem: startWithSystem,
                connectOnLaunch: connectOnLaunch,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<AppThemeMode> themeMode = const Value.absent(),
                Value<LightPalette> lightPalette = const Value.absent(),
                Value<double> interfaceScale = const Value.absent(),
                Value<bool?> reduceMotion = const Value.absent(),
                Value<String?> localeCode = const Value.absent(),
                Value<HomeStyle> homeStyle = const Value.absent(),
                Value<ConnectLookChoice?> connectLook = const Value.absent(),
                Value<EngineMode> engineMode = const Value.absent(),
                Value<int?> selectedServerId = const Value.absent(),
                Value<int?> selectedBalancerProviderId = const Value.absent(),
                Value<bool> selectedAllProviders = const Value.absent(),
                Value<bool> selectedFavourites = const Value.absent(),
                Value<bool> selectedServerFromFavourites = const Value.absent(),
                Value<String?> xrayBalancerStrategy = const Value.absent(),
                Value<String?> mihomoBalancerStrategy = const Value.absent(),
                Value<CatchAll> catchAll = const Value.absent(),
                Value<bool> shareHwid = const Value.absent(),
                Value<String?> hwid = const Value.absent(),
                Value<bool> disableIpv6 = const Value.absent(),
                Value<bool> disableUdp = const Value.absent(),
                Value<bool> fakeIp = const Value.absent(),
                Value<StandardDns> standardDns = const Value.absent(),
                Value<String?> connectedServerIds = const Value.absent(),
                Value<String?> connectedProxy = const Value.absent(),
                Value<ConnectionMode> connectionMode = const Value.absent(),
                Value<int> proxyPort = const Value.absent(),
                Value<bool> proxyAuth = const Value.absent(),
                Value<String?> proxyLogin = const Value.absent(),
                Value<String?> proxyPassword = const Value.absent(),
                Value<String?> tlsFingerprint = const Value.absent(),
                Value<UpdateRouteChoice> updateRoute = const Value.absent(),
                Value<String?> updateProxy = const Value.absent(),
                Value<int?> updateServerId = const Value.absent(),
                Value<int?> updateBalancerProviderId = const Value.absent(),
                Value<bool> updateAllProviders = const Value.absent(),
                Value<int?> updateServerProviderId = const Value.absent(),
                Value<String?> checkAddresses = const Value.absent(),
                Value<String?> probeAddress = const Value.absent(),
                Value<bool> backgroundWifiOnly = const Value.absent(),
                Value<bool> desktopAdvanced = const Value.absent(),
                Value<String?> serversTableColumnWidths = const Value.absent(),
                Value<String?> inspectorColumnWidths = const Value.absent(),
                Value<bool> favouritesFolded = const Value.absent(),
                Value<bool> hotspotEnabled = const Value.absent(),
                Value<bool> hotspotBlockWhileVpnOff = const Value.absent(),
                Value<String?> hotspotName = const Value.absent(),
                Value<String?> hotspotPassphrase = const Value.absent(),
                Value<HotspotBandChoice> hotspotBand = const Value.absent(),
                Value<bool> firstRunDone = const Value.absent(),
                Value<int> notificationRationaleShownCount =
                    const Value.absent(),
                Value<bool> notificationRationaleDeclined =
                    const Value.absent(),
                Value<bool> appUpdateChecks = const Value.absent(),
                Value<bool?> testVersions = const Value.absent(),
                Value<bool> endingNotices = const Value.absent(),
                Value<bool> announcementsEnabled = const Value.absent(),
                Value<DateTime?> lastAppUpdateCheckAt = const Value.absent(),
                Value<String?> appUpdateShownVersion = const Value.absent(),
                Value<bool> startWithSystem = const Value.absent(),
                Value<bool> connectOnLaunch = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                themeMode: themeMode,
                lightPalette: lightPalette,
                interfaceScale: interfaceScale,
                reduceMotion: reduceMotion,
                localeCode: localeCode,
                homeStyle: homeStyle,
                connectLook: connectLook,
                engineMode: engineMode,
                selectedServerId: selectedServerId,
                selectedBalancerProviderId: selectedBalancerProviderId,
                selectedAllProviders: selectedAllProviders,
                selectedFavourites: selectedFavourites,
                selectedServerFromFavourites: selectedServerFromFavourites,
                xrayBalancerStrategy: xrayBalancerStrategy,
                mihomoBalancerStrategy: mihomoBalancerStrategy,
                catchAll: catchAll,
                shareHwid: shareHwid,
                hwid: hwid,
                disableIpv6: disableIpv6,
                disableUdp: disableUdp,
                fakeIp: fakeIp,
                standardDns: standardDns,
                connectedServerIds: connectedServerIds,
                connectedProxy: connectedProxy,
                connectionMode: connectionMode,
                proxyPort: proxyPort,
                proxyAuth: proxyAuth,
                proxyLogin: proxyLogin,
                proxyPassword: proxyPassword,
                tlsFingerprint: tlsFingerprint,
                updateRoute: updateRoute,
                updateProxy: updateProxy,
                updateServerId: updateServerId,
                updateBalancerProviderId: updateBalancerProviderId,
                updateAllProviders: updateAllProviders,
                updateServerProviderId: updateServerProviderId,
                checkAddresses: checkAddresses,
                probeAddress: probeAddress,
                backgroundWifiOnly: backgroundWifiOnly,
                desktopAdvanced: desktopAdvanced,
                serversTableColumnWidths: serversTableColumnWidths,
                inspectorColumnWidths: inspectorColumnWidths,
                favouritesFolded: favouritesFolded,
                hotspotEnabled: hotspotEnabled,
                hotspotBlockWhileVpnOff: hotspotBlockWhileVpnOff,
                hotspotName: hotspotName,
                hotspotPassphrase: hotspotPassphrase,
                hotspotBand: hotspotBand,
                firstRunDone: firstRunDone,
                notificationRationaleShownCount:
                    notificationRationaleShownCount,
                notificationRationaleDeclined: notificationRationaleDeclined,
                appUpdateChecks: appUpdateChecks,
                testVersions: testVersions,
                endingNotices: endingNotices,
                announcementsEnabled: announcementsEnabled,
                lastAppUpdateCheckAt: lastAppUpdateCheckAt,
                appUpdateShownVersion: appUpdateShownVersion,
                startWithSystem: startWithSystem,
                connectOnLaunch: connectOnLaunch,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$AppSettingsTable, Settings>(table),
                          $$AppSettingsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            selectedServerId = false,
            selectedBalancerProviderId = false,
            updateServerId = false,
            updateBalancerProviderId = false,
            updateServerProviderId = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (selectedServerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.selectedServerId,
                            referencedTable: $$AppSettingsTableReferences
                                ._selectedServerIdTable(db),
                            referencedColumn:
                                $$AppSettingsTableReferences
                                    ._selectedServerIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (selectedBalancerProviderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.selectedBalancerProviderId,
                            referencedTable: $$AppSettingsTableReferences
                                ._selectedBalancerProviderIdTable(db),
                            referencedColumn:
                                $$AppSettingsTableReferences
                                    ._selectedBalancerProviderIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (updateServerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.updateServerId,
                            referencedTable: $$AppSettingsTableReferences
                                ._updateServerIdTable(db),
                            referencedColumn:
                                $$AppSettingsTableReferences
                                    ._updateServerIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (updateBalancerProviderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.updateBalancerProviderId,
                            referencedTable: $$AppSettingsTableReferences
                                ._updateBalancerProviderIdTable(db),
                            referencedColumn:
                                $$AppSettingsTableReferences
                                    ._updateBalancerProviderIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (updateServerProviderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.updateServerProviderId,
                            referencedTable: $$AppSettingsTableReferences
                                ._updateServerProviderIdTable(db),
                            referencedColumn:
                                $$AppSettingsTableReferences
                                    ._updateServerProviderIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      Settings,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (Settings, $$AppSettingsTableReferences),
      Settings,
      PrefetchHooks Function({
        bool selectedServerId,
        bool selectedBalancerProviderId,
        bool updateServerId,
        bool updateBalancerProviderId,
        bool updateServerProviderId,
      })
    >;
typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> providerId,
      required String url,
      Value<String?> fallbackUrl,
      Value<String?> moveUrl,
      Value<int> revision,
      Value<String?> autoroutingUrl,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<int?> updateIntervalHours,
      Value<int?> refreshIntervalHours,
      Value<DateTime?> lastFetchAt,
      Value<DateTime?> lastSuccessAt,
      Value<SubscriptionState> state,
      Value<RefusalReason?> keptListReason,
      Value<DateTime?> refusalExpiresAt,
      Value<DateTime?> refusalRefillAt,
      Value<String?> supportUrl,
      Value<String?> webPageUrl,
      Value<int?> trafficUp,
      Value<int?> trafficDown,
      Value<int?> trafficTotal,
      Value<DateTime?> expiresAt,
      Value<DateTime?> refillAt,
      Value<bool> hideTraffic,
      Value<bool> announceEnabled,
      Value<DateTime?> expiresAtSeenAt,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> providerId,
      Value<String> url,
      Value<String?> fallbackUrl,
      Value<String?> moveUrl,
      Value<int> revision,
      Value<String?> autoroutingUrl,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<int?> updateIntervalHours,
      Value<int?> refreshIntervalHours,
      Value<DateTime?> lastFetchAt,
      Value<DateTime?> lastSuccessAt,
      Value<SubscriptionState> state,
      Value<RefusalReason?> keptListReason,
      Value<DateTime?> refusalExpiresAt,
      Value<DateTime?> refusalRefillAt,
      Value<String?> supportUrl,
      Value<String?> webPageUrl,
      Value<int?> trafficUp,
      Value<int?> trafficDown,
      Value<int?> trafficTotal,
      Value<DateTime?> expiresAt,
      Value<DateTime?> refillAt,
      Value<bool> hideTraffic,
      Value<bool> announceEnabled,
      Value<DateTime?> expiresAtSeenAt,
    });

final class $$SubscriptionsTableReferences
    extends BaseReferences<_$AppDatabase, $SubscriptionsTable, Subscription> {
  $$SubscriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('subscriptions__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager get providerId {
    final $_column = $_itemColumn<int>('provider_id')!;

    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fallbackUrl => $composableBuilder(
    column: $table.fallbackUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moveUrl => $composableBuilder(
    column: $table.moveUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoroutingUrl => $composableBuilder(
    column: $table.autoroutingUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updateIntervalHours => $composableBuilder(
    column: $table.updateIntervalHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refreshIntervalHours => $composableBuilder(
    column: $table.refreshIntervalHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SubscriptionState, SubscriptionState, String>
  get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<RefusalReason?, RefusalReason, String>
  get keptListReason => $composableBuilder(
    column: $table.keptListReason,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get refusalExpiresAt => $composableBuilder(
    column: $table.refusalExpiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get refusalRefillAt => $composableBuilder(
    column: $table.refusalRefillAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supportUrl => $composableBuilder(
    column: $table.supportUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get webPageUrl => $composableBuilder(
    column: $table.webPageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trafficUp => $composableBuilder(
    column: $table.trafficUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trafficDown => $composableBuilder(
    column: $table.trafficDown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trafficTotal => $composableBuilder(
    column: $table.trafficTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get refillAt => $composableBuilder(
    column: $table.refillAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hideTraffic => $composableBuilder(
    column: $table.hideTraffic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get announceEnabled => $composableBuilder(
    column: $table.announceEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAtSeenAt => $composableBuilder(
    column: $table.expiresAtSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fallbackUrl => $composableBuilder(
    column: $table.fallbackUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moveUrl => $composableBuilder(
    column: $table.moveUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoroutingUrl => $composableBuilder(
    column: $table.autoroutingUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updateIntervalHours => $composableBuilder(
    column: $table.updateIntervalHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refreshIntervalHours => $composableBuilder(
    column: $table.refreshIntervalHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keptListReason => $composableBuilder(
    column: $table.keptListReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get refusalExpiresAt => $composableBuilder(
    column: $table.refusalExpiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get refusalRefillAt => $composableBuilder(
    column: $table.refusalRefillAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supportUrl => $composableBuilder(
    column: $table.supportUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get webPageUrl => $composableBuilder(
    column: $table.webPageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trafficUp => $composableBuilder(
    column: $table.trafficUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trafficDown => $composableBuilder(
    column: $table.trafficDown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trafficTotal => $composableBuilder(
    column: $table.trafficTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get refillAt => $composableBuilder(
    column: $table.refillAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideTraffic => $composableBuilder(
    column: $table.hideTraffic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get announceEnabled => $composableBuilder(
    column: $table.announceEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAtSeenAt => $composableBuilder(
    column: $table.expiresAtSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get fallbackUrl => $composableBuilder(
    column: $table.fallbackUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moveUrl =>
      $composableBuilder(column: $table.moveUrl, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get autoroutingUrl => $composableBuilder(
    column: $table.autoroutingUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updateIntervalHours => $composableBuilder(
    column: $table.updateIntervalHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refreshIntervalHours => $composableBuilder(
    column: $table.refreshIntervalHours,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastFetchAt => $composableBuilder(
    column: $table.lastFetchAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SubscriptionState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RefusalReason?, String> get keptListReason =>
      $composableBuilder(
        column: $table.keptListReason,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get refusalExpiresAt => $composableBuilder(
    column: $table.refusalExpiresAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get refusalRefillAt => $composableBuilder(
    column: $table.refusalRefillAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supportUrl => $composableBuilder(
    column: $table.supportUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get webPageUrl => $composableBuilder(
    column: $table.webPageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trafficUp =>
      $composableBuilder(column: $table.trafficUp, builder: (column) => column);

  GeneratedColumn<int> get trafficDown => $composableBuilder(
    column: $table.trafficDown,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trafficTotal => $composableBuilder(
    column: $table.trafficTotal,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get refillAt =>
      $composableBuilder(column: $table.refillAt, builder: (column) => column);

  GeneratedColumn<bool> get hideTraffic => $composableBuilder(
    column: $table.hideTraffic,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get announceEnabled => $composableBuilder(
    column: $table.announceEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiresAtSeenAt => $composableBuilder(
    column: $table.expiresAtSeenAt,
    builder: (column) => column,
  );

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          Subscription,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (Subscription, $$SubscriptionsTableReferences),
          Subscription,
          PrefetchHooks Function({bool providerId})
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$SubscriptionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> providerId = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> fallbackUrl = const Value.absent(),
                Value<String?> moveUrl = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String?> autoroutingUrl = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<int?> updateIntervalHours = const Value.absent(),
                Value<int?> refreshIntervalHours = const Value.absent(),
                Value<DateTime?> lastFetchAt = const Value.absent(),
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                Value<SubscriptionState> state = const Value.absent(),
                Value<RefusalReason?> keptListReason = const Value.absent(),
                Value<DateTime?> refusalExpiresAt = const Value.absent(),
                Value<DateTime?> refusalRefillAt = const Value.absent(),
                Value<String?> supportUrl = const Value.absent(),
                Value<String?> webPageUrl = const Value.absent(),
                Value<int?> trafficUp = const Value.absent(),
                Value<int?> trafficDown = const Value.absent(),
                Value<int?> trafficTotal = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime?> refillAt = const Value.absent(),
                Value<bool> hideTraffic = const Value.absent(),
                Value<bool> announceEnabled = const Value.absent(),
                Value<DateTime?> expiresAtSeenAt = const Value.absent(),
              }) => SubscriptionsCompanion(
                providerId: providerId,
                url: url,
                fallbackUrl: fallbackUrl,
                moveUrl: moveUrl,
                revision: revision,
                autoroutingUrl: autoroutingUrl,
                etag: etag,
                lastModified: lastModified,
                updateIntervalHours: updateIntervalHours,
                refreshIntervalHours: refreshIntervalHours,
                lastFetchAt: lastFetchAt,
                lastSuccessAt: lastSuccessAt,
                state: state,
                keptListReason: keptListReason,
                refusalExpiresAt: refusalExpiresAt,
                refusalRefillAt: refusalRefillAt,
                supportUrl: supportUrl,
                webPageUrl: webPageUrl,
                trafficUp: trafficUp,
                trafficDown: trafficDown,
                trafficTotal: trafficTotal,
                expiresAt: expiresAt,
                refillAt: refillAt,
                hideTraffic: hideTraffic,
                announceEnabled: announceEnabled,
                expiresAtSeenAt: expiresAtSeenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> providerId = const Value.absent(),
                required String url,
                Value<String?> fallbackUrl = const Value.absent(),
                Value<String?> moveUrl = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String?> autoroutingUrl = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<int?> updateIntervalHours = const Value.absent(),
                Value<int?> refreshIntervalHours = const Value.absent(),
                Value<DateTime?> lastFetchAt = const Value.absent(),
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                Value<SubscriptionState> state = const Value.absent(),
                Value<RefusalReason?> keptListReason = const Value.absent(),
                Value<DateTime?> refusalExpiresAt = const Value.absent(),
                Value<DateTime?> refusalRefillAt = const Value.absent(),
                Value<String?> supportUrl = const Value.absent(),
                Value<String?> webPageUrl = const Value.absent(),
                Value<int?> trafficUp = const Value.absent(),
                Value<int?> trafficDown = const Value.absent(),
                Value<int?> trafficTotal = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime?> refillAt = const Value.absent(),
                Value<bool> hideTraffic = const Value.absent(),
                Value<bool> announceEnabled = const Value.absent(),
                Value<DateTime?> expiresAtSeenAt = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                providerId: providerId,
                url: url,
                fallbackUrl: fallbackUrl,
                moveUrl: moveUrl,
                revision: revision,
                autoroutingUrl: autoroutingUrl,
                etag: etag,
                lastModified: lastModified,
                updateIntervalHours: updateIntervalHours,
                refreshIntervalHours: refreshIntervalHours,
                lastFetchAt: lastFetchAt,
                lastSuccessAt: lastSuccessAt,
                state: state,
                keptListReason: keptListReason,
                refusalExpiresAt: refusalExpiresAt,
                refusalRefillAt: refusalRefillAt,
                supportUrl: supportUrl,
                webPageUrl: webPageUrl,
                trafficUp: trafficUp,
                trafficDown: trafficDown,
                trafficTotal: trafficTotal,
                expiresAt: expiresAt,
                refillAt: refillAt,
                hideTraffic: hideTraffic,
                announceEnabled: announceEnabled,
                expiresAtSeenAt: expiresAtSeenAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$SubscriptionsTable, Subscription>(table),
                          $$SubscriptionsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({providerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (providerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.providerId,
                            referencedTable: $$SubscriptionsTableReferences
                                ._providerIdTable(db),
                            referencedColumn:
                                $$SubscriptionsTableReferences
                                    ._providerIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      Subscription,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (Subscription, $$SubscriptionsTableReferences),
      Subscription,
      PrefetchHooks Function({bool providerId})
    >;
typedef $$RuleGroupsTableCreateCompanionBuilder =
    RuleGroupsCompanion Function({
      Value<int> id,
      Value<int?> providerId,
      Value<bool> enabled,
      Value<bool> isDefault,
      Value<String?> name,
      Value<String?> geoipUrl,
      Value<String?> geositeUrl,
      Value<String?> domainStrategy,
      Value<String?> dnsServers,
      Value<String?> dnsDirectServers,
      Value<String?> dnsHosts,
      Value<bool?> deliveredByCurrentAddress,
      Value<bool> providerContentEdited,
      Value<int> droppedEntryCount,
      Value<bool> scopedToServerGroups,
      Value<int> position,
    });
typedef $$RuleGroupsTableUpdateCompanionBuilder =
    RuleGroupsCompanion Function({
      Value<int> id,
      Value<int?> providerId,
      Value<bool> enabled,
      Value<bool> isDefault,
      Value<String?> name,
      Value<String?> geoipUrl,
      Value<String?> geositeUrl,
      Value<String?> domainStrategy,
      Value<String?> dnsServers,
      Value<String?> dnsDirectServers,
      Value<String?> dnsHosts,
      Value<bool?> deliveredByCurrentAddress,
      Value<bool> providerContentEdited,
      Value<int> droppedEntryCount,
      Value<bool> scopedToServerGroups,
      Value<int> position,
    });

final class $$RuleGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $RuleGroupsTable, RuleGroup> {
  $$RuleGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('rule_groups__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager? get providerId {
    final $_column = $_itemColumn<int>('provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RuleGroupScopesTable, List<RuleGroupScope>>
  _ruleGroupScopesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleGroupScopes,
    aliasName: 'rule_groups__id__rule_group_scopes__group_id',
  );

  $$RuleGroupScopesTableProcessedTableManager get ruleGroupScopesRefs {
    final manager = $$RuleGroupScopesTableTableManager(
      $_db,
      $_db.ruleGroupScopes,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _ruleGroupScopesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RulesTable, List<RoutingRule>> _rulesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rules,
    aliasName: 'rule_groups__id__rules__group_id',
  );

  $$RulesTableProcessedTableManager get rulesRefs {
    final manager = $$RulesTableTableManager(
      $_db,
      $_db.rules,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_rulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RuleGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $RuleGroupsTable> {
  $$RuleGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geoipUrl => $composableBuilder(
    column: $table.geoipUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geositeUrl => $composableBuilder(
    column: $table.geositeUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domainStrategy => $composableBuilder(
    column: $table.domainStrategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dnsServers => $composableBuilder(
    column: $table.dnsServers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dnsDirectServers => $composableBuilder(
    column: $table.dnsDirectServers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dnsHosts => $composableBuilder(
    column: $table.dnsHosts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deliveredByCurrentAddress => $composableBuilder(
    column: $table.deliveredByCurrentAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get providerContentEdited => $composableBuilder(
    column: $table.providerContentEdited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get droppedEntryCount => $composableBuilder(
    column: $table.droppedEntryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scopedToServerGroups => $composableBuilder(
    column: $table.scopedToServerGroups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ruleGroupScopesRefs(
    Expression<bool> Function($$RuleGroupScopesTableFilterComposer f) f,
  ) {
    final $$RuleGroupScopesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleGroupScopes,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupScopesTableFilterComposer(
            $db: $db,
            $table: $db.ruleGroupScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> rulesRefs(
    Expression<bool> Function($$RulesTableFilterComposer f) f,
  ) {
    final $$RulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableFilterComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RuleGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $RuleGroupsTable> {
  $$RuleGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geoipUrl => $composableBuilder(
    column: $table.geoipUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geositeUrl => $composableBuilder(
    column: $table.geositeUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domainStrategy => $composableBuilder(
    column: $table.domainStrategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dnsServers => $composableBuilder(
    column: $table.dnsServers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dnsDirectServers => $composableBuilder(
    column: $table.dnsDirectServers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dnsHosts => $composableBuilder(
    column: $table.dnsHosts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deliveredByCurrentAddress => $composableBuilder(
    column: $table.deliveredByCurrentAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get providerContentEdited => $composableBuilder(
    column: $table.providerContentEdited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get droppedEntryCount => $composableBuilder(
    column: $table.droppedEntryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scopedToServerGroups => $composableBuilder(
    column: $table.scopedToServerGroups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuleGroupsTable> {
  $$RuleGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get geoipUrl =>
      $composableBuilder(column: $table.geoipUrl, builder: (column) => column);

  GeneratedColumn<String> get geositeUrl => $composableBuilder(
    column: $table.geositeUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get domainStrategy => $composableBuilder(
    column: $table.domainStrategy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dnsServers => $composableBuilder(
    column: $table.dnsServers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dnsDirectServers => $composableBuilder(
    column: $table.dnsDirectServers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dnsHosts =>
      $composableBuilder(column: $table.dnsHosts, builder: (column) => column);

  GeneratedColumn<bool> get deliveredByCurrentAddress => $composableBuilder(
    column: $table.deliveredByCurrentAddress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get providerContentEdited => $composableBuilder(
    column: $table.providerContentEdited,
    builder: (column) => column,
  );

  GeneratedColumn<int> get droppedEntryCount => $composableBuilder(
    column: $table.droppedEntryCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scopedToServerGroups => $composableBuilder(
    column: $table.scopedToServerGroups,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ruleGroupScopesRefs<T extends Object>(
    Expression<T> Function($$RuleGroupScopesTableAnnotationComposer a) f,
  ) {
    final $$RuleGroupScopesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleGroupScopes,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupScopesTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleGroupScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> rulesRefs<T extends Object>(
    Expression<T> Function($$RulesTableAnnotationComposer a) f,
  ) {
    final $$RulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableAnnotationComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RuleGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleGroupsTable,
          RuleGroup,
          $$RuleGroupsTableFilterComposer,
          $$RuleGroupsTableOrderingComposer,
          $$RuleGroupsTableAnnotationComposer,
          $$RuleGroupsTableCreateCompanionBuilder,
          $$RuleGroupsTableUpdateCompanionBuilder,
          (RuleGroup, $$RuleGroupsTableReferences),
          RuleGroup,
          PrefetchHooks Function({
            bool providerId,
            bool ruleGroupScopesRefs,
            bool rulesRefs,
          })
        > {
  $$RuleGroupsTableTableManager(_$AppDatabase db, $RuleGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RuleGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RuleGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$RuleGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> providerId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> geoipUrl = const Value.absent(),
                Value<String?> geositeUrl = const Value.absent(),
                Value<String?> domainStrategy = const Value.absent(),
                Value<String?> dnsServers = const Value.absent(),
                Value<String?> dnsDirectServers = const Value.absent(),
                Value<String?> dnsHosts = const Value.absent(),
                Value<bool?> deliveredByCurrentAddress = const Value.absent(),
                Value<bool> providerContentEdited = const Value.absent(),
                Value<int> droppedEntryCount = const Value.absent(),
                Value<bool> scopedToServerGroups = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => RuleGroupsCompanion(
                id: id,
                providerId: providerId,
                enabled: enabled,
                isDefault: isDefault,
                name: name,
                geoipUrl: geoipUrl,
                geositeUrl: geositeUrl,
                domainStrategy: domainStrategy,
                dnsServers: dnsServers,
                dnsDirectServers: dnsDirectServers,
                dnsHosts: dnsHosts,
                deliveredByCurrentAddress: deliveredByCurrentAddress,
                providerContentEdited: providerContentEdited,
                droppedEntryCount: droppedEntryCount,
                scopedToServerGroups: scopedToServerGroups,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> providerId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> geoipUrl = const Value.absent(),
                Value<String?> geositeUrl = const Value.absent(),
                Value<String?> domainStrategy = const Value.absent(),
                Value<String?> dnsServers = const Value.absent(),
                Value<String?> dnsDirectServers = const Value.absent(),
                Value<String?> dnsHosts = const Value.absent(),
                Value<bool?> deliveredByCurrentAddress = const Value.absent(),
                Value<bool> providerContentEdited = const Value.absent(),
                Value<int> droppedEntryCount = const Value.absent(),
                Value<bool> scopedToServerGroups = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => RuleGroupsCompanion.insert(
                id: id,
                providerId: providerId,
                enabled: enabled,
                isDefault: isDefault,
                name: name,
                geoipUrl: geoipUrl,
                geositeUrl: geositeUrl,
                domainStrategy: domainStrategy,
                dnsServers: dnsServers,
                dnsDirectServers: dnsDirectServers,
                dnsHosts: dnsHosts,
                deliveredByCurrentAddress: deliveredByCurrentAddress,
                providerContentEdited: providerContentEdited,
                droppedEntryCount: droppedEntryCount,
                scopedToServerGroups: scopedToServerGroups,
                position: position,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$RuleGroupsTable, RuleGroup>(table),
                          $$RuleGroupsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            providerId = false,
            ruleGroupScopesRefs = false,
            rulesRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (ruleGroupScopesRefs) db.ruleGroupScopes,
                if (rulesRefs) db.rules,
              ],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (providerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.providerId,
                            referencedTable: $$RuleGroupsTableReferences
                                ._providerIdTable(db),
                            referencedColumn:
                                $$RuleGroupsTableReferences
                                    ._providerIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ruleGroupScopesRefs)
                    await $_getPrefetchedData<
                      RuleGroup,
                      $RuleGroupsTable,
                      RuleGroupScope
                    >(
                      currentTable: table,
                      referencedTable: $$RuleGroupsTableReferences
                          ._ruleGroupScopesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$RuleGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleGroupScopesRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.groupId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (rulesRefs)
                    await $_getPrefetchedData<
                      RuleGroup,
                      $RuleGroupsTable,
                      RoutingRule
                    >(
                      currentTable: table,
                      referencedTable: $$RuleGroupsTableReferences
                          ._rulesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$RuleGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).rulesRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.groupId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RuleGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleGroupsTable,
      RuleGroup,
      $$RuleGroupsTableFilterComposer,
      $$RuleGroupsTableOrderingComposer,
      $$RuleGroupsTableAnnotationComposer,
      $$RuleGroupsTableCreateCompanionBuilder,
      $$RuleGroupsTableUpdateCompanionBuilder,
      (RuleGroup, $$RuleGroupsTableReferences),
      RuleGroup,
      PrefetchHooks Function({
        bool providerId,
        bool ruleGroupScopesRefs,
        bool rulesRefs,
      })
    >;
typedef $$RuleGroupScopesTableCreateCompanionBuilder =
    RuleGroupScopesCompanion Function({
      required int groupId,
      required int providerId,
      Value<int> rowid,
    });
typedef $$RuleGroupScopesTableUpdateCompanionBuilder =
    RuleGroupScopesCompanion Function({
      Value<int> groupId,
      Value<int> providerId,
      Value<int> rowid,
    });

final class $$RuleGroupScopesTableReferences
    extends
        BaseReferences<_$AppDatabase, $RuleGroupScopesTable, RuleGroupScope> {
  $$RuleGroupScopesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RuleGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.ruleGroups.createAlias('rule_group_scopes__group_id__rule_groups__id');

  $$RuleGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$RuleGroupsTableTableManager(
      $_db,
      $_db.ruleGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('rule_group_scopes__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager get providerId {
    final $_column = $_itemColumn<int>('provider_id')!;

    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RuleGroupScopesTableFilterComposer
    extends Composer<_$AppDatabase, $RuleGroupScopesTable> {
  $$RuleGroupScopesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$RuleGroupsTableFilterComposer get groupId {
    final $$RuleGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableFilterComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleGroupScopesTableOrderingComposer
    extends Composer<_$AppDatabase, $RuleGroupScopesTable> {
  $$RuleGroupScopesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$RuleGroupsTableOrderingComposer get groupId {
    final $$RuleGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleGroupScopesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuleGroupScopesTable> {
  $$RuleGroupScopesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$RuleGroupsTableAnnotationComposer get groupId {
    final $$RuleGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleGroupScopesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleGroupScopesTable,
          RuleGroupScope,
          $$RuleGroupScopesTableFilterComposer,
          $$RuleGroupScopesTableOrderingComposer,
          $$RuleGroupScopesTableAnnotationComposer,
          $$RuleGroupScopesTableCreateCompanionBuilder,
          $$RuleGroupScopesTableUpdateCompanionBuilder,
          (RuleGroupScope, $$RuleGroupScopesTableReferences),
          RuleGroupScope,
          PrefetchHooks Function({bool groupId, bool providerId})
        > {
  $$RuleGroupScopesTableTableManager(
    _$AppDatabase db,
    $RuleGroupScopesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$RuleGroupScopesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RuleGroupScopesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$RuleGroupScopesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> groupId = const Value.absent(),
                Value<int> providerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RuleGroupScopesCompanion(
                groupId: groupId,
                providerId: providerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int groupId,
                required int providerId,
                Value<int> rowid = const Value.absent(),
              }) => RuleGroupScopesCompanion.insert(
                groupId: groupId,
                providerId: providerId,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$RuleGroupScopesTable, RuleGroupScope>(
                            table,
                          ),
                          $$RuleGroupScopesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({groupId = false, providerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (groupId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$RuleGroupScopesTableReferences
                                ._groupIdTable(db),
                            referencedColumn:
                                $$RuleGroupScopesTableReferences
                                    ._groupIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (providerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.providerId,
                            referencedTable: $$RuleGroupScopesTableReferences
                                ._providerIdTable(db),
                            referencedColumn:
                                $$RuleGroupScopesTableReferences
                                    ._providerIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RuleGroupScopesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleGroupScopesTable,
      RuleGroupScope,
      $$RuleGroupScopesTableFilterComposer,
      $$RuleGroupScopesTableOrderingComposer,
      $$RuleGroupScopesTableAnnotationComposer,
      $$RuleGroupScopesTableCreateCompanionBuilder,
      $$RuleGroupScopesTableUpdateCompanionBuilder,
      (RuleGroupScope, $$RuleGroupScopesTableReferences),
      RuleGroupScope,
      PrefetchHooks Function({bool groupId, bool providerId})
    >;
typedef $$RulesTableCreateCompanionBuilder =
    RulesCompanion Function({
      Value<int> id,
      required int groupId,
      required RuleKind kind,
      required String value,
      required RuleOutcome outcome,
      Value<int> sortIndex,
      Value<bool?> geoTagPresent,
      Value<bool> fromAppList,
    });
typedef $$RulesTableUpdateCompanionBuilder =
    RulesCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<RuleKind> kind,
      Value<String> value,
      Value<RuleOutcome> outcome,
      Value<int> sortIndex,
      Value<bool?> geoTagPresent,
      Value<bool> fromAppList,
    });

final class $$RulesTableReferences
    extends BaseReferences<_$AppDatabase, $RulesTable, RoutingRule> {
  $$RulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RuleGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.ruleGroups.createAlias('rules__group_id__rule_groups__id');

  $$RuleGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$RuleGroupsTableTableManager(
      $_db,
      $_db.ruleGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RuleTargetsTable, List<RuleTarget>>
  _ruleTargetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleTargets,
    aliasName: 'rules__id__rule_targets__rule_id',
  );

  $$RuleTargetsTableProcessedTableManager get ruleTargetsRefs {
    final manager = $$RuleTargetsTableTableManager(
      $_db,
      $_db.ruleTargets,
    ).filter((f) => f.ruleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ruleTargetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RuleTargetHopsTable, List<RuleTargetHop>>
  _ruleTargetHopsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ruleTargetHops,
    aliasName: 'rules__id__rule_target_hops__rule_id',
  );

  $$RuleTargetHopsTableProcessedTableManager get ruleTargetHopsRefs {
    final manager = $$RuleTargetHopsTableTableManager(
      $_db,
      $_db.ruleTargetHops,
    ).filter((f) => f.ruleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ruleTargetHopsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RulesTableFilterComposer extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RuleKind, RuleKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RuleOutcome, RuleOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get geoTagPresent => $composableBuilder(
    column: $table.geoTagPresent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fromAppList => $composableBuilder(
    column: $table.fromAppList,
    builder: (column) => ColumnFilters(column),
  );

  $$RuleGroupsTableFilterComposer get groupId {
    final $$RuleGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableFilterComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ruleTargetsRefs(
    Expression<bool> Function($$RuleTargetsTableFilterComposer f) f,
  ) {
    final $$RuleTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargets,
      getReferencedColumn: (t) => t.ruleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetsTableFilterComposer(
            $db: $db,
            $table: $db.ruleTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ruleTargetHopsRefs(
    Expression<bool> Function($$RuleTargetHopsTableFilterComposer f) f,
  ) {
    final $$RuleTargetHopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargetHops,
      getReferencedColumn: (t) => t.ruleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetHopsTableFilterComposer(
            $db: $db,
            $table: $db.ruleTargetHops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RulesTableOrderingComposer
    extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get geoTagPresent => $composableBuilder(
    column: $table.geoTagPresent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromAppList => $composableBuilder(
    column: $table.fromAppList,
    builder: (column) => ColumnOrderings(column),
  );

  $$RuleGroupsTableOrderingComposer get groupId {
    final $$RuleGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RuleKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RuleOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<bool> get geoTagPresent => $composableBuilder(
    column: $table.geoTagPresent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get fromAppList => $composableBuilder(
    column: $table.fromAppList,
    builder: (column) => column,
  );

  $$RuleGroupsTableAnnotationComposer get groupId {
    final $$RuleGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.ruleGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ruleTargetsRefs<T extends Object>(
    Expression<T> Function($$RuleTargetsTableAnnotationComposer a) f,
  ) {
    final $$RuleTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargets,
      getReferencedColumn: (t) => t.ruleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ruleTargetHopsRefs<T extends Object>(
    Expression<T> Function($$RuleTargetHopsTableAnnotationComposer a) f,
  ) {
    final $$RuleTargetHopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ruleTargetHops,
      getReferencedColumn: (t) => t.ruleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuleTargetHopsTableAnnotationComposer(
            $db: $db,
            $table: $db.ruleTargetHops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RulesTable,
          RoutingRule,
          $$RulesTableFilterComposer,
          $$RulesTableOrderingComposer,
          $$RulesTableAnnotationComposer,
          $$RulesTableCreateCompanionBuilder,
          $$RulesTableUpdateCompanionBuilder,
          (RoutingRule, $$RulesTableReferences),
          RoutingRule,
          PrefetchHooks Function({
            bool groupId,
            bool ruleTargetsRefs,
            bool ruleTargetHopsRefs,
          })
        > {
  $$RulesTableTableManager(_$AppDatabase db, $RulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$RulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<RuleKind> kind = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<RuleOutcome> outcome = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<bool?> geoTagPresent = const Value.absent(),
                Value<bool> fromAppList = const Value.absent(),
              }) => RulesCompanion(
                id: id,
                groupId: groupId,
                kind: kind,
                value: value,
                outcome: outcome,
                sortIndex: sortIndex,
                geoTagPresent: geoTagPresent,
                fromAppList: fromAppList,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required RuleKind kind,
                required String value,
                required RuleOutcome outcome,
                Value<int> sortIndex = const Value.absent(),
                Value<bool?> geoTagPresent = const Value.absent(),
                Value<bool> fromAppList = const Value.absent(),
              }) => RulesCompanion.insert(
                id: id,
                groupId: groupId,
                kind: kind,
                value: value,
                outcome: outcome,
                sortIndex: sortIndex,
                geoTagPresent: geoTagPresent,
                fromAppList: fromAppList,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$RulesTable, RoutingRule>(table),
                          $$RulesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            groupId = false,
            ruleTargetsRefs = false,
            ruleTargetHopsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (ruleTargetsRefs) db.ruleTargets,
                if (ruleTargetHopsRefs) db.ruleTargetHops,
              ],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (groupId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$RulesTableReferences
                                ._groupIdTable(db),
                            referencedColumn:
                                $$RulesTableReferences._groupIdTable(db).id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ruleTargetsRefs)
                    await $_getPrefetchedData<
                      RoutingRule,
                      $RulesTable,
                      RuleTarget
                    >(
                      currentTable: table,
                      referencedTable: $$RulesTableReferences
                          ._ruleTargetsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$RulesTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleTargetsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) =>
                              referencedItems.where((e) => e.ruleId == item.id),
                      typedResults: items,
                    ),
                  if (ruleTargetHopsRefs)
                    await $_getPrefetchedData<
                      RoutingRule,
                      $RulesTable,
                      RuleTargetHop
                    >(
                      currentTable: table,
                      referencedTable: $$RulesTableReferences
                          ._ruleTargetHopsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$RulesTableReferences(
                                db,
                                table,
                                p0,
                              ).ruleTargetHopsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) =>
                              referencedItems.where((e) => e.ruleId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RulesTable,
      RoutingRule,
      $$RulesTableFilterComposer,
      $$RulesTableOrderingComposer,
      $$RulesTableAnnotationComposer,
      $$RulesTableCreateCompanionBuilder,
      $$RulesTableUpdateCompanionBuilder,
      (RoutingRule, $$RulesTableReferences),
      RoutingRule,
      PrefetchHooks Function({
        bool groupId,
        bool ruleTargetsRefs,
        bool ruleTargetHopsRefs,
      })
    >;
typedef $$RuleTargetsTableCreateCompanionBuilder =
    RuleTargetsCompanion Function({
      Value<int> ruleId,
      required RuleTargetKind kind,
      Value<int?> serverId,
      Value<int?> providerId,
      Value<String> name,
    });
typedef $$RuleTargetsTableUpdateCompanionBuilder =
    RuleTargetsCompanion Function({
      Value<int> ruleId,
      Value<RuleTargetKind> kind,
      Value<int?> serverId,
      Value<int?> providerId,
      Value<String> name,
    });

final class $$RuleTargetsTableReferences
    extends BaseReferences<_$AppDatabase, $RuleTargetsTable, RuleTarget> {
  $$RuleTargetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RulesTable _ruleIdTable(_$AppDatabase db) =>
      db.rules.createAlias('rule_targets__rule_id__rules__id');

  $$RulesTableProcessedTableManager get ruleId {
    final $_column = $_itemColumn<int>('rule_id')!;

    final manager = $$RulesTableTableManager(
      $_db,
      $_db.rules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ruleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ServersTable _serverIdTable(_$AppDatabase db) =>
      db.servers.createAlias('rule_targets__server_id__servers__id');

  $$ServersTableProcessedTableManager? get serverId {
    final $_column = $_itemColumn<int>('server_id');
    if ($_column == null) return null;
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('rule_targets__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager? get providerId {
    final $_column = $_itemColumn<int>('provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RuleTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $RuleTargetsTable> {
  $$RuleTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RuleTargetKind, RuleTargetKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$RulesTableFilterComposer get ruleId {
    final $$RulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruleId,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableFilterComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableFilterComposer get serverId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $RuleTargetsTable> {
  $$RuleTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$RulesTableOrderingComposer get ruleId {
    final $$RulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruleId,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableOrderingComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableOrderingComposer get serverId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuleTargetsTable> {
  $$RuleTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RuleTargetKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$RulesTableAnnotationComposer get ruleId {
    final $$RulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruleId,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableAnnotationComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableAnnotationComposer get serverId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleTargetsTable,
          RuleTarget,
          $$RuleTargetsTableFilterComposer,
          $$RuleTargetsTableOrderingComposer,
          $$RuleTargetsTableAnnotationComposer,
          $$RuleTargetsTableCreateCompanionBuilder,
          $$RuleTargetsTableUpdateCompanionBuilder,
          (RuleTarget, $$RuleTargetsTableReferences),
          RuleTarget,
          PrefetchHooks Function({bool ruleId, bool serverId, bool providerId})
        > {
  $$RuleTargetsTableTableManager(_$AppDatabase db, $RuleTargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RuleTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RuleTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$RuleTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ruleId = const Value.absent(),
                Value<RuleTargetKind> kind = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<int?> providerId = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => RuleTargetsCompanion(
                ruleId: ruleId,
                kind: kind,
                serverId: serverId,
                providerId: providerId,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> ruleId = const Value.absent(),
                required RuleTargetKind kind,
                Value<int?> serverId = const Value.absent(),
                Value<int?> providerId = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => RuleTargetsCompanion.insert(
                ruleId: ruleId,
                kind: kind,
                serverId: serverId,
                providerId: providerId,
                name: name,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$RuleTargetsTable, RuleTarget>(table),
                          $$RuleTargetsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            ruleId = false,
            serverId = false,
            providerId = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (ruleId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.ruleId,
                            referencedTable: $$RuleTargetsTableReferences
                                ._ruleIdTable(db),
                            referencedColumn:
                                $$RuleTargetsTableReferences
                                    ._ruleIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (serverId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.serverId,
                            referencedTable: $$RuleTargetsTableReferences
                                ._serverIdTable(db),
                            referencedColumn:
                                $$RuleTargetsTableReferences
                                    ._serverIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (providerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.providerId,
                            referencedTable: $$RuleTargetsTableReferences
                                ._providerIdTable(db),
                            referencedColumn:
                                $$RuleTargetsTableReferences
                                    ._providerIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RuleTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleTargetsTable,
      RuleTarget,
      $$RuleTargetsTableFilterComposer,
      $$RuleTargetsTableOrderingComposer,
      $$RuleTargetsTableAnnotationComposer,
      $$RuleTargetsTableCreateCompanionBuilder,
      $$RuleTargetsTableUpdateCompanionBuilder,
      (RuleTarget, $$RuleTargetsTableReferences),
      RuleTarget,
      PrefetchHooks Function({bool ruleId, bool serverId, bool providerId})
    >;
typedef $$RuleTargetHopsTableCreateCompanionBuilder =
    RuleTargetHopsCompanion Function({
      required int ruleId,
      required int position,
      Value<int?> serverId,
      Value<String> label,
      Value<int> rowid,
    });
typedef $$RuleTargetHopsTableUpdateCompanionBuilder =
    RuleTargetHopsCompanion Function({
      Value<int> ruleId,
      Value<int> position,
      Value<int?> serverId,
      Value<String> label,
      Value<int> rowid,
    });

final class $$RuleTargetHopsTableReferences
    extends BaseReferences<_$AppDatabase, $RuleTargetHopsTable, RuleTargetHop> {
  $$RuleTargetHopsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RulesTable _ruleIdTable(_$AppDatabase db) =>
      db.rules.createAlias('rule_target_hops__rule_id__rules__id');

  $$RulesTableProcessedTableManager get ruleId {
    final $_column = $_itemColumn<int>('rule_id')!;

    final manager = $$RulesTableTableManager(
      $_db,
      $_db.rules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ruleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ServersTable _serverIdTable(_$AppDatabase db) =>
      db.servers.createAlias('rule_target_hops__server_id__servers__id');

  $$ServersTableProcessedTableManager? get serverId {
    final $_column = $_itemColumn<int>('server_id');
    if ($_column == null) return null;
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RuleTargetHopsTableFilterComposer
    extends Composer<_$AppDatabase, $RuleTargetHopsTable> {
  $$RuleTargetHopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  $$RulesTableFilterComposer get ruleId {
    final $$RulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruleId,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableFilterComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableFilterComposer get serverId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleTargetHopsTableOrderingComposer
    extends Composer<_$AppDatabase, $RuleTargetHopsTable> {
  $$RuleTargetHopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  $$RulesTableOrderingComposer get ruleId {
    final $$RulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruleId,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableOrderingComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableOrderingComposer get serverId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleTargetHopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuleTargetHopsTable> {
  $$RuleTargetHopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  $$RulesTableAnnotationComposer get ruleId {
    final $$RulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruleId,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableAnnotationComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableAnnotationComposer get serverId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RuleTargetHopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleTargetHopsTable,
          RuleTargetHop,
          $$RuleTargetHopsTableFilterComposer,
          $$RuleTargetHopsTableOrderingComposer,
          $$RuleTargetHopsTableAnnotationComposer,
          $$RuleTargetHopsTableCreateCompanionBuilder,
          $$RuleTargetHopsTableUpdateCompanionBuilder,
          (RuleTargetHop, $$RuleTargetHopsTableReferences),
          RuleTargetHop,
          PrefetchHooks Function({bool ruleId, bool serverId})
        > {
  $$RuleTargetHopsTableTableManager(
    _$AppDatabase db,
    $RuleTargetHopsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RuleTargetHopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$RuleTargetHopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$RuleTargetHopsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> ruleId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RuleTargetHopsCompanion(
                ruleId: ruleId,
                position: position,
                serverId: serverId,
                label: label,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int ruleId,
                required int position,
                Value<int?> serverId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RuleTargetHopsCompanion.insert(
                ruleId: ruleId,
                position: position,
                serverId: serverId,
                label: label,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$RuleTargetHopsTable, RuleTargetHop>(
                            table,
                          ),
                          $$RuleTargetHopsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({ruleId = false, serverId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (ruleId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.ruleId,
                            referencedTable: $$RuleTargetHopsTableReferences
                                ._ruleIdTable(db),
                            referencedColumn:
                                $$RuleTargetHopsTableReferences
                                    ._ruleIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (serverId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.serverId,
                            referencedTable: $$RuleTargetHopsTableReferences
                                ._serverIdTable(db),
                            referencedColumn:
                                $$RuleTargetHopsTableReferences
                                    ._serverIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RuleTargetHopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleTargetHopsTable,
      RuleTargetHop,
      $$RuleTargetHopsTableFilterComposer,
      $$RuleTargetHopsTableOrderingComposer,
      $$RuleTargetHopsTableAnnotationComposer,
      $$RuleTargetHopsTableCreateCompanionBuilder,
      $$RuleTargetHopsTableUpdateCompanionBuilder,
      (RuleTargetHop, $$RuleTargetHopsTableReferences),
      RuleTargetHop,
      PrefetchHooks Function({bool ruleId, bool serverId})
    >;
typedef $$GeoSourcesTableCreateCompanionBuilder =
    GeoSourcesCompanion Function({
      Value<int> id,
      required String url,
      Value<String?> sha256,
      Value<int?> bytes,
      Value<String?> upstreamSha256,
      Value<int?> upstreamBytes,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<DateTime?> fetchedAt,
      Value<DateTime?> heldAt,
      Value<DateTime?> nextTryAt,
      Value<bool> refusedTooLarge,
    });
typedef $$GeoSourcesTableUpdateCompanionBuilder =
    GeoSourcesCompanion Function({
      Value<int> id,
      Value<String> url,
      Value<String?> sha256,
      Value<int?> bytes,
      Value<String?> upstreamSha256,
      Value<int?> upstreamBytes,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<DateTime?> fetchedAt,
      Value<DateTime?> heldAt,
      Value<DateTime?> nextTryAt,
      Value<bool> refusedTooLarge,
    });

final class $$GeoSourcesTableReferences
    extends BaseReferences<_$AppDatabase, $GeoSourcesTable, GeoSource> {
  $$GeoSourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GeoTagsTable, List<GeoTag>> _geoTagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.geoTags,
    aliasName: 'geo_sources__id__geo_tags__source_id',
  );

  $$GeoTagsTableProcessedTableManager get geoTagsRefs {
    final manager = $$GeoTagsTableTableManager(
      $_db,
      $_db.geoTags,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_geoTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GeoSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $GeoSourcesTable> {
  $$GeoSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get upstreamSha256 => $composableBuilder(
    column: $table.upstreamSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get upstreamBytes => $composableBuilder(
    column: $table.upstreamBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get heldAt => $composableBuilder(
    column: $table.heldAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get refusedTooLarge => $composableBuilder(
    column: $table.refusedTooLarge,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> geoTagsRefs(
    Expression<bool> Function($$GeoTagsTableFilterComposer f) f,
  ) {
    final $$GeoTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.geoTags,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeoTagsTableFilterComposer(
            $db: $db,
            $table: $db.geoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GeoSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $GeoSourcesTable> {
  $$GeoSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get upstreamSha256 => $composableBuilder(
    column: $table.upstreamSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get upstreamBytes => $composableBuilder(
    column: $table.upstreamBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get heldAt => $composableBuilder(
    column: $table.heldAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get refusedTooLarge => $composableBuilder(
    column: $table.refusedTooLarge,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GeoSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GeoSourcesTable> {
  $$GeoSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get upstreamSha256 => $composableBuilder(
    column: $table.upstreamSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get upstreamBytes => $composableBuilder(
    column: $table.upstreamBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get heldAt =>
      $composableBuilder(column: $table.heldAt, builder: (column) => column);

  GeneratedColumn<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  GeneratedColumn<bool> get refusedTooLarge => $composableBuilder(
    column: $table.refusedTooLarge,
    builder: (column) => column,
  );

  Expression<T> geoTagsRefs<T extends Object>(
    Expression<T> Function($$GeoTagsTableAnnotationComposer a) f,
  ) {
    final $$GeoTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.geoTags,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeoTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.geoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GeoSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GeoSourcesTable,
          GeoSource,
          $$GeoSourcesTableFilterComposer,
          $$GeoSourcesTableOrderingComposer,
          $$GeoSourcesTableAnnotationComposer,
          $$GeoSourcesTableCreateCompanionBuilder,
          $$GeoSourcesTableUpdateCompanionBuilder,
          (GeoSource, $$GeoSourcesTableReferences),
          GeoSource,
          PrefetchHooks Function({bool geoTagsRefs})
        > {
  $$GeoSourcesTableTableManager(_$AppDatabase db, $GeoSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$GeoSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$GeoSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$GeoSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<int?> bytes = const Value.absent(),
                Value<String?> upstreamSha256 = const Value.absent(),
                Value<int?> upstreamBytes = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<DateTime?> fetchedAt = const Value.absent(),
                Value<DateTime?> heldAt = const Value.absent(),
                Value<DateTime?> nextTryAt = const Value.absent(),
                Value<bool> refusedTooLarge = const Value.absent(),
              }) => GeoSourcesCompanion(
                id: id,
                url: url,
                sha256: sha256,
                bytes: bytes,
                upstreamSha256: upstreamSha256,
                upstreamBytes: upstreamBytes,
                etag: etag,
                lastModified: lastModified,
                fetchedAt: fetchedAt,
                heldAt: heldAt,
                nextTryAt: nextTryAt,
                refusedTooLarge: refusedTooLarge,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String url,
                Value<String?> sha256 = const Value.absent(),
                Value<int?> bytes = const Value.absent(),
                Value<String?> upstreamSha256 = const Value.absent(),
                Value<int?> upstreamBytes = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<DateTime?> fetchedAt = const Value.absent(),
                Value<DateTime?> heldAt = const Value.absent(),
                Value<DateTime?> nextTryAt = const Value.absent(),
                Value<bool> refusedTooLarge = const Value.absent(),
              }) => GeoSourcesCompanion.insert(
                id: id,
                url: url,
                sha256: sha256,
                bytes: bytes,
                upstreamSha256: upstreamSha256,
                upstreamBytes: upstreamBytes,
                etag: etag,
                lastModified: lastModified,
                fetchedAt: fetchedAt,
                heldAt: heldAt,
                nextTryAt: nextTryAt,
                refusedTooLarge: refusedTooLarge,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$GeoSourcesTable, GeoSource>(table),
                          $$GeoSourcesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({geoTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (geoTagsRefs) db.geoTags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (geoTagsRefs)
                    await $_getPrefetchedData<
                      GeoSource,
                      $GeoSourcesTable,
                      GeoTag
                    >(
                      currentTable: table,
                      referencedTable: $$GeoSourcesTableReferences
                          ._geoTagsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$GeoSourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).geoTagsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.sourceId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GeoSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GeoSourcesTable,
      GeoSource,
      $$GeoSourcesTableFilterComposer,
      $$GeoSourcesTableOrderingComposer,
      $$GeoSourcesTableAnnotationComposer,
      $$GeoSourcesTableCreateCompanionBuilder,
      $$GeoSourcesTableUpdateCompanionBuilder,
      (GeoSource, $$GeoSourcesTableReferences),
      GeoSource,
      PrefetchHooks Function({bool geoTagsRefs})
    >;
typedef $$GeoTagsTableCreateCompanionBuilder =
    GeoTagsCompanion Function({
      Value<int> id,
      required int sourceId,
      required GeoTagKind kind,
      required String tag,
      required int entries,
      required int bytes,
      Value<bool> held,
    });
typedef $$GeoTagsTableUpdateCompanionBuilder =
    GeoTagsCompanion Function({
      Value<int> id,
      Value<int> sourceId,
      Value<GeoTagKind> kind,
      Value<String> tag,
      Value<int> entries,
      Value<int> bytes,
      Value<bool> held,
    });

final class $$GeoTagsTableReferences
    extends BaseReferences<_$AppDatabase, $GeoTagsTable, GeoTag> {
  $$GeoTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GeoSourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.geoSources.createAlias('geo_tags__source_id__geo_sources__id');

  $$GeoSourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $$GeoSourcesTableTableManager(
      $_db,
      $_db.geoSources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GeoTagsTableFilterComposer
    extends Composer<_$AppDatabase, $GeoTagsTable> {
  $$GeoTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GeoTagKind, GeoTagKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entries => $composableBuilder(
    column: $table.entries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get held => $composableBuilder(
    column: $table.held,
    builder: (column) => ColumnFilters(column),
  );

  $$GeoSourcesTableFilterComposer get sourceId {
    final $$GeoSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.geoSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeoSourcesTableFilterComposer(
            $db: $db,
            $table: $db.geoSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeoTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $GeoTagsTable> {
  $$GeoTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entries => $composableBuilder(
    column: $table.entries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get held => $composableBuilder(
    column: $table.held,
    builder: (column) => ColumnOrderings(column),
  );

  $$GeoSourcesTableOrderingComposer get sourceId {
    final $$GeoSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.geoSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeoSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.geoSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeoTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GeoTagsTable> {
  $$GeoTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GeoTagKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<int> get entries =>
      $composableBuilder(column: $table.entries, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<bool> get held =>
      $composableBuilder(column: $table.held, builder: (column) => column);

  $$GeoSourcesTableAnnotationComposer get sourceId {
    final $$GeoSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.geoSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeoSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.geoSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeoTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GeoTagsTable,
          GeoTag,
          $$GeoTagsTableFilterComposer,
          $$GeoTagsTableOrderingComposer,
          $$GeoTagsTableAnnotationComposer,
          $$GeoTagsTableCreateCompanionBuilder,
          $$GeoTagsTableUpdateCompanionBuilder,
          (GeoTag, $$GeoTagsTableReferences),
          GeoTag,
          PrefetchHooks Function({bool sourceId})
        > {
  $$GeoTagsTableTableManager(_$AppDatabase db, $GeoTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$GeoTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$GeoTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$GeoTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<GeoTagKind> kind = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<int> entries = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<bool> held = const Value.absent(),
              }) => GeoTagsCompanion(
                id: id,
                sourceId: sourceId,
                kind: kind,
                tag: tag,
                entries: entries,
                bytes: bytes,
                held: held,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sourceId,
                required GeoTagKind kind,
                required String tag,
                required int entries,
                required int bytes,
                Value<bool> held = const Value.absent(),
              }) => GeoTagsCompanion.insert(
                id: id,
                sourceId: sourceId,
                kind: kind,
                tag: tag,
                entries: entries,
                bytes: bytes,
                held: held,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$GeoTagsTable, GeoTag>(table),
                          $$GeoTagsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (sourceId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceId,
                            referencedTable: $$GeoTagsTableReferences
                                ._sourceIdTable(db),
                            referencedColumn:
                                $$GeoTagsTableReferences._sourceIdTable(db).id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GeoTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GeoTagsTable,
      GeoTag,
      $$GeoTagsTableFilterComposer,
      $$GeoTagsTableOrderingComposer,
      $$GeoTagsTableAnnotationComposer,
      $$GeoTagsTableCreateCompanionBuilder,
      $$GeoTagsTableUpdateCompanionBuilder,
      (GeoTag, $$GeoTagsTableReferences),
      GeoTag,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$HotspotBlockedDevicesTableCreateCompanionBuilder =
    HotspotBlockedDevicesCompanion Function({
      required String mac,
      Value<String?> lastName,
      Value<int> rowid,
    });
typedef $$HotspotBlockedDevicesTableUpdateCompanionBuilder =
    HotspotBlockedDevicesCompanion Function({
      Value<String> mac,
      Value<String?> lastName,
      Value<int> rowid,
    });

class $$HotspotBlockedDevicesTableFilterComposer
    extends Composer<_$AppDatabase, $HotspotBlockedDevicesTable> {
  $$HotspotBlockedDevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mac => $composableBuilder(
    column: $table.mac,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HotspotBlockedDevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $HotspotBlockedDevicesTable> {
  $$HotspotBlockedDevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mac => $composableBuilder(
    column: $table.mac,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HotspotBlockedDevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotspotBlockedDevicesTable> {
  $$HotspotBlockedDevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mac =>
      $composableBuilder(column: $table.mac, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);
}

class $$HotspotBlockedDevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HotspotBlockedDevicesTable,
          HotspotBlockedDevice,
          $$HotspotBlockedDevicesTableFilterComposer,
          $$HotspotBlockedDevicesTableOrderingComposer,
          $$HotspotBlockedDevicesTableAnnotationComposer,
          $$HotspotBlockedDevicesTableCreateCompanionBuilder,
          $$HotspotBlockedDevicesTableUpdateCompanionBuilder,
          (
            HotspotBlockedDevice,
            BaseReferences<
              _$AppDatabase,
              $HotspotBlockedDevicesTable,
              HotspotBlockedDevice
            >,
          ),
          HotspotBlockedDevice,
          PrefetchHooks Function()
        > {
  $$HotspotBlockedDevicesTableTableManager(
    _$AppDatabase db,
    $HotspotBlockedDevicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$HotspotBlockedDevicesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$HotspotBlockedDevicesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$HotspotBlockedDevicesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> mac = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HotspotBlockedDevicesCompanion(
                mac: mac,
                lastName: lastName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mac,
                Value<String?> lastName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HotspotBlockedDevicesCompanion.insert(
                mac: mac,
                lastName: lastName,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<
                            $HotspotBlockedDevicesTable,
                            HotspotBlockedDevice
                          >(table),
                          BaseReferences<
                            _$AppDatabase,
                            $HotspotBlockedDevicesTable,
                            HotspotBlockedDevice
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HotspotBlockedDevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HotspotBlockedDevicesTable,
      HotspotBlockedDevice,
      $$HotspotBlockedDevicesTableFilterComposer,
      $$HotspotBlockedDevicesTableOrderingComposer,
      $$HotspotBlockedDevicesTableAnnotationComposer,
      $$HotspotBlockedDevicesTableCreateCompanionBuilder,
      $$HotspotBlockedDevicesTableUpdateCompanionBuilder,
      (
        HotspotBlockedDevice,
        BaseReferences<
          _$AppDatabase,
          $HotspotBlockedDevicesTable,
          HotspotBlockedDevice
        >,
      ),
      HotspotBlockedDevice,
      PrefetchHooks Function()
    >;
typedef $$NoticesTableCreateCompanionBuilder =
    NoticesCompanion Function({
      Value<int> id,
      required NoticeKind kind,
      Value<int?> providerId,
      Value<String?> body,
      Value<DateTime?> endsAt,
      Value<String?> version,
      Value<bool> security,
      Value<int?> statusCode,
      Value<RefusalReason?> refusalReason,
      required String dedupeKey,
      required DateTime arrivedAt,
      Value<DateTime?> withdrawnAt,
      Value<DateTime?> readAt,
      Value<DateTime?> dismissedAt,
      Value<DateTime?> pushedAt,
    });
typedef $$NoticesTableUpdateCompanionBuilder =
    NoticesCompanion Function({
      Value<int> id,
      Value<NoticeKind> kind,
      Value<int?> providerId,
      Value<String?> body,
      Value<DateTime?> endsAt,
      Value<String?> version,
      Value<bool> security,
      Value<int?> statusCode,
      Value<RefusalReason?> refusalReason,
      Value<String> dedupeKey,
      Value<DateTime> arrivedAt,
      Value<DateTime?> withdrawnAt,
      Value<DateTime?> readAt,
      Value<DateTime?> dismissedAt,
      Value<DateTime?> pushedAt,
    });

final class $$NoticesTableReferences
    extends BaseReferences<_$AppDatabase, $NoticesTable, Notice> {
  $$NoticesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('notices__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager? get providerId {
    final $_column = $_itemColumn<int>('provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoticesTableFilterComposer
    extends Composer<_$AppDatabase, $NoticesTable> {
  $$NoticesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NoticeKind, NoticeKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get security => $composableBuilder(
    column: $table.security,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RefusalReason?, RefusalReason, String>
  get refusalReason => $composableBuilder(
    column: $table.refusalReason,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arrivedAt => $composableBuilder(
    column: $table.arrivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pushedAt => $composableBuilder(
    column: $table.pushedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoticesTableOrderingComposer
    extends Composer<_$AppDatabase, $NoticesTable> {
  $$NoticesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get security => $composableBuilder(
    column: $table.security,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refusalReason => $composableBuilder(
    column: $table.refusalReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arrivedAt => $composableBuilder(
    column: $table.arrivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pushedAt => $composableBuilder(
    column: $table.pushedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoticesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoticesTable> {
  $$NoticesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<NoticeKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get security =>
      $composableBuilder(column: $table.security, builder: (column) => column);

  GeneratedColumn<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RefusalReason?, String> get refusalReason =>
      $composableBuilder(
        column: $table.refusalReason,
        builder: (column) => column,
      );

  GeneratedColumn<String> get dedupeKey =>
      $composableBuilder(column: $table.dedupeKey, builder: (column) => column);

  GeneratedColumn<DateTime> get arrivedAt =>
      $composableBuilder(column: $table.arrivedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pushedAt =>
      $composableBuilder(column: $table.pushedAt, builder: (column) => column);

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoticesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoticesTable,
          Notice,
          $$NoticesTableFilterComposer,
          $$NoticesTableOrderingComposer,
          $$NoticesTableAnnotationComposer,
          $$NoticesTableCreateCompanionBuilder,
          $$NoticesTableUpdateCompanionBuilder,
          (Notice, $$NoticesTableReferences),
          Notice,
          PrefetchHooks Function({bool providerId})
        > {
  $$NoticesTableTableManager(_$AppDatabase db, $NoticesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$NoticesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$NoticesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$NoticesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<NoticeKind> kind = const Value.absent(),
                Value<int?> providerId = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String?> version = const Value.absent(),
                Value<bool> security = const Value.absent(),
                Value<int?> statusCode = const Value.absent(),
                Value<RefusalReason?> refusalReason = const Value.absent(),
                Value<String> dedupeKey = const Value.absent(),
                Value<DateTime> arrivedAt = const Value.absent(),
                Value<DateTime?> withdrawnAt = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<DateTime?> dismissedAt = const Value.absent(),
                Value<DateTime?> pushedAt = const Value.absent(),
              }) => NoticesCompanion(
                id: id,
                kind: kind,
                providerId: providerId,
                body: body,
                endsAt: endsAt,
                version: version,
                security: security,
                statusCode: statusCode,
                refusalReason: refusalReason,
                dedupeKey: dedupeKey,
                arrivedAt: arrivedAt,
                withdrawnAt: withdrawnAt,
                readAt: readAt,
                dismissedAt: dismissedAt,
                pushedAt: pushedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required NoticeKind kind,
                Value<int?> providerId = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String?> version = const Value.absent(),
                Value<bool> security = const Value.absent(),
                Value<int?> statusCode = const Value.absent(),
                Value<RefusalReason?> refusalReason = const Value.absent(),
                required String dedupeKey,
                required DateTime arrivedAt,
                Value<DateTime?> withdrawnAt = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<DateTime?> dismissedAt = const Value.absent(),
                Value<DateTime?> pushedAt = const Value.absent(),
              }) => NoticesCompanion.insert(
                id: id,
                kind: kind,
                providerId: providerId,
                body: body,
                endsAt: endsAt,
                version: version,
                security: security,
                statusCode: statusCode,
                refusalReason: refusalReason,
                dedupeKey: dedupeKey,
                arrivedAt: arrivedAt,
                withdrawnAt: withdrawnAt,
                readAt: readAt,
                dismissedAt: dismissedAt,
                pushedAt: pushedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$NoticesTable, Notice>(table),
                          $$NoticesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({providerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (providerId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.providerId,
                            referencedTable: $$NoticesTableReferences
                                ._providerIdTable(db),
                            referencedColumn:
                                $$NoticesTableReferences
                                    ._providerIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NoticesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoticesTable,
      Notice,
      $$NoticesTableFilterComposer,
      $$NoticesTableOrderingComposer,
      $$NoticesTableAnnotationComposer,
      $$NoticesTableCreateCompanionBuilder,
      $$NoticesTableUpdateCompanionBuilder,
      (Notice, $$NoticesTableReferences),
      Notice,
      PrefetchHooks Function({bool providerId})
    >;
typedef $$AutomaticStartsTableCreateCompanionBuilder =
    AutomaticStartsCompanion Function({
      Value<int> id,
      required int at,
      required AutomaticStartTrigger trigger,
      required bool connected,
      Value<String?> reason,
    });
typedef $$AutomaticStartsTableUpdateCompanionBuilder =
    AutomaticStartsCompanion Function({
      Value<int> id,
      Value<int> at,
      Value<AutomaticStartTrigger> trigger,
      Value<bool> connected,
      Value<String?> reason,
    });

class $$AutomaticStartsTableFilterComposer
    extends Composer<_$AppDatabase, $AutomaticStartsTable> {
  $$AutomaticStartsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    AutomaticStartTrigger,
    AutomaticStartTrigger,
    String
  >
  get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get connected => $composableBuilder(
    column: $table.connected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AutomaticStartsTableOrderingComposer
    extends Composer<_$AppDatabase, $AutomaticStartsTable> {
  $$AutomaticStartsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get connected => $composableBuilder(
    column: $table.connected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AutomaticStartsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AutomaticStartsTable> {
  $$AutomaticStartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AutomaticStartTrigger, String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<bool> get connected =>
      $composableBuilder(column: $table.connected, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);
}

class $$AutomaticStartsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AutomaticStartsTable,
          AutomaticStartRow,
          $$AutomaticStartsTableFilterComposer,
          $$AutomaticStartsTableOrderingComposer,
          $$AutomaticStartsTableAnnotationComposer,
          $$AutomaticStartsTableCreateCompanionBuilder,
          $$AutomaticStartsTableUpdateCompanionBuilder,
          (
            AutomaticStartRow,
            BaseReferences<
              _$AppDatabase,
              $AutomaticStartsTable,
              AutomaticStartRow
            >,
          ),
          AutomaticStartRow,
          PrefetchHooks Function()
        > {
  $$AutomaticStartsTableTableManager(
    _$AppDatabase db,
    $AutomaticStartsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$AutomaticStartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AutomaticStartsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$AutomaticStartsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<AutomaticStartTrigger> trigger = const Value.absent(),
                Value<bool> connected = const Value.absent(),
                Value<String?> reason = const Value.absent(),
              }) => AutomaticStartsCompanion(
                id: id,
                at: at,
                trigger: trigger,
                connected: connected,
                reason: reason,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int at,
                required AutomaticStartTrigger trigger,
                required bool connected,
                Value<String?> reason = const Value.absent(),
              }) => AutomaticStartsCompanion.insert(
                id: id,
                at: at,
                trigger: trigger,
                connected: connected,
                reason: reason,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$AutomaticStartsTable, AutomaticStartRow>(
                            table,
                          ),
                          BaseReferences<
                            _$AppDatabase,
                            $AutomaticStartsTable,
                            AutomaticStartRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AutomaticStartsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AutomaticStartsTable,
      AutomaticStartRow,
      $$AutomaticStartsTableFilterComposer,
      $$AutomaticStartsTableOrderingComposer,
      $$AutomaticStartsTableAnnotationComposer,
      $$AutomaticStartsTableCreateCompanionBuilder,
      $$AutomaticStartsTableUpdateCompanionBuilder,
      (
        AutomaticStartRow,
        BaseReferences<_$AppDatabase, $AutomaticStartsTable, AutomaticStartRow>,
      ),
      AutomaticStartRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProvidersTableTableManager get providers =>
      $$ProvidersTableTableManager(_db, _db.providers);
  $$ServersTableTableManager get servers =>
      $$ServersTableTableManager(_db, _db.servers);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$RuleGroupsTableTableManager get ruleGroups =>
      $$RuleGroupsTableTableManager(_db, _db.ruleGroups);
  $$RuleGroupScopesTableTableManager get ruleGroupScopes =>
      $$RuleGroupScopesTableTableManager(_db, _db.ruleGroupScopes);
  $$RulesTableTableManager get rules =>
      $$RulesTableTableManager(_db, _db.rules);
  $$RuleTargetsTableTableManager get ruleTargets =>
      $$RuleTargetsTableTableManager(_db, _db.ruleTargets);
  $$RuleTargetHopsTableTableManager get ruleTargetHops =>
      $$RuleTargetHopsTableTableManager(_db, _db.ruleTargetHops);
  $$GeoSourcesTableTableManager get geoSources =>
      $$GeoSourcesTableTableManager(_db, _db.geoSources);
  $$GeoTagsTableTableManager get geoTags =>
      $$GeoTagsTableTableManager(_db, _db.geoTags);
  $$HotspotBlockedDevicesTableTableManager get hotspotBlockedDevices =>
      $$HotspotBlockedDevicesTableTableManager(_db, _db.hotspotBlockedDevices);
  $$NoticesTableTableManager get notices =>
      $$NoticesTableTableManager(_db, _db.notices);
  $$AutomaticStartsTableTableManager get automaticStarts =>
      $$AutomaticStartsTableTableManager(_db, _db.automaticStarts);
}
