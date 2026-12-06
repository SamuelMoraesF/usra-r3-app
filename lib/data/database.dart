import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../grid_locator.dart';
import 'radio_channel.dart';

part 'database.g.dart';

class UtcDateTimeConverter extends TypeConverter<DateTime, int> {
  const UtcDateTimeConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMicrosecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().microsecondsSinceEpoch;
}

class Repeaters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get callsign => text()();
  RealColumn get rxMhz => real().unique()();
  RealColumn get txMhz => real()();
  TextColumn get grid => text().nullable()();
  BoolColumn get system => boolean().withDefault(const Constant(false))();
}

class LogEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get createdAt =>
      integer().named('created_at_utc').map(const UtcDateTimeConverter())();
  TextColumn get callsign => text()();
  TextColumn get via => text().withDefault(const Constant(''))();
  TextColumn get frequency => text().withDefault(const Constant('repeater'))();
  RealColumn get frequencyMhz => real().nullable()();
  TextColumn get repeaterCallsign => text().nullable()();
  RealColumn get repeaterTxMhz => real().nullable()();
  TextColumn get repeaterGrid => text().nullable()();
  TextColumn get energy => text().withDefault(const Constant('B'))();
  TextColumn get operatorName => text()();
  TextColumn get location => text()();
  TextColumn get operatorGrid => text()();
  RealColumn get powerWatts => real()();
  TextColumn get stationType => text()();
  TextColumn get traffic => text()();
  TextColumn get trafficMessage => text().withDefault(const Constant(''))();
  IntColumn get networkStartedAt => integer()
      .nullable()
      .named('network_started_at_utc')
      .map(const UtcDateTimeConverter())();
  IntColumn get networkEndedAt => integer()
      .nullable()
      .named('network_ended_at_utc')
      .map(const UtcDateTimeConverter())();
}

class LogSessionSummary {
  const LogSessionSummary(
    this.startedAt,
    this.endedAt,
    this.count,
    this.lastId,
  );
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int count;
  final int lastId;
}

@DriftDatabase(tables: [LogEntries, Repeaters])
class UsraDatabase extends _$UsraDatabase {
  UsraDatabase()
    : super(
        driftDatabase(
          name: 'usra_r3_logbook',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  UsraDatabase.test(super.e);

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedRepeaters();
    },
    onUpgrade: (m, from, to) async {
      if (from < 4) {
        // Some early web builds reported schema version 2 before applying
        // this column migration. Check the actual table so those databases
        // are repaired without touching existing log entries.
        final columns = await m.database
            .customSelect('PRAGMA table_info(log_entries)')
            .get();
        final hasOperatorGrid = columns.any(
          (row) => row.data['name'] == 'operator_grid',
        );
        if (!hasOperatorGrid) {
          await m.addColumn(logEntries, logEntries.operatorGrid);
        }
      }
      if (from < 5) {
        await m.addColumn(logEntries, logEntries.trafficMessage);
      }
      if (from < 6) {
        await m.addColumn(logEntries, logEntries.via);
      }
      if (from < 7) {
        await m.addColumn(logEntries, logEntries.frequency);
      }
      if (from < 8) {
        await m.addColumn(logEntries, logEntries.energy);
      }
      if (from < 9) {
        await m.addColumn(logEntries, logEntries.frequencyMhz);
        await m.addColumn(logEntries, logEntries.repeaterGrid);
        await customStatement(
          "UPDATE log_entries SET frequency_mhz = CASE frequency WHEN 'simplex' THEN 146.52 WHEN 'repeater' THEN 145.37 END",
        );
      }
      if (from < 10) {
        await m.addColumn(logEntries, logEntries.networkStartedAt);
        await m.addColumn(logEntries, logEntries.networkEndedAt);
        // Legacy Drift DateTime columns are Unix seconds, already absolute
        // instants. Preserve them while moving to explicit UTC microseconds;
        // never apply the device's offset to existing records.
        await m.alterTable(
          TableMigration(
            logEntries,
            newColumns: [logEntries.repeaterCallsign, logEntries.repeaterTxMhz],
            columnTransformer: {
              logEntries.createdAt: const CustomExpression<int>(
                'created_at * 1000000',
              ),
            },
          ),
        );
      }
      if (from < 11 && from >= 10) {
        await m.addColumn(logEntries, logEntries.networkStartedAt);
        await m.addColumn(logEntries, logEntries.networkEndedAt);
      }
      if (from < 12) {
        if (from >= 10) {
          await m.addColumn(logEntries, logEntries.repeaterCallsign);
          await m.addColumn(logEntries, logEntries.repeaterTxMhz);
        }
        await m.createTable(repeaters);
        await _seedRepeaters();
      }
      if (from == 12) {
        await (update(repeaters)..where(
              (r) =>
                  r.system &
                  r.callsign.equals(uhfRepeaterCallsign) &
                  r.rxMhz.equals(uhfRepeaterRxMhz) &
                  r.grid.isNull(),
            ))
            .write(const RepeatersCompanion(grid: Value(uhfRepeaterGrid)));
      }
    },
  );

