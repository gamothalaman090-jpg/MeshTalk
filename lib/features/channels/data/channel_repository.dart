import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../database/app_database.dart';
import '../../../design/theme.dart';
import '../domain/channel.dart';

class ChannelRepository {
  final AppDatabase _db;

  ChannelRepository(this._db);

  Stream<List<Channel>> watchChannels() {
    return (_db.select(_db.channelsTable)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc)]))
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  Future<List<Channel>> getChannels() async {
    final rows = await (_db.select(_db.channelsTable)).get();
    return rows.map(_toDomain).toList();
  }

  Future<Channel?> getChannelById(String id) async {
    final row = await (_db.select(_db.channelsTable)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row != null ? _toDomain(row) : null;
  }

  Future<Channel> createChannel({
    required String name,
    required String passphrase,
    int? colorValue,
  }) async {
    final id = const Uuid().v4();
    final color = colorValue ?? MeshTokens.channelColors[name.hashCode.abs() % MeshTokens.channelColors.length].toARGB32();
    final now = DateTime.now();

    await _db.into(_db.channelsTable).insert(
          ChannelsTableCompanion.insert(
            id: id,
            name: name.trim(),
            passphrase: passphrase.trim(),
            colorValue: color,
            createdAt: now,
            isDefault: Value(name.toLowerCase() == 'general'),
          ),
        );

    return Channel(
      id: id,
      name: name.trim(),
      passphrase: passphrase.trim(),
      colorValue: color,
      createdAt: now,
      isDefault: name.toLowerCase() == 'general',
    );
  }

  Future<void> ensureDefaultChannel() async {
    final existing = await getChannels();
    if (existing.isEmpty) {
      await createChannel(
        name: 'General',
        passphrase: 'public-mesh-talk',
        colorValue: MeshTokens.chCyan.toARGB32(),
      );
    }
  }

  Channel _toDomain(ChannelsTableData data) => Channel(
        id: data.id,
        name: data.name,
        passphrase: data.passphrase,
        colorValue: data.colorValue,
        createdAt: data.createdAt,
        isDefault: data.isDefault,
      );
}
