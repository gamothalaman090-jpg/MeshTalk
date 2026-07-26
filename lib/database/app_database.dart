import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ── Channels Table ─────────────────────────────────────────────────────────
class ChannelsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get passphrase => text()();
  IntColumn get colorValue => integer()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Messages Table ─────────────────────────────────────────────────────────
class MessagesTable extends Table {
  TextColumn get id => text()();
  TextColumn get channelId => text()();
  TextColumn get senderId => text()();
  TextColumn get senderName => text()();
  TextColumn get payload => text()(); // decrypted content
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get hopCount => integer().withDefault(const Constant(0))();
  BoolColumn get isRelayed => boolean().withDefault(const Constant(false))();
  BoolColumn get isOutgoing => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Discovered Peers Table ──────────────────────────────────────────────────
class PeersTable extends Table {
  TextColumn get deviceId => text()();
  TextColumn get displayName => text()();
  IntColumn get rssi => integer().nullable()();
  DateTimeColumn get lastSeen => dateTime()();
  BoolColumn get isConnected => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {deviceId};
}

@DriftDatabase(tables: [ChannelsTable, MessagesTable, PeersTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'meshtalk_db');
  }
}