  Future<void> _seedRepeaters() => batch((batch) {
    batch.insertAll(repeaters, [
      RepeatersCompanion.insert(
        callsign: defaultRepeaterCallsign,
        rxMhz: defaultRepeaterRxMhz,
        txMhz: defaultRepeaterTxMhz,
        grid: const Value(defaultRepeaterGrid),
        system: const Value(true),
      ),
      RepeatersCompanion.insert(
        callsign: uhfRepeaterCallsign,
        rxMhz: uhfRepeaterRxMhz,
        txMhz: uhfRepeaterTxMhz,
        grid: const Value(uhfRepeaterGrid),
        system: const Value(true),
      ),
    ]);
  });

  Stream<List<Repeater>> watchRepeaters() =>
      (select(repeaters)..orderBy([
            (r) => OrderingTerm.desc(r.system),
            (r) => OrderingTerm.asc(r.callsign),
            (r) => OrderingTerm.asc(r.rxMhz),
          ]))
          .watch();

  Future<void> migrateRepeaterGrid(String legacyGrid) async {
    final grid = GridLocator.inspect(legacyGrid);
    if (!grid.isValid || grid.normalized == defaultRepeaterGrid) return;
    await (update(repeaters)
          ..where((r) => r.system & r.rxMhz.equals(defaultRepeaterRxMhz)))
        .write(RepeatersCompanion(grid: Value(grid.normalized)));
  }

  Future<void> saveRepeater({
    int? id,
    required String callsign,
    required double rxMhz,
    required double txMhz,
    required String grid,
  }) async {
    final normalizedCallsign = callsign.trim().toUpperCase();
    final locator = GridLocator.inspect(grid);
    if (!RegExp(r'^[A-Z0-9]+(?:/[A-Z0-9]+)*$').hasMatch(normalizedCallsign) ||
        !RegExp(r'[A-Z]').hasMatch(normalizedCallsign) ||
        !RegExp(r'[0-9]').hasMatch(normalizedCallsign)) {
      throw ArgumentError('Informe um indicativo válido.');
    }
    for (final mhz in [rxMhz, txMhz]) {
      if (!mhz.isFinite ||
          mhz < 0.000001 ||
          double.parse(mhz.toStringAsFixed(6)) != mhz) {
        throw ArgumentError(
          'Informe frequências positivas com até seis casas decimais.',
        );
      }
    }
    if (!locator.isValid) {
      throw ArgumentError('Informe um grid Maidenhead válido.');
    }
    final values = RepeatersCompanion.insert(
      callsign: normalizedCallsign,
      rxMhz: rxMhz,
      txMhz: txMhz,
      grid: Value(locator.normalized),
    );
    await transaction(() async {
      final existing = await (select(
        repeaters,
      )..where((r) => r.rxMhz.equals(rxMhz))).getSingleOrNull();
      if (existing != null && existing.id != id) {
        throw ArgumentError('Já existe uma repetidora nesta frequência de RX.');
      }
      if (id == null) {
        await into(repeaters).insert(values);
      } else if (await (update(
            repeaters,
          )..where((r) => r.id.equals(id) & r.system.not())).write(values) ==
          0) {
        throw StateError('A repetidora do sistema não pode ser editada.');
      }
    });
  }

  Future<bool> deleteRepeater(int id) async =>
      await (delete(
        repeaters,
      )..where((r) => r.id.equals(id) & r.system.not())).go() >
      0;

