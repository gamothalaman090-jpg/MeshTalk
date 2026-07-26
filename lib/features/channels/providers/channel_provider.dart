import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../database/app_database.dart';
import '../data/channel_repository.dart';
import '../domain/channel.dart';

part 'channel_provider.g.dart';

@riverpod
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
}

@riverpod
ChannelRepository channelRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return ChannelRepository(db);
}

@riverpod
Stream<List<Channel>> channelsStream(Ref ref) {
  final repo = ref.watch(channelRepositoryProvider);
  repo.ensureDefaultChannel();
  return repo.watchChannels();
}
