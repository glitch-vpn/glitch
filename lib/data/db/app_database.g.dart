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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 128,
    ),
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
  static const VerificationMeta _balancerStrategyMeta = const VerificationMeta(
    'balancerStrategy',
  );
  @override
  late final GeneratedColumn<String> balancerStrategy = GeneratedColumn<String>(
    'balancer_strategy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    balancerStrategy,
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
    if (data.containsKey('balancer_strategy')) {
      context.handle(
        _balancerStrategyMeta,
        balancerStrategy.isAcceptableOrUnknown(
          data['balancer_strategy']!,
          _balancerStrategyMeta,
        ),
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
      balancerStrategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}balancer_strategy'],
      ),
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
  final String? balancerStrategy;
  const ConfigProvider({
    required this.id,
    required this.name,
    required this.kind,
    required this.pinned,
    required this.sortIndex,
    this.updatedAt,
    required this.deletable,
    this.balancerStrategy,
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
    if (!nullToAbsent || balancerStrategy != null) {
      map['balancer_strategy'] = Variable<String>(balancerStrategy);
    }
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
      balancerStrategy:
          balancerStrategy == null && nullToAbsent
              ? const Value.absent()
              : Value(balancerStrategy),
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
      balancerStrategy: serializer.fromJson<String?>(json['balancerStrategy']),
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
      'balancerStrategy': serializer.toJson<String?>(balancerStrategy),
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
    Value<String?> balancerStrategy = const Value.absent(),
  }) => ConfigProvider(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    pinned: pinned ?? this.pinned,
    sortIndex: sortIndex ?? this.sortIndex,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    deletable: deletable ?? this.deletable,
    balancerStrategy:
        balancerStrategy.present
            ? balancerStrategy.value
            : this.balancerStrategy,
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
      balancerStrategy:
          data.balancerStrategy.present
              ? data.balancerStrategy.value
              : this.balancerStrategy,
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
          ..write('balancerStrategy: $balancerStrategy')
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
    balancerStrategy,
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
          other.balancerStrategy == this.balancerStrategy);
}

class ProvidersCompanion extends UpdateCompanion<ConfigProvider> {
  final Value<int> id;
  final Value<String> name;
  final Value<ProviderKind> kind;
  final Value<bool> pinned;
  final Value<int> sortIndex;
  final Value<DateTime?> updatedAt;
  final Value<bool> deletable;
  final Value<String?> balancerStrategy;
  const ProvidersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.pinned = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletable = const Value.absent(),
    this.balancerStrategy = const Value.absent(),
  });
  ProvidersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required ProviderKind kind,
    this.pinned = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletable = const Value.absent(),
    this.balancerStrategy = const Value.absent(),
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
    Expression<String>? balancerStrategy,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (pinned != null) 'pinned': pinned,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletable != null) 'deletable': deletable,
      if (balancerStrategy != null) 'balancer_strategy': balancerStrategy,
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
    Value<String?>? balancerStrategy,
  }) {
    return ProvidersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      pinned: pinned ?? this.pinned,
      sortIndex: sortIndex ?? this.sortIndex,
      updatedAt: updatedAt ?? this.updatedAt,
      deletable: deletable ?? this.deletable,
      balancerStrategy: balancerStrategy ?? this.balancerStrategy,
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
    if (balancerStrategy.present) {
      map['balancer_strategy'] = Variable<String>(balancerStrategy.value);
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
          ..write('balancerStrategy: $balancerStrategy')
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
          ..write('alive: $alive')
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
          other.alive == this.alive);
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
          ..write('alive: $alive')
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    lightPalette,
    interfaceScale,
    localeCode,
    engineMode,
    selectedServerId,
    selectedBalancerProviderId,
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
      localeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale_code'],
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
  static JsonTypeConverter2<EngineMode, String, String> $converterengineMode =
      const EnumNameConverter<EngineMode>(EngineMode.values);
}