  Future<int> saveLog({
    required String callsign,
    String via = '',
    String frequency = 'repeater',
    double? frequencyMhz,
    String? repeaterGrid,
    String? repeaterCallsign,
    double? repeaterTxMhz,
    String energy = 'B',
    required String operatorName,
    required String location,
    required String operatorGrid,
    required double powerWatts,
    required String stationType,
    required String traffic,
    String trafficMessage = '',
    DateTime? networkStartedAt,
    DateTime? networkEndedAt,
  }) {
    _validateGridInput(location, 'localização');
    _validateGridInput(operatorGrid, 'grid do operador');
    if (repeaterGrid != null && repeaterGrid.isNotEmpty) {
      _validateGridInput(repeaterGrid, 'grid da repetidora');
    }
    return into(logEntries).insert(
      LogEntriesCompanion.insert(
        createdAt: DateTime.now().toUtc(),
        callsign: callsign,
        via: Value(via),
        frequency: Value(frequency),
        frequencyMhz: Value(channelFrequencyMhz(frequency, frequencyMhz)),
        repeaterGrid: Value(frequency == 'repeater' ? repeaterGrid : null),
        repeaterCallsign: Value(
          frequency == 'repeater' ? repeaterCallsign : null,
        ),
        repeaterTxMhz: Value(frequency == 'repeater' ? repeaterTxMhz : null),
        energy: Value(energy),
        operatorName: operatorName,
        location: location,
        operatorGrid: operatorGrid,
        powerWatts: powerWatts,
        stationType: stationType,
        traffic: traffic,
        trafficMessage: Value(trafficMessage),
        networkStartedAt: Value(networkStartedAt),
        networkEndedAt: Value(networkEndedAt),
      ),
    );
  }

  Future<bool> deleteLog(int id) async {
    return await (delete(
          logEntries,
        )..where((entry) => entry.id.equals(id))).go() >
        0;
  }

  Future<bool> updateLog({
    required int id,
    required String callsign,
    String via = '',
    String? frequency,
    double? frequencyMhz,
    String? repeaterGrid,
    Value<String?> repeaterCallsign = const Value.absent(),
    Value<double?> repeaterTxMhz = const Value.absent(),
    String energy = 'B',
    required String operatorName,
    required String location,
    required double powerWatts,
    required String stationType,
    required String traffic,
    String trafficMessage = '',
  }) async {
    _validateGridInput(location, 'localização');
    if (repeaterGrid != null && repeaterGrid.isNotEmpty) {
      _validateGridInput(repeaterGrid, 'grid da repetidora');
    }
    return await (update(
          logEntries,
        )..where((entry) => entry.id.equals(id))).write(
          LogEntriesCompanion(
            callsign: Value(callsign),
            via: Value(via),
            frequency: frequency == null
                ? const Value.absent()
                : Value(frequency),
            frequencyMhz: frequencyMhz == null
                ? const Value.absent()
                : Value(frequencyMhz),
            // Null preserves the existing snapshot; an empty value clears it.
            repeaterGrid: repeaterGrid == null
                ? const Value.absent()
                : Value(repeaterGrid.isEmpty ? null : repeaterGrid),
            repeaterCallsign: repeaterCallsign,
            repeaterTxMhz: repeaterTxMhz,
            energy: Value(energy),
            operatorName: Value(operatorName),
            location: Value(location),
            powerWatts: Value(powerWatts),
            stationType: Value(stationType),
            traffic: Value(traffic),
            trafficMessage: Value(trafficMessage),
          ),
        ) >
        0;
  }

  void _validateGridInput(String value, String label) {
    if (GridLocator.looksLikeGrid(value) &&
        !GridLocator.inspect(value).isValid) {
      throw ArgumentError('Informe um $label Maidenhead válido.');
    }
  }

  Stream<List<LogEntry>> watchLogs() => (select(
    logEntries,
  )..orderBy([(entry) => OrderingTerm.desc(entry.createdAt)])).watch();

  Stream<List<LogEntry>> watchActiveNetwork(DateTime? startedAt) =>
      (select(logEntries)
            ..where(
              (e) => startedAt == null
                  ? const Constant(false)
                  : e.networkStartedAt.equalsValue(startedAt),
            )
            ..orderBy([
              (e) => OrderingTerm.desc(e.createdAt),
              (e) => OrderingTerm.desc(e.id),
            ]))
          .watch();

  Stream<List<LogSessionSummary>> watchSessionSummaries(String frequency) =>
      customSelect(
        'SELECT network_started_at_utc AS started, '
        'MAX(network_ended_at_utc) AS ended, COUNT(*) AS total, MAX(id) AS last_id '
        'FROM log_entries WHERE frequency = ? '
        'GROUP BY network_started_at_utc ORDER BY MAX(created_at_utc) DESC',
        variables: [Variable.withString(frequency)],
        readsFrom: {logEntries},
      ).watch().map(
        (rows) => rows.map((row) {
          DateTime? date(String key) {
            final value = row.readNullable<int>(key);
            return value == null
                ? null
                : const UtcDateTimeConverter().fromSql(value);
          }

          return LogSessionSummary(
            date('started'),
            date('ended'),
            row.read<int>('total'),
            row.read<int>('last_id'),
          );
        }).toList(),
      );

