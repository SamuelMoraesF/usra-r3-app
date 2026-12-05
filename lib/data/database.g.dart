// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $LogEntriesTable extends LogEntries
    with TableInfo<$LogEntriesTable, LogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogEntriesTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($LogEntriesTable.$convertercreatedAt);
  static const VerificationMeta _callsignMeta = const VerificationMeta(
    'callsign',
  );
  @override
  late final GeneratedColumn<String> callsign = GeneratedColumn<String>(
    'callsign',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viaMeta = const VerificationMeta('via');
  @override
  late final GeneratedColumn<String> via = GeneratedColumn<String>(
    'via',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('repeater'),
  );
  static const VerificationMeta _frequencyMhzMeta = const VerificationMeta(
    'frequencyMhz',
  );
  @override
  late final GeneratedColumn<double> frequencyMhz = GeneratedColumn<double>(
    'frequency_mhz',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeaterCallsignMeta = const VerificationMeta(
    'repeaterCallsign',
  );
  @override
  late final GeneratedColumn<String> repeaterCallsign = GeneratedColumn<String>(
    'repeater_callsign',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeaterTxMhzMeta = const VerificationMeta(
    'repeaterTxMhz',
  );
  @override
  late final GeneratedColumn<double> repeaterTxMhz = GeneratedColumn<double>(
    'repeater_tx_mhz',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeaterGridMeta = const VerificationMeta(
    'repeaterGrid',
  );
  @override
  late final GeneratedColumn<String> repeaterGrid = GeneratedColumn<String>(
    'repeater_grid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<String> energy = GeneratedColumn<String>(
    'energy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('B'),
  );
  static const VerificationMeta _operatorNameMeta = const VerificationMeta(
    'operatorName',
  );
  @override
  late final GeneratedColumn<String> operatorName = GeneratedColumn<String>(
    'operator_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operatorGridMeta = const VerificationMeta(
    'operatorGrid',
  );
  @override
  late final GeneratedColumn<String> operatorGrid = GeneratedColumn<String>(
    'operator_grid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _powerWattsMeta = const VerificationMeta(
    'powerWatts',
  );
  @override
  late final GeneratedColumn<double> powerWatts = GeneratedColumn<double>(
    'power_watts',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stationTypeMeta = const VerificationMeta(
    'stationType',
  );
  @override
  late final GeneratedColumn<String> stationType = GeneratedColumn<String>(
    'station_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trafficMeta = const VerificationMeta(
    'traffic',
  );
  @override
  late final GeneratedColumn<String> traffic = GeneratedColumn<String>(
    'traffic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trafficMessageMeta = const VerificationMeta(
    'trafficMessage',
  );
  @override
  late final GeneratedColumn<String> trafficMessage = GeneratedColumn<String>(
    'traffic_message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> networkStartedAt =
      GeneratedColumn<int>(
        'network_started_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($LogEntriesTable.$converternetworkStartedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> networkEndedAt =
      GeneratedColumn<int>(
        'network_ended_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($LogEntriesTable.$converternetworkEndedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    callsign,
    via,
    frequency,
    frequencyMhz,
    repeaterCallsign,
    repeaterTxMhz,
    repeaterGrid,
    energy,
    operatorName,
    location,
    operatorGrid,
    powerWatts,
    stationType,
    traffic,
    trafficMessage,
    networkStartedAt,
    networkEndedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('callsign')) {
      context.handle(
        _callsignMeta,
        callsign.isAcceptableOrUnknown(data['callsign']!, _callsignMeta),
      );
    } else if (isInserting) {
      context.missing(_callsignMeta);
    }
    if (data.containsKey('via')) {
      context.handle(
        _viaMeta,
        via.isAcceptableOrUnknown(data['via']!, _viaMeta),
      );
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    }
    if (data.containsKey('frequency_mhz')) {
      context.handle(
        _frequencyMhzMeta,
        frequencyMhz.isAcceptableOrUnknown(
          data['frequency_mhz']!,
          _frequencyMhzMeta,
        ),
      );
    }
    if (data.containsKey('repeater_callsign')) {
      context.handle(
        _repeaterCallsignMeta,
        repeaterCallsign.isAcceptableOrUnknown(
          data['repeater_callsign']!,
          _repeaterCallsignMeta,
        ),
      );
    }
    if (data.containsKey('repeater_tx_mhz')) {
      context.handle(
        _repeaterTxMhzMeta,
        repeaterTxMhz.isAcceptableOrUnknown(
          data['repeater_tx_mhz']!,
          _repeaterTxMhzMeta,
        ),
      );
    }
    if (data.containsKey('repeater_grid')) {
      context.handle(
        _repeaterGridMeta,
        repeaterGrid.isAcceptableOrUnknown(
          data['repeater_grid']!,
          _repeaterGridMeta,
        ),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    if (data.containsKey('operator_name')) {
      context.handle(
        _operatorNameMeta,
        operatorName.isAcceptableOrUnknown(
          data['operator_name']!,
          _operatorNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operatorNameMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('operator_grid')) {
      context.handle(
        _operatorGridMeta,
        operatorGrid.isAcceptableOrUnknown(
          data['operator_grid']!,
          _operatorGridMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operatorGridMeta);
    }
    if (data.containsKey('power_watts')) {
      context.handle(
        _powerWattsMeta,
        powerWatts.isAcceptableOrUnknown(data['power_watts']!, _powerWattsMeta),
      );
    } else if (isInserting) {
      context.missing(_powerWattsMeta);
    }
    if (data.containsKey('station_type')) {
      context.handle(
        _stationTypeMeta,
        stationType.isAcceptableOrUnknown(
          data['station_type']!,
          _stationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stationTypeMeta);
    }
    if (data.containsKey('traffic')) {
      context.handle(
        _trafficMeta,
        traffic.isAcceptableOrUnknown(data['traffic']!, _trafficMeta),
      );
    } else if (isInserting) {
      context.missing(_trafficMeta);
    }
    if (data.containsKey('traffic_message')) {
      context.handle(
        _trafficMessageMeta,
        trafficMessage.isAcceptableOrUnknown(
          data['traffic_message']!,
          _trafficMessageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $LogEntriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at_utc'],
        )!,
      ),
      callsign: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}callsign'],
      )!,
      via: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}via'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      frequencyMhz: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}frequency_mhz'],
      ),
      repeaterCallsign: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeater_callsign'],
      ),
      repeaterTxMhz: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}repeater_tx_mhz'],
      ),
      repeaterGrid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeater_grid'],
      ),
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}energy'],
      )!,
      operatorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operator_name'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      operatorGrid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operator_grid'],
      )!,
      powerWatts: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}power_watts'],
      )!,
      stationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_type'],
      )!,
      traffic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traffic'],
      )!,
      trafficMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traffic_message'],
      )!,
      networkStartedAt: $LogEntriesTable.$converternetworkStartedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}network_started_at_utc'],
        ),
      ),
      networkEndedAt: $LogEntriesTable.$converternetworkEndedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}network_ended_at_utc'],
        ),
      ),
    );
  }

  @override
  $LogEntriesTable createAlias(String alias) {
    return $LogEntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime, int> $converternetworkStartedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, int?> $converternetworkStartedAtn =
      NullAwareTypeConverter.wrap($converternetworkStartedAt);
  static TypeConverter<DateTime, int> $converternetworkEndedAt =
      const UtcDateTimeConverter();
  static TypeConverter<DateTime?, int?> $converternetworkEndedAtn =
      NullAwareTypeConverter.wrap($converternetworkEndedAt);
}