class Settings extends DataClass implements Insertable<Settings> {
  final int id;
  final AppThemeMode themeMode;
  final LightPalette lightPalette;
  final double interfaceScale;
  final String? localeCode;
  final EngineMode engineMode;
  final int? selectedServerId;
  final int? selectedBalancerProviderId;
  const Settings({
    required this.id,
    required this.themeMode,
    required this.lightPalette,
    required this.interfaceScale,
    this.localeCode,
    required this.engineMode,
    this.selectedServerId,
    this.selectedBalancerProviderId,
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
    if (!nullToAbsent || localeCode != null) {
      map['locale_code'] = Variable<String>(localeCode);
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
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      lightPalette: Value(lightPalette),
      interfaceScale: Value(interfaceScale),
      localeCode:
          localeCode == null && nullToAbsent
              ? const Value.absent()
              : Value(localeCode),
      engineMode: Value(engineMode),
      selectedServerId:
          selectedServerId == null && nullToAbsent
              ? const Value.absent()
              : Value(selectedServerId),
      selectedBalancerProviderId:
          selectedBalancerProviderId == null && nullToAbsent
              ? const Value.absent()
              : Value(selectedBalancerProviderId),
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
      localeCode: serializer.fromJson<String?>(json['localeCode']),
      engineMode: $AppSettingsTable.$converterengineMode.fromJson(
        serializer.fromJson<String>(json['engineMode']),
      ),
      selectedServerId: serializer.fromJson<int?>(json['selectedServerId']),
      selectedBalancerProviderId: serializer.fromJson<int?>(
        json['selectedBalancerProviderId'],
      ),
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
      'localeCode': serializer.toJson<String?>(localeCode),
      'engineMode': serializer.toJson<String>(
        $AppSettingsTable.$converterengineMode.toJson(engineMode),
      ),
      'selectedServerId': serializer.toJson<int?>(selectedServerId),
      'selectedBalancerProviderId': serializer.toJson<int?>(
        selectedBalancerProviderId,
      ),
    };
  }

  Settings copyWith({
    int? id,
    AppThemeMode? themeMode,
    LightPalette? lightPalette,
    double? interfaceScale,
    Value<String?> localeCode = const Value.absent(),
    EngineMode? engineMode,
    Value<int?> selectedServerId = const Value.absent(),
    Value<int?> selectedBalancerProviderId = const Value.absent(),
  }) => Settings(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    lightPalette: lightPalette ?? this.lightPalette,
    interfaceScale: interfaceScale ?? this.interfaceScale,
    localeCode: localeCode.present ? localeCode.value : this.localeCode,
    engineMode: engineMode ?? this.engineMode,
    selectedServerId:
        selectedServerId.present
            ? selectedServerId.value
            : this.selectedServerId,
    selectedBalancerProviderId:
        selectedBalancerProviderId.present
            ? selectedBalancerProviderId.value
            : this.selectedBalancerProviderId,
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
      localeCode:
          data.localeCode.present ? data.localeCode.value : this.localeCode,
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
    );
  }