  Future<List<LogEntry>> sessionPage({
    required DateTime? startedAt,
    required String frequency,
    LogEntry? before,
    int limit = 50,
  }) =>
      (select(logEntries)
            ..where(
              (e) =>
                  (startedAt == null
                      ? e.networkStartedAt.isNull()
                      : e.networkStartedAt.equalsValue(startedAt)) &
                  e.frequency.equals(frequency),
            )
            ..where(
              (e) => before == null
                  ? const Constant(true)
                  : e.createdAt.isSmallerThanValue(
                          before.createdAt.toUtc().microsecondsSinceEpoch,
                        ) |
                        (e.createdAt.equalsValue(before.createdAt) &
                            e.id.isSmallerThanValue(before.id)),
            )
            ..orderBy([
              (e) => OrderingTerm.desc(e.createdAt),
              (e) => OrderingTerm.desc(e.id),
            ])
            ..limit(limit))
          .get();

  Stream<List<LogEntry>> watchSessionEntries({required DateTime startedAt}) =>
      (select(logEntries)
            ..where((e) => e.networkStartedAt.equalsValue(startedAt))
            ..orderBy([
              (e) => OrderingTerm.asc(e.createdAt),
              (e) => OrderingTerm.asc(e.id),
            ]))
          .watch();

  Future<LogEntry?> latestLogForCallsign(
    String value, {
    String? frequency,
    double? frequencyMhz,
  }) {
    return (select(logEntries)
          ..where((entry) => entry.callsign.equals(value.trim().toUpperCase()))
          ..where(
            (entry) => frequency == null
                ? const Constant(true)
                : entry.frequency.equals(frequency),
          )
          ..where(
            (entry) => frequencyMhz == null
                ? const Constant(true)
                : coalesce([
                    entry.frequencyMhz,
                    CaseWhenExpression(
                      cases: [
                        CaseWhen(
                          entry.frequency.equals('simplex'),
                          then: const Constant(defaultSimplexMhz),
                        ),
                      ],
                      orElse: const Constant(defaultRepeaterRxMhz),
                    ),
                  ]).equals(frequencyMhz),
          )
          ..orderBy([
            (entry) => OrderingTerm.desc(entry.createdAt),
            (entry) => OrderingTerm.desc(entry.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<LogEntry>> allLogs() => (select(
    logEntries,
  )..orderBy([(entry) => OrderingTerm.asc(entry.createdAt)])).get();

  Future<List<LogEntry>> logsForNetwork(DateTime startedAt) =>
      (select(logEntries)
            ..where((entry) => entry.networkStartedAt.equalsValue(startedAt))
            ..orderBy([(entry) => OrderingTerm.asc(entry.createdAt)]))
          .get();

  Future<void> closeNetwork(DateTime startedAt, DateTime endedAt) async {
    await (update(logEntries)
          ..where((e) => e.networkStartedAt.equalsValue(startedAt)))
        .write(LogEntriesCompanion(networkEndedAt: Value(endedAt.toUtc())));
  }

  Future<void> importLogs(List<LogEntriesCompanion> entries) async {
    final normalized = _mergeImportedNetworks(entries);
    await transaction(() async {
      await batch((batch) {
        batch.insertAll(logEntries, normalized);
      });
    });
  }

  List<LogEntriesCompanion> _mergeImportedNetworks(
    List<LogEntriesCompanion> entries,
  ) {
    final intervals = <({DateTime start, DateTime end})>[];
    for (final entry in entries) {
      final start = entry.networkStartedAt.value?.toUtc();
      final end = entry.networkEndedAt.value?.toUtc() ?? start;
      if (start == null || end == null) continue;
      var mergedStart = start.isBefore(end) ? start : end;
      var mergedEnd = start.isBefore(end) ? end : start;
      var changed = true;
      while (changed) {
        changed = false;
        for (final existing in intervals.toList()) {
          if (!mergedEnd.isBefore(existing.start) &&
              !mergedStart.isAfter(existing.end)) {
            mergedStart = mergedStart.isBefore(existing.start)
                ? mergedStart
                : existing.start;
            mergedEnd = mergedEnd.isAfter(existing.end)
                ? mergedEnd
                : existing.end;
            intervals.remove(existing);
            changed = true;
          }
        }
      }
      intervals.add((start: mergedStart, end: mergedEnd));
    }
    return entries.map((entry) {
      final start = entry.networkStartedAt.value?.toUtc();
      final end = entry.networkEndedAt.value?.toUtc();
      if (start == null) return entry;
      final matching = intervals.where(
        (interval) =>
            !interval.end.isBefore(start) &&
            (end == null || !interval.start.isAfter(end)),
      );
      if (matching.isEmpty) return entry;
      final interval = matching.first;
      return entry.copyWith(
        networkStartedAt: Value(interval.start),
        networkEndedAt: Value(interval.end),
      );
    }).toList();
  }
}