class LogEntry extends DataClass implements Insertable<LogEntry> {
  final int id;
  final DateTime createdAt;
  final String callsign;
  final String via;
  final String frequency;
  final double? frequencyMhz;
  final String? repeaterCallsign;
  final double? repeaterTxMhz;
  final String? repeaterGrid;
  final String energy;
  final String operatorName;
  final String location;
  final String operatorGrid;
  final double powerWatts;
  final String stationType;
  final String traffic;
  final String trafficMessage;
  final DateTime? networkStartedAt;
  final DateTime? networkEndedAt;
  const LogEntry({
    required this.id,
    required this.createdAt,
    required this.callsign,
    required this.via,
    required this.frequency,
    this.frequencyMhz,
    this.repeaterCallsign,
    this.repeaterTxMhz,
    this.repeaterGrid,
    required this.energy,
    required this.operatorName,
    required this.location,
    required this.operatorGrid,
    required this.powerWatts,
    required this.stationType,
    required this.traffic,
    required this.trafficMessage,
    this.networkStartedAt,
    this.networkEndedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['created_at_utc'] = Variable<int>(
        $LogEntriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    map['callsign'] = Variable<String>(callsign);
    map['via'] = Variable<String>(via);
    map['frequency'] = Variable<String>(frequency);
    if (!nullToAbsent || frequencyMhz != null) {
      map['frequency_mhz'] = Variable<double>(frequencyMhz);
    }
    if (!nullToAbsent || repeaterCallsign != null) {
      map['repeater_callsign'] = Variable<String>(repeaterCallsign);
    }
    if (!nullToAbsent || repeaterTxMhz != null) {
      map['repeater_tx_mhz'] = Variable<double>(repeaterTxMhz);
    }
    if (!nullToAbsent || repeaterGrid != null) {
      map['repeater_grid'] = Variable<String>(repeaterGrid);
    }
    map['energy'] = Variable<String>(energy);
    map['operator_name'] = Variable<String>(operatorName);
    map['location'] = Variable<String>(location);
    map['operator_grid'] = Variable<String>(operatorGrid);
    map['power_watts'] = Variable<double>(powerWatts);
    map['station_type'] = Variable<String>(stationType);
    map['traffic'] = Variable<String>(traffic);
    map['traffic_message'] = Variable<String>(trafficMessage);
    if (!nullToAbsent || networkStartedAt != null) {
      map['network_started_at_utc'] = Variable<int>(
        $LogEntriesTable.$converternetworkStartedAtn.toSql(networkStartedAt),
      );
    }
    if (!nullToAbsent || networkEndedAt != null) {
      map['network_ended_at_utc'] = Variable<int>(
        $LogEntriesTable.$converternetworkEndedAtn.toSql(networkEndedAt),
      );
    }
    return map;
  }

  LogEntriesCompanion toCompanion(bool nullToAbsent) {
    return LogEntriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      callsign: Value(callsign),
      via: Value(via),
      frequency: Value(frequency),
      frequencyMhz: frequencyMhz == null && nullToAbsent
          ? const Value.absent()
          : Value(frequencyMhz),
      repeaterCallsign: repeaterCallsign == null && nullToAbsent
          ? const Value.absent()
          : Value(repeaterCallsign),
      repeaterTxMhz: repeaterTxMhz == null && nullToAbsent
          ? const Value.absent()
          : Value(repeaterTxMhz),
      repeaterGrid: repeaterGrid == null && nullToAbsent
          ? const Value.absent()
          : Value(repeaterGrid),
      energy: Value(energy),
      operatorName: Value(operatorName),
      location: Value(location),
      operatorGrid: Value(operatorGrid),
      powerWatts: Value(powerWatts),
      stationType: Value(stationType),
      traffic: Value(traffic),
      trafficMessage: Value(trafficMessage),
      networkStartedAt: networkStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(networkStartedAt),
      networkEndedAt: networkEndedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(networkEndedAt),
    );
  }

  factory LogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogEntry(
      id: serializer.fromJson<int>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      callsign: serializer.fromJson<String>(json['callsign']),
      via: serializer.fromJson<String>(json['via']),
      frequency: serializer.fromJson<String>(json['frequency']),
      frequencyMhz: serializer.fromJson<double?>(json['frequencyMhz']),
      repeaterCallsign: serializer.fromJson<String?>(json['repeaterCallsign']),
      repeaterTxMhz: serializer.fromJson<double?>(json['repeaterTxMhz']),
      repeaterGrid: serializer.fromJson<String?>(json['repeaterGrid']),
      energy: serializer.fromJson<String>(json['energy']),
      operatorName: serializer.fromJson<String>(json['operatorName']),
      location: serializer.fromJson<String>(json['location']),
      operatorGrid: serializer.fromJson<String>(json['operatorGrid']),
      powerWatts: serializer.fromJson<double>(json['powerWatts']),
      stationType: serializer.fromJson<String>(json['stationType']),
      traffic: serializer.fromJson<String>(json['traffic']),
      trafficMessage: serializer.fromJson<String>(json['trafficMessage']),
      networkStartedAt: serializer.fromJson<DateTime?>(
        json['networkStartedAt'],
      ),
      networkEndedAt: serializer.fromJson<DateTime?>(json['networkEndedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'callsign': serializer.toJson<String>(callsign),
      'via': serializer.toJson<String>(via),
      'frequency': serializer.toJson<String>(frequency),
      'frequencyMhz': serializer.toJson<double?>(frequencyMhz),
      'repeaterCallsign': serializer.toJson<String?>(repeaterCallsign),
      'repeaterTxMhz': serializer.toJson<double?>(repeaterTxMhz),
      'repeaterGrid': serializer.toJson<String?>(repeaterGrid),
      'energy': serializer.toJson<String>(energy),
      'operatorName': serializer.toJson<String>(operatorName),
      'location': serializer.toJson<String>(location),
      'operatorGrid': serializer.toJson<String>(operatorGrid),
      'powerWatts': serializer.toJson<double>(powerWatts),
      'stationType': serializer.toJson<String>(stationType),
      'traffic': serializer.toJson<String>(traffic),
      'trafficMessage': serializer.toJson<String>(trafficMessage),
      'networkStartedAt': serializer.toJson<DateTime?>(networkStartedAt),
      'networkEndedAt': serializer.toJson<DateTime?>(networkEndedAt),
    };
  }

  LogEntry copyWith({
    int? id,
    DateTime? createdAt,
    String? callsign,
    String? via,
    String? frequency,
    Value<double?> frequencyMhz = const Value.absent(),
    Value<String?> repeaterCallsign = const Value.absent(),
    Value<double?> repeaterTxMhz = const Value.absent(),
    Value<String?> repeaterGrid = const Value.absent(),
    String? energy,
    String? operatorName,
    String? location,
    String? operatorGrid,
    double? powerWatts,
    String? stationType,
    String? traffic,
    String? trafficMessage,
    Value<DateTime?> networkStartedAt = const Value.absent(),
    Value<DateTime?> networkEndedAt = const Value.absent(),
  }) => LogEntry(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    callsign: callsign ?? this.callsign,
    via: via ?? this.via,
    frequency: frequency ?? this.frequency,
    frequencyMhz: frequencyMhz.present ? frequencyMhz.value : this.frequencyMhz,
    repeaterCallsign: repeaterCallsign.present
        ? repeaterCallsign.value
        : this.repeaterCallsign,
    repeaterTxMhz: repeaterTxMhz.present
        ? repeaterTxMhz.value
        : this.repeaterTxMhz,
    repeaterGrid: repeaterGrid.present ? repeaterGrid.value : this.repeaterGrid,
    energy: energy ?? this.energy,
    operatorName: operatorName ?? this.operatorName,
    location: location ?? this.location,
    operatorGrid: operatorGrid ?? this.operatorGrid,
    powerWatts: powerWatts ?? this.powerWatts,
    stationType: stationType ?? this.stationType,
    traffic: traffic ?? this.traffic,
    trafficMessage: trafficMessage ?? this.trafficMessage,
    networkStartedAt: networkStartedAt.present
        ? networkStartedAt.value
        : this.networkStartedAt,
    networkEndedAt: networkEndedAt.present
        ? networkEndedAt.value
        : this.networkEndedAt,
  );
  LogEntry copyWithCompanion(LogEntriesCompanion data) {
    return LogEntry(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      callsign: data.callsign.present ? data.callsign.value : this.callsign,
      via: data.via.present ? data.via.value : this.via,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      frequencyMhz: data.frequencyMhz.present
          ? data.frequencyMhz.value
          : this.frequencyMhz,
      repeaterCallsign: data.repeaterCallsign.present
          ? data.repeaterCallsign.value
          : this.repeaterCallsign,
      repeaterTxMhz: data.repeaterTxMhz.present
          ? data.repeaterTxMhz.value
          : this.repeaterTxMhz,
      repeaterGrid: data.repeaterGrid.present
          ? data.repeaterGrid.value
          : this.repeaterGrid,
      energy: data.energy.present ? data.energy.value : this.energy,
      operatorName: data.operatorName.present
          ? data.operatorName.value
          : this.operatorName,
      location: data.location.present ? data.location.value : this.location,
      operatorGrid: data.operatorGrid.present
          ? data.operatorGrid.value
          : this.operatorGrid,
      powerWatts: data.powerWatts.present
          ? data.powerWatts.value
          : this.powerWatts,
      stationType: data.stationType.present
          ? data.stationType.value
          : this.stationType,
      traffic: data.traffic.present ? data.traffic.value : this.traffic,
      trafficMessage: data.trafficMessage.present
          ? data.trafficMessage.value
          : this.trafficMessage,
      networkStartedAt: data.networkStartedAt.present
          ? data.networkStartedAt.value
          : this.networkStartedAt,
      networkEndedAt: data.networkEndedAt.present
          ? data.networkEndedAt.value
          : this.networkEndedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogEntry(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('callsign: $callsign, ')
          ..write('via: $via, ')
          ..write('frequency: $frequency, ')
          ..write('frequencyMhz: $frequencyMhz, ')
          ..write('repeaterCallsign: $repeaterCallsign, ')
          ..write('repeaterTxMhz: $repeaterTxMhz, ')
          ..write('repeaterGrid: $repeaterGrid, ')
          ..write('energy: $energy, ')
          ..write('operatorName: $operatorName, ')
          ..write('location: $location, ')
          ..write('operatorGrid: $operatorGrid, ')
          ..write('powerWatts: $powerWatts, ')
          ..write('stationType: $stationType, ')
          ..write('traffic: $traffic, ')
          ..write('trafficMessage: $trafficMessage, ')
          ..write('networkStartedAt: $networkStartedAt, ')
          ..write('networkEndedAt: $networkEndedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    callsign,
    via,
    frequency,
    frequencyMhz,
    repeaterCallsign,
    repeaterTxMhz,
    repeaterGrid,
    energy,
    operatorName,
    location,
    operatorGrid,
    powerWatts,
    stationType,
    traffic,
    trafficMessage,
    networkStartedAt,
    networkEndedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogEntry &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.callsign == this.callsign &&
          other.via == this.via &&
          other.frequency == this.frequency &&
          other.frequencyMhz == this.frequencyMhz &&
          other.repeaterCallsign == this.repeaterCallsign &&
          other.repeaterTxMhz == this.repeaterTxMhz &&
          other.repeaterGrid == this.repeaterGrid &&
          other.energy == this.energy &&
          other.operatorName == this.operatorName &&
          other.location == this.location &&
          other.operatorGrid == this.operatorGrid &&
          other.powerWatts == this.powerWatts &&
          other.stationType == this.stationType &&
          other.traffic == this.traffic &&
          other.trafficMessage == this.trafficMessage &&
          other.networkStartedAt == this.networkStartedAt &&
          other.networkEndedAt == this.networkEndedAt);
}

class LogEntriesCompanion extends UpdateCompanion<LogEntry> {
  final Value<int> id;
  final Value<DateTime> createdAt;
  final Value<String> callsign;
  final Value<String> via;
  final Value<String> frequency;
  final Value<double?> frequencyMhz;
  final Value<String?> repeaterCallsign;
  final Value<double?> repeaterTxMhz;
  final Value<String?> repeaterGrid;
  final Value<String> energy;
  final Value<String> operatorName;
  final Value<String> location;
  final Value<String> operatorGrid;
  final Value<double> powerWatts;
  final Value<String> stationType;
  final Value<String> traffic;
  final Value<String> trafficMessage;
  final Value<DateTime?> networkStartedAt;
  final Value<DateTime?> networkEndedAt;
  const LogEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.callsign = const Value.absent(),
    this.via = const Value.absent(),
    this.frequency = const Value.absent(),
    this.frequencyMhz = const Value.absent(),
    this.repeaterCallsign = const Value.absent(),
    this.repeaterTxMhz = const Value.absent(),
    this.repeaterGrid = const Value.absent(),
    this.energy = const Value.absent(),
    this.operatorName = const Value.absent(),
    this.location = const Value.absent(),
    this.operatorGrid = const Value.absent(),
    this.powerWatts = const Value.absent(),
    this.stationType = const Value.absent(),
    this.traffic = const Value.absent(),
    this.trafficMessage = const Value.absent(),
    this.networkStartedAt = const Value.absent(),
    this.networkEndedAt = const Value.absent(),
  });
  LogEntriesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime createdAt,
    required String callsign,
    this.via = const Value.absent(),
    this.frequency = const Value.absent(),
    this.frequencyMhz = const Value.absent(),
    this.repeaterCallsign = const Value.absent(),
    this.repeaterTxMhz = const Value.absent(),
    this.repeaterGrid = const Value.absent(),
    this.energy = const Value.absent(),
    required String operatorName,
    required String location,
    required String operatorGrid,
    required double powerWatts,
    required String stationType,
    required String traffic,
    this.trafficMessage = const Value.absent(),
    this.networkStartedAt = const Value.absent(),
    this.networkEndedAt = const Value.absent(),
  }) : createdAt = Value(createdAt),
       callsign = Value(callsign),
       operatorName = Value(operatorName),
       location = Value(location),
       operatorGrid = Value(operatorGrid),
       powerWatts = Value(powerWatts),
       stationType = Value(stationType),
       traffic = Value(traffic);
  static Insertable<LogEntry> custom({
    Expression<int>? id,
    Expression<int>? createdAt,
    Expression<String>? callsign,
    Expression<String>? via,
    Expression<String>? frequency,
    Expression<double>? frequencyMhz,
    Expression<String>? repeaterCallsign,
    Expression<double>? repeaterTxMhz,
    Expression<String>? repeaterGrid,
    Expression<String>? energy,
    Expression<String>? operatorName,
    Expression<String>? location,
    Expression<String>? operatorGrid,
    Expression<double>? powerWatts,
    Expression<String>? stationType,
    Expression<String>? traffic,
    Expression<String>? trafficMessage,
    Expression<int>? networkStartedAt,
    Expression<int>? networkEndedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at_utc': createdAt,
      if (callsign != null) 'callsign': callsign,
      if (via != null) 'via': via,
      if (frequency != null) 'frequency': frequency,
      if (frequencyMhz != null) 'frequency_mhz': frequencyMhz,
      if (repeaterCallsign != null) 'repeater_callsign': repeaterCallsign,
      if (repeaterTxMhz != null) 'repeater_tx_mhz': repeaterTxMhz,
      if (repeaterGrid != null) 'repeater_grid': repeaterGrid,
      if (energy != null) 'energy': energy,
      if (operatorName != null) 'operator_name': operatorName,
      if (location != null) 'location': location,
      if (operatorGrid != null) 'operator_grid': operatorGrid,
      if (powerWatts != null) 'power_watts': powerWatts,
      if (stationType != null) 'station_type': stationType,
      if (traffic != null) 'traffic': traffic,
      if (trafficMessage != null) 'traffic_message': trafficMessage,
      if (networkStartedAt != null) 'network_started_at_utc': networkStartedAt,
      if (networkEndedAt != null) 'network_ended_at_utc': networkEndedAt,
    });
  }

  LogEntriesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? createdAt,
    Value<String>? callsign,
    Value<String>? via,
    Value<String>? frequency,
    Value<double?>? frequencyMhz,
    Value<String?>? repeaterCallsign,
    Value<double?>? repeaterTxMhz,
    Value<String?>? repeaterGrid,
    Value<String>? energy,
    Value<String>? operatorName,
    Value<String>? location,
    Value<String>? operatorGrid,
    Value<double>? powerWatts,
    Value<String>? stationType,
    Value<String>? traffic,
    Value<String>? trafficMessage,
    Value<DateTime?>? networkStartedAt,
    Value<DateTime?>? networkEndedAt,
  }) {
    return LogEntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      callsign: callsign ?? this.callsign,
      via: via ?? this.via,
      frequency: frequency ?? this.frequency,
      frequencyMhz: frequencyMhz ?? this.frequencyMhz,
      repeaterCallsign: repeaterCallsign ?? this.repeaterCallsign,
      repeaterTxMhz: repeaterTxMhz ?? this.repeaterTxMhz,
      repeaterGrid: repeaterGrid ?? this.repeaterGrid,
      energy: energy ?? this.energy,
      operatorName: operatorName ?? this.operatorName,
      location: location ?? this.location,
      operatorGrid: operatorGrid ?? this.operatorGrid,
      powerWatts: powerWatts ?? this.powerWatts,
      stationType: stationType ?? this.stationType,
      traffic: traffic ?? this.traffic,
      trafficMessage: trafficMessage ?? this.trafficMessage,
      networkStartedAt: networkStartedAt ?? this.networkStartedAt,
      networkEndedAt: networkEndedAt ?? this.networkEndedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (createdAt.present) {
      map['created_at_utc'] = Variable<int>(
        $LogEntriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (callsign.present) {
      map['callsign'] = Variable<String>(callsign.value);
    }
    if (via.present) {
      map['via'] = Variable<String>(via.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (frequencyMhz.present) {
      map['frequency_mhz'] = Variable<double>(frequencyMhz.value);
    }
    if (repeaterCallsign.present) {
      map['repeater_callsign'] = Variable<String>(repeaterCallsign.value);
    }
    if (repeaterTxMhz.present) {
      map['repeater_tx_mhz'] = Variable<double>(repeaterTxMhz.value);
    }
    if (repeaterGrid.present) {
      map['repeater_grid'] = Variable<String>(repeaterGrid.value);
    }
    if (energy.present) {
      map['energy'] = Variable<String>(energy.value);
    }
    if (operatorName.present) {
      map['operator_name'] = Variable<String>(operatorName.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (operatorGrid.present) {
      map['operator_grid'] = Variable<String>(operatorGrid.value);
    }
    if (powerWatts.present) {
      map['power_watts'] = Variable<double>(powerWatts.value);
    }
    if (stationType.present) {
      map['station_type'] = Variable<String>(stationType.value);
    }
    if (traffic.present) {
      map['traffic'] = Variable<String>(traffic.value);
    }
    if (trafficMessage.present) {
      map['traffic_message'] = Variable<String>(trafficMessage.value);
    }
    if (networkStartedAt.present) {
      map['network_started_at_utc'] = Variable<int>(
        $LogEntriesTable.$converternetworkStartedAtn.toSql(
          networkStartedAt.value,
        ),
      );
    }
    if (networkEndedAt.present) {
      map['network_ended_at_utc'] = Variable<int>(
        $LogEntriesTable.$converternetworkEndedAtn.toSql(networkEndedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('callsign: $callsign, ')
          ..write('via: $via, ')
          ..write('frequency: $frequency, ')
          ..write('frequencyMhz: $frequencyMhz, ')
          ..write('repeaterCallsign: $repeaterCallsign, ')
          ..write('repeaterTxMhz: $repeaterTxMhz, ')
          ..write('repeaterGrid: $repeaterGrid, ')
          ..write('energy: $energy, ')
          ..write('operatorName: $operatorName, ')
          ..write('location: $location, ')
          ..write('operatorGrid: $operatorGrid, ')
          ..write('powerWatts: $powerWatts, ')
          ..write('stationType: $stationType, ')
          ..write('traffic: $traffic, ')
          ..write('trafficMessage: $trafficMessage, ')
          ..write('networkStartedAt: $networkStartedAt, ')
          ..write('networkEndedAt: $networkEndedAt')
          ..write(')'))
        .toString();
  }
}

class $RepeatersTable extends Repeaters
    with TableInfo<$RepeatersTable, Repeater> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepeatersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _callsignMeta = const VerificationMeta(
    'callsign',
  );
  @override
  late final GeneratedColumn<String> callsign = GeneratedColumn<String>(
    'callsign',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rxMhzMeta = const VerificationMeta('rxMhz');
  @override
  late final GeneratedColumn<double> rxMhz = GeneratedColumn<double>(
    'rx_mhz',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _txMhzMeta = const VerificationMeta('txMhz');
  @override
  late final GeneratedColumn<double> txMhz = GeneratedColumn<double>(
    'tx_mhz',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridMeta = const VerificationMeta('grid');
  @override
  late final GeneratedColumn<String> grid = GeneratedColumn<String>(
    'grid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _systemMeta = const VerificationMeta('system');
  @override
  late final GeneratedColumn<bool> system = GeneratedColumn<bool>(
    'system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    callsign,
    rxMhz,
    txMhz,
    grid,
    system,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repeaters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Repeater> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('callsign')) {
      context.handle(
        _callsignMeta,
        callsign.isAcceptableOrUnknown(data['callsign']!, _callsignMeta),
      );
    } else if (isInserting) {
      context.missing(_callsignMeta);
    }
    if (data.containsKey('rx_mhz')) {
      context.handle(
        _rxMhzMeta,
        rxMhz.isAcceptableOrUnknown(data['rx_mhz']!, _rxMhzMeta),
      );
    } else if (isInserting) {
      context.missing(_rxMhzMeta);
    }
    if (data.containsKey('tx_mhz')) {
      context.handle(
        _txMhzMeta,
        txMhz.isAcceptableOrUnknown(data['tx_mhz']!, _txMhzMeta),
      );
    } else if (isInserting) {
      context.missing(_txMhzMeta);
    }
    if (data.containsKey('grid')) {
      context.handle(
        _gridMeta,
        grid.isAcceptableOrUnknown(data['grid']!, _gridMeta),
      );
    }
    if (data.containsKey('system')) {
      context.handle(
        _systemMeta,
        system.isAcceptableOrUnknown(data['system']!, _systemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Repeater map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Repeater(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      callsign: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}callsign'],
      )!,
      rxMhz: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rx_mhz'],
      )!,
      txMhz: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tx_mhz'],
      )!,
      grid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grid'],
      ),
      system: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}system'],
      )!,
    );
  }

  @override
  $RepeatersTable createAlias(String alias) {
    return $RepeatersTable(attachedDatabase, alias);
  }
}

class Repeater extends DataClass implements Insertable<Repeater> {
  final int id;
  final String callsign;
  final double rxMhz;
  final double txMhz;
  final String? grid;
  final bool system;
  const Repeater({
    required this.id,
    required this.callsign,
    required this.rxMhz,
    required this.txMhz,
    this.grid,
    required this.system,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['callsign'] = Variable<String>(callsign);
    map['rx_mhz'] = Variable<double>(rxMhz);
    map['tx_mhz'] = Variable<double>(txMhz);
    if (!nullToAbsent || grid != null) {
      map['grid'] = Variable<String>(grid);
    }
    map['system'] = Variable<bool>(system);
    return map;
  }

  RepeatersCompanion toCompanion(bool nullToAbsent) {
    return RepeatersCompanion(
      id: Value(id),
      callsign: Value(callsign),
      rxMhz: Value(rxMhz),
      txMhz: Value(txMhz),
      grid: grid == null && nullToAbsent ? const Value.absent() : Value(grid),
      system: Value(system),
    );
  }

  factory Repeater.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Repeater(
      id: serializer.fromJson<int>(json['id']),
      callsign: serializer.fromJson<String>(json['callsign']),
      rxMhz: serializer.fromJson<double>(json['rxMhz']),
      txMhz: serializer.fromJson<double>(json['txMhz']),
      grid: serializer.fromJson<String?>(json['grid']),
      system: serializer.fromJson<bool>(json['system']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'callsign': serializer.toJson<String>(callsign),
      'rxMhz': serializer.toJson<double>(rxMhz),
      'txMhz': serializer.toJson<double>(txMhz),
      'grid': serializer.toJson<String?>(grid),
      'system': serializer.toJson<bool>(system),
    };
  }

  Repeater copyWith({
    int? id,
    String? callsign,
    double? rxMhz,
    double? txMhz,
    Value<String?> grid = const Value.absent(),
    bool? system,
  }) => Repeater(
    id: id ?? this.id,
    callsign: callsign ?? this.callsign,
    rxMhz: rxMhz ?? this.rxMhz,
    txMhz: txMhz ?? this.txMhz,
    grid: grid.present ? grid.value : this.grid,
    system: system ?? this.system,
  );
  Repeater copyWithCompanion(RepeatersCompanion data) {
    return Repeater(
      id: data.id.present ? data.id.value : this.id,
      callsign: data.callsign.present ? data.callsign.value : this.callsign,
      rxMhz: data.rxMhz.present ? data.rxMhz.value : this.rxMhz,
      txMhz: data.txMhz.present ? data.txMhz.value : this.txMhz,
      grid: data.grid.present ? data.grid.value : this.grid,
      system: data.system.present ? data.system.value : this.system,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Repeater(')
          ..write('id: $id, ')
          ..write('callsign: $callsign, ')
          ..write('rxMhz: $rxMhz, ')
          ..write('txMhz: $txMhz, ')
          ..write('grid: $grid, ')
          ..write('system: $system')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, callsign, rxMhz, txMhz, grid, system);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Repeater &&
          other.id == this.id &&
          other.callsign == this.callsign &&
          other.rxMhz == this.rxMhz &&
          other.txMhz == this.txMhz &&
          other.grid == this.grid &&
          other.system == this.system);
}

class RepeatersCompanion extends UpdateCompanion<Repeater> {
  final Value<int> id;
  final Value<String> callsign;
  final Value<double> rxMhz;
  final Value<double> txMhz;
  final Value<String?> grid;
  final Value<bool> system;
  const RepeatersCompanion({
    this.id = const Value.absent(),
    this.callsign = const Value.absent(),
    this.rxMhz = const Value.absent(),
    this.txMhz = const Value.absent(),
    this.grid = const Value.absent(),
    this.system = const Value.absent(),
  });
  RepeatersCompanion.insert({
    this.id = const Value.absent(),
    required String callsign,
    required double rxMhz,
    required double txMhz,
    this.grid = const Value.absent(),
    this.system = const Value.absent(),
  }) : callsign = Value(callsign),
       rxMhz = Value(rxMhz),
       txMhz = Value(txMhz);
  static Insertable<Repeater> custom({
    Expression<int>? id,
    Expression<String>? callsign,
    Expression<double>? rxMhz,
    Expression<double>? txMhz,
    Expression<String>? grid,
    Expression<bool>? system,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (callsign != null) 'callsign': callsign,
      if (rxMhz != null) 'rx_mhz': rxMhz,
      if (txMhz != null) 'tx_mhz': txMhz,
      if (grid != null) 'grid': grid,
      if (system != null) 'system': system,
    });
  }

  RepeatersCompanion copyWith({
    Value<int>? id,
    Value<String>? callsign,
    Value<double>? rxMhz,
    Value<double>? txMhz,
    Value<String?>? grid,
    Value<bool>? system,
  }) {
    return RepeatersCompanion(
      id: id ?? this.id,
      callsign: callsign ?? this.callsign,
      rxMhz: rxMhz ?? this.rxMhz,
      txMhz: txMhz ?? this.txMhz,
      grid: grid ?? this.grid,
      system: system ?? this.system,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (callsign.present) {
      map['callsign'] = Variable<String>(callsign.value);
    }
    if (rxMhz.present) {
      map['rx_mhz'] = Variable<double>(rxMhz.value);
    }
    if (txMhz.present) {
      map['tx_mhz'] = Variable<double>(txMhz.value);
    }
    if (grid.present) {
      map['grid'] = Variable<String>(grid.value);
    }
    if (system.present) {
      map['system'] = Variable<bool>(system.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepeatersCompanion(')
          ..write('id: $id, ')
          ..write('callsign: $callsign, ')
          ..write('rxMhz: $rxMhz, ')
          ..write('txMhz: $txMhz, ')
          ..write('grid: $grid, ')
          ..write('system: $system')
          ..write(')'))
        .toString();
  }
}

abstract class _$UsraDatabase extends GeneratedDatabase {
  _$UsraDatabase(QueryExecutor e) : super(e);
  $UsraDatabaseManager get managers => $UsraDatabaseManager(this);
  late final $LogEntriesTable logEntries = $LogEntriesTable(this);
  late final $RepeatersTable repeaters = $RepeatersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [logEntries, repeaters];
}

typedef $$LogEntriesTableCreateCompanionBuilder =
    LogEntriesCompanion Function({
      Value<int> id,
      required DateTime createdAt,
      required String callsign,
      Value<String> via,
      Value<String> frequency,
      Value<double?> frequencyMhz,
      Value<String?> repeaterCallsign,
      Value<double?> repeaterTxMhz,
      Value<String?> repeaterGrid,
      Value<String> energy,
      required String operatorName,
      required String location,
      required String operatorGrid,
      required double powerWatts,
      required String stationType,
      required String traffic,
      Value<String> trafficMessage,
      Value<DateTime?> networkStartedAt,
      Value<DateTime?> networkEndedAt,
    });
typedef $$LogEntriesTableUpdateCompanionBuilder =
    LogEntriesCompanion Function({
      Value<int> id,
      Value<DateTime> createdAt,
      Value<String> callsign,
      Value<String> via,
      Value<String> frequency,
      Value<double?> frequencyMhz,
      Value<String?> repeaterCallsign,
      Value<double?> repeaterTxMhz,
      Value<String?> repeaterGrid,
      Value<String> energy,
      Value<String> operatorName,
      Value<String> location,
      Value<String> operatorGrid,
      Value<double> powerWatts,
      Value<String> stationType,
      Value<String> traffic,
      Value<String> trafficMessage,
      Value<DateTime?> networkStartedAt,
      Value<DateTime?> networkEndedAt,
    });

class $$LogEntriesTableFilterComposer
    extends Composer<_$UsraDatabase, $LogEntriesTable> {
  $$LogEntriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get callsign => $composableBuilder(
    column: $table.callsign,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get via => $composableBuilder(
    column: $table.via,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get frequencyMhz => $composableBuilder(
    column: $table.frequencyMhz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeaterCallsign => $composableBuilder(
    column: $table.repeaterCallsign,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get repeaterTxMhz => $composableBuilder(
    column: $table.repeaterTxMhz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeaterGrid => $composableBuilder(
    column: $table.repeaterGrid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operatorName => $composableBuilder(
    column: $table.operatorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operatorGrid => $composableBuilder(
    column: $table.operatorGrid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get powerWatts => $composableBuilder(
    column: $table.powerWatts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationType => $composableBuilder(
    column: $table.stationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get traffic => $composableBuilder(
    column: $table.traffic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trafficMessage => $composableBuilder(
    column: $table.trafficMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int>
  get networkStartedAt => $composableBuilder(
    column: $table.networkStartedAt,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get networkEndedAt =>
      $composableBuilder(
        column: $table.networkEndedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$LogEntriesTableOrderingComposer
    extends Composer<_$UsraDatabase, $LogEntriesTable> {
  $$LogEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get callsign => $composableBuilder(
    column: $table.callsign,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get via => $composableBuilder(
    column: $table.via,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get frequencyMhz => $composableBuilder(
    column: $table.frequencyMhz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeaterCallsign => $composableBuilder(
    column: $table.repeaterCallsign,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get repeaterTxMhz => $composableBuilder(
    column: $table.repeaterTxMhz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeaterGrid => $composableBuilder(
    column: $table.repeaterGrid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operatorName => $composableBuilder(
    column: $table.operatorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operatorGrid => $composableBuilder(
    column: $table.operatorGrid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get powerWatts => $composableBuilder(
    column: $table.powerWatts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationType => $composableBuilder(
    column: $table.stationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get traffic => $composableBuilder(
    column: $table.traffic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trafficMessage => $composableBuilder(
    column: $table.trafficMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get networkStartedAt => $composableBuilder(
    column: $table.networkStartedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get networkEndedAt => $composableBuilder(
    column: $table.networkEndedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LogEntriesTableAnnotationComposer
    extends Composer<_$UsraDatabase, $LogEntriesTable> {
  $$LogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get callsign =>
      $composableBuilder(column: $table.callsign, builder: (column) => column);

  GeneratedColumn<String> get via =>
      $composableBuilder(column: $table.via, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<double> get frequencyMhz => $composableBuilder(
    column: $table.frequencyMhz,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeaterCallsign => $composableBuilder(
    column: $table.repeaterCallsign,
    builder: (column) => column,
  );

  GeneratedColumn<double> get repeaterTxMhz => $composableBuilder(
    column: $table.repeaterTxMhz,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeaterGrid => $composableBuilder(
    column: $table.repeaterGrid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<String> get operatorName => $composableBuilder(
    column: $table.operatorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get operatorGrid => $composableBuilder(
    column: $table.operatorGrid,
    builder: (column) => column,
  );

  GeneratedColumn<double> get powerWatts => $composableBuilder(
    column: $table.powerWatts,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stationType => $composableBuilder(
    column: $table.stationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get traffic =>
      $composableBuilder(column: $table.traffic, builder: (column) => column);

  GeneratedColumn<String> get trafficMessage => $composableBuilder(
    column: $table.trafficMessage,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get networkStartedAt =>
      $composableBuilder(
        column: $table.networkStartedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get networkEndedAt =>
      $composableBuilder(
        column: $table.networkEndedAt,
        builder: (column) => column,
      );
}

class $$LogEntriesTableTableManager
    extends
        RootTableManager<
          _$UsraDatabase,
          $LogEntriesTable,
          LogEntry,
          $$LogEntriesTableFilterComposer,
          $$LogEntriesTableOrderingComposer,
          $$LogEntriesTableAnnotationComposer,
          $$LogEntriesTableCreateCompanionBuilder,
          $$LogEntriesTableUpdateCompanionBuilder,
          (
            LogEntry,
            BaseReferences<_$UsraDatabase, $LogEntriesTable, LogEntry>,
          ),
          LogEntry,
          PrefetchHooks Function()
        > {
  $$LogEntriesTableTableManager(_$UsraDatabase db, $LogEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> callsign = const Value.absent(),
                Value<String> via = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<double?> frequencyMhz = const Value.absent(),
                Value<String?> repeaterCallsign = const Value.absent(),
                Value<double?> repeaterTxMhz = const Value.absent(),
                Value<String?> repeaterGrid = const Value.absent(),
                Value<String> energy = const Value.absent(),
                Value<String> operatorName = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> operatorGrid = const Value.absent(),
                Value<double> powerWatts = const Value.absent(),
                Value<String> stationType = const Value.absent(),
                Value<String> traffic = const Value.absent(),
                Value<String> trafficMessage = const Value.absent(),
                Value<DateTime?> networkStartedAt = const Value.absent(),
                Value<DateTime?> networkEndedAt = const Value.absent(),
              }) => LogEntriesCompanion(
                id: id,
                createdAt: createdAt,
                callsign: callsign,
                via: via,
                frequency: frequency,
                frequencyMhz: frequencyMhz,
                repeaterCallsign: repeaterCallsign,
                repeaterTxMhz: repeaterTxMhz,
                repeaterGrid: repeaterGrid,
                energy: energy,
                operatorName: operatorName,
                location: location,
                operatorGrid: operatorGrid,
                powerWatts: powerWatts,
                stationType: stationType,
                traffic: traffic,
                trafficMessage: trafficMessage,
                networkStartedAt: networkStartedAt,
                networkEndedAt: networkEndedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime createdAt,
                required String callsign,
                Value<String> via = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<double?> frequencyMhz = const Value.absent(),
                Value<String?> repeaterCallsign = const Value.absent(),
                Value<double?> repeaterTxMhz = const Value.absent(),
                Value<String?> repeaterGrid = const Value.absent(),
                Value<String> energy = const Value.absent(),
                required String operatorName,
                required String location,
                required String operatorGrid,
                required double powerWatts,
                required String stationType,
                required String traffic,
                Value<String> trafficMessage = const Value.absent(),
                Value<DateTime?> networkStartedAt = const Value.absent(),
                Value<DateTime?> networkEndedAt = const Value.absent(),
              }) => LogEntriesCompanion.insert(
                id: id,
                createdAt: createdAt,
                callsign: callsign,
                via: via,
                frequency: frequency,
                frequencyMhz: frequencyMhz,
                repeaterCallsign: repeaterCallsign,
                repeaterTxMhz: repeaterTxMhz,
                repeaterGrid: repeaterGrid,
                energy: energy,
                operatorName: operatorName,
                location: location,
                operatorGrid: operatorGrid,
                powerWatts: powerWatts,
                stationType: stationType,
                traffic: traffic,
                trafficMessage: trafficMessage,
                networkStartedAt: networkStartedAt,
                networkEndedAt: networkEndedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogEntriesTable, LogEntry>(table),
                  BaseReferences<_$UsraDatabase, $LogEntriesTable, LogEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$UsraDatabase,
      $LogEntriesTable,
      LogEntry,
      $$LogEntriesTableFilterComposer,
      $$LogEntriesTableOrderingComposer,
      $$LogEntriesTableAnnotationComposer,
      $$LogEntriesTableCreateCompanionBuilder,
      $$LogEntriesTableUpdateCompanionBuilder,
      (LogEntry, BaseReferences<_$UsraDatabase, $LogEntriesTable, LogEntry>),
      LogEntry,
      PrefetchHooks Function()
    >;
typedef $$RepeatersTableCreateCompanionBuilder =
    RepeatersCompanion Function({
      Value<int> id,
      required String callsign,
      required double rxMhz,
      required double txMhz,
      Value<String?> grid,
      Value<bool> system,
    });
typedef $$RepeatersTableUpdateCompanionBuilder =
    RepeatersCompanion Function({
      Value<int> id,
      Value<String> callsign,
      Value<double> rxMhz,
      Value<double> txMhz,
      Value<String?> grid,
      Value<bool> system,
    });

class $$RepeatersTableFilterComposer
    extends Composer<_$UsraDatabase, $RepeatersTable> {
  $$RepeatersTableFilterComposer({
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

  ColumnFilters<String> get callsign => $composableBuilder(
    column: $table.callsign,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rxMhz => $composableBuilder(
    column: $table.rxMhz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get txMhz => $composableBuilder(
    column: $table.txMhz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grid => $composableBuilder(
    column: $table.grid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get system => $composableBuilder(
    column: $table.system,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RepeatersTableOrderingComposer
    extends Composer<_$UsraDatabase, $RepeatersTable> {
  $$RepeatersTableOrderingComposer({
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

  ColumnOrderings<String> get callsign => $composableBuilder(
    column: $table.callsign,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rxMhz => $composableBuilder(
    column: $table.rxMhz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get txMhz => $composableBuilder(
    column: $table.txMhz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grid => $composableBuilder(
    column: $table.grid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get system => $composableBuilder(
    column: $table.system,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RepeatersTableAnnotationComposer
    extends Composer<_$UsraDatabase, $RepeatersTable> {
  $$RepeatersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get callsign =>
      $composableBuilder(column: $table.callsign, builder: (column) => column);

  GeneratedColumn<double> get rxMhz =>
      $composableBuilder(column: $table.rxMhz, builder: (column) => column);

  GeneratedColumn<double> get txMhz =>
      $composableBuilder(column: $table.txMhz, builder: (column) => column);

  GeneratedColumn<String> get grid =>
      $composableBuilder(column: $table.grid, builder: (column) => column);

  GeneratedColumn<bool> get system =>
      $composableBuilder(column: $table.system, builder: (column) => column);
}

class $$RepeatersTableTableManager
    extends
        RootTableManager<
          _$UsraDatabase,
          $RepeatersTable,
          Repeater,
          $$RepeatersTableFilterComposer,
          $$RepeatersTableOrderingComposer,
          $$RepeatersTableAnnotationComposer,
          $$RepeatersTableCreateCompanionBuilder,
          $$RepeatersTableUpdateCompanionBuilder,
          (Repeater, BaseReferences<_$UsraDatabase, $RepeatersTable, Repeater>),
          Repeater,
          PrefetchHooks Function()
        > {
  $$RepeatersTableTableManager(_$UsraDatabase db, $RepeatersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepeatersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepeatersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepeatersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> callsign = const Value.absent(),
                Value<double> rxMhz = const Value.absent(),
                Value<double> txMhz = const Value.absent(),
                Value<String?> grid = const Value.absent(),
                Value<bool> system = const Value.absent(),
              }) => RepeatersCompanion(
                id: id,
                callsign: callsign,
                rxMhz: rxMhz,
                txMhz: txMhz,
                grid: grid,
                system: system,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String callsign,
                required double rxMhz,
                required double txMhz,
                Value<String?> grid = const Value.absent(),
                Value<bool> system = const Value.absent(),
              }) => RepeatersCompanion.insert(
                id: id,
                callsign: callsign,
                rxMhz: rxMhz,
                txMhz: txMhz,
                grid: grid,
                system: system,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepeatersTable, Repeater>(table),
                  BaseReferences<_$UsraDatabase, $RepeatersTable, Repeater>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RepeatersTableProcessedTableManager =
    ProcessedTableManager<
      _$UsraDatabase,
      $RepeatersTable,
      Repeater,
      $$RepeatersTableFilterComposer,
      $$RepeatersTableOrderingComposer,
      $$RepeatersTableAnnotationComposer,
      $$RepeatersTableCreateCompanionBuilder,
      $$RepeatersTableUpdateCompanionBuilder,
      (Repeater, BaseReferences<_$UsraDatabase, $RepeatersTable, Repeater>),
      Repeater,
      PrefetchHooks Function()
    >;

class $UsraDatabaseManager {
  final _$UsraDatabase _db;
  $UsraDatabaseManager(this._db);
  $$LogEntriesTableTableManager get logEntries =>
      $$LogEntriesTableTableManager(_db, _db.logEntries);
  $$RepeatersTableTableManager get repeaters =>
      $$RepeatersTableTableManager(_db, _db.repeaters);
}