  @override
  String toString() {
    return (StringBuffer('Settings(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('lightPalette: $lightPalette, ')
          ..write('interfaceScale: $interfaceScale, ')
          ..write('localeCode: $localeCode, ')
          ..write('engineMode: $engineMode, ')
          ..write('selectedServerId: $selectedServerId, ')
          ..write('selectedBalancerProviderId: $selectedBalancerProviderId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    themeMode,
    lightPalette,
    interfaceScale,
    localeCode,
    engineMode,
    selectedServerId,
    selectedBalancerProviderId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Settings &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.lightPalette == this.lightPalette &&
          other.interfaceScale == this.interfaceScale &&
          other.localeCode == this.localeCode &&
          other.engineMode == this.engineMode &&
          other.selectedServerId == this.selectedServerId &&
          other.selectedBalancerProviderId == this.selectedBalancerProviderId);
}

class AppSettingsCompanion extends UpdateCompanion<Settings> {
  final Value<int> id;
  final Value<AppThemeMode> themeMode;
  final Value<LightPalette> lightPalette;
  final Value<double> interfaceScale;
  final Value<String?> localeCode;
  final Value<EngineMode> engineMode;
  final Value<int?> selectedServerId;
  final Value<int?> selectedBalancerProviderId;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lightPalette = const Value.absent(),
    this.interfaceScale = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.engineMode = const Value.absent(),
    this.selectedServerId = const Value.absent(),
    this.selectedBalancerProviderId = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lightPalette = const Value.absent(),
    this.interfaceScale = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.engineMode = const Value.absent(),
    this.selectedServerId = const Value.absent(),
    this.selectedBalancerProviderId = const Value.absent(),
  });
  static Insertable<Settings> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<String>? lightPalette,
    Expression<double>? interfaceScale,
    Expression<String>? localeCode,
    Expression<String>? engineMode,
    Expression<int>? selectedServerId,
    Expression<int>? selectedBalancerProviderId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (lightPalette != null) 'light_palette': lightPalette,
      if (interfaceScale != null) 'interface_scale': interfaceScale,
      if (localeCode != null) 'locale_code': localeCode,
      if (engineMode != null) 'engine_mode': engineMode,
      if (selectedServerId != null) 'selected_server_id': selectedServerId,
      if (selectedBalancerProviderId != null)
        'selected_balancer_provider_id': selectedBalancerProviderId,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<AppThemeMode>? themeMode,
    Value<LightPalette>? lightPalette,
    Value<double>? interfaceScale,
    Value<String?>? localeCode,
    Value<EngineMode>? engineMode,
    Value<int?>? selectedServerId,
    Value<int?>? selectedBalancerProviderId,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      lightPalette: lightPalette ?? this.lightPalette,
      interfaceScale: interfaceScale ?? this.interfaceScale,
      localeCode: localeCode ?? this.localeCode,
      engineMode: engineMode ?? this.engineMode,
      selectedServerId: selectedServerId ?? this.selectedServerId,
      selectedBalancerProviderId:
          selectedBalancerProviderId ?? this.selectedBalancerProviderId,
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
    if (localeCode.present) {
      map['locale_code'] = Variable<String>(localeCode.value);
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('lightPalette: $lightPalette, ')
          ..write('interfaceScale: $interfaceScale, ')
          ..write('localeCode: $localeCode, ')
          ..write('engineMode: $engineMode, ')
          ..write('selectedServerId: $selectedServerId, ')
          ..write('selectedBalancerProviderId: $selectedBalancerProviderId')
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
  late final Index serversProviderLink = Index(
    'servers_provider_link',
    'CREATE UNIQUE INDEX servers_provider_link ON servers (provider_id, raw_link)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    providers,
    servers,
    appSettings,
    serversProviderLink,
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
      Value<String?> balancerStrategy,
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
      Value<String?> balancerStrategy,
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

  ColumnFilters<String> get balancerStrategy => $composableBuilder(
    column: $table.balancerStrategy,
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

  ColumnOrderings<String> get balancerStrategy => $composableBuilder(
    column: $table.balancerStrategy,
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

  GeneratedColumn<String> get balancerStrategy => $composableBuilder(
    column: $table.balancerStrategy,
    builder: (column) => column,
  );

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
          PrefetchHooks Function({bool serversRefs, bool appSettingsRefs})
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
                Value<String?> balancerStrategy = const Value.absent(),
              }) => ProvidersCompanion(
                id: id,
                name: name,
                kind: kind,
                pinned: pinned,
                sortIndex: sortIndex,
                updatedAt: updatedAt,
                deletable: deletable,
                balancerStrategy: balancerStrategy,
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
                Value<String?> balancerStrategy = const Value.absent(),
              }) => ProvidersCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                pinned: pinned,
                sortIndex: sortIndex,
                updatedAt: updatedAt,
                deletable: deletable,
                balancerStrategy: balancerStrategy,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ProvidersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            serversRefs = false,
            appSettingsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (serversRefs) db.servers,
                if (appSettingsRefs) db.appSettings,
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
      PrefetchHooks Function({bool serversRefs, bool appSettingsRefs})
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
          PrefetchHooks Function({bool providerId, bool appSettingsRefs})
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
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ServersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            providerId = false,
            appSettingsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (appSettingsRefs) db.appSettings],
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
      PrefetchHooks Function({bool providerId, bool appSettingsRefs})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<AppThemeMode> themeMode,
      Value<LightPalette> lightPalette,
      Value<double> interfaceScale,
      Value<String?> localeCode,
      Value<EngineMode> engineMode,
      Value<int?> selectedServerId,
      Value<int?> selectedBalancerProviderId,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<AppThemeMode> themeMode,
      Value<LightPalette> lightPalette,
      Value<double> interfaceScale,
      Value<String?> localeCode,
      Value<EngineMode> engineMode,
      Value<int?> selectedServerId,
      Value<int?> selectedBalancerProviderId,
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

  ColumnFilters<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EngineMode, EngineMode, String>
  get engineMode => $composableBuilder(
    column: $table.engineMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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

  ColumnOrderings<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineMode => $composableBuilder(
    column: $table.engineMode,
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

  GeneratedColumn<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EngineMode, String> get engineMode =>
      $composableBuilder(
        column: $table.engineMode,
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
                Value<String?> localeCode = const Value.absent(),
                Value<EngineMode> engineMode = const Value.absent(),
                Value<int?> selectedServerId = const Value.absent(),
                Value<int?> selectedBalancerProviderId = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                themeMode: themeMode,
                lightPalette: lightPalette,
                interfaceScale: interfaceScale,
                localeCode: localeCode,
                engineMode: engineMode,
                selectedServerId: selectedServerId,
                selectedBalancerProviderId: selectedBalancerProviderId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<AppThemeMode> themeMode = const Value.absent(),
                Value<LightPalette> lightPalette = const Value.absent(),
                Value<double> interfaceScale = const Value.absent(),
                Value<String?> localeCode = const Value.absent(),
                Value<EngineMode> engineMode = const Value.absent(),
                Value<int?> selectedServerId = const Value.absent(),
                Value<int?> selectedBalancerProviderId = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                themeMode: themeMode,
                lightPalette: lightPalette,
                interfaceScale: interfaceScale,
                localeCode: localeCode,
                engineMode: engineMode,
                selectedServerId: selectedServerId,
                selectedBalancerProviderId: selectedBalancerProviderId,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$AppSettingsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            selectedServerId = false,
            selectedBalancerProviderId = false,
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
      })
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
}
