import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:sqflite/sqflite.dart';

typedef SongSkip = ({String songId, DateTime at});

/// Songs the user skipped, per server and user. Recommendations play a
/// skipped song less often; a skip is not a dislike of its artist.
class SongSkipsDatabase {
  SongSkipsDatabase(this._owner, {this.userId});

  static const _table = 'SongSkips';
  static final _ready = Expando<Future<void>>();

  final DownloadDatabase _owner;
  final String? userId;

  Future<Database> get _database async {
    final db = await _owner.database;
    await (_ready[db] ??= _ensureTable(db));
    return db;
  }

  static Future<void> _ensureTable(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS $_table ('
      'ServerId TEXT NOT NULL, '
      'UserId TEXT NOT NULL, '
      'SongId TEXT NOT NULL, '
      'SkippedAt INTEGER NOT NULL, '
      'PositionMs INTEGER NOT NULL DEFAULT 0, '
      'PRIMARY KEY (ServerId, UserId, SongId, SkippedAt))',
    );
  }

  Future<void> add({
    required String songId,
    required DateTime at,
    Duration position = Duration.zero,
  }) async {
    final userId = this.userId;
    if (userId == null) return;
    final db = await _database;
    await db.insert(_table, {
      'ServerId': _owner.serverId,
      'UserId': userId,
      'SongId': songId,
      'SkippedAt': at.toUtc().millisecondsSinceEpoch,
      'PositionMs': position.inMilliseconds,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<SongSkip>> since(DateTime since) async {
    final userId = this.userId;
    if (userId == null) return const [];
    final db = await _database;
    final rows = await db.query(
      _table,
      columns: ['SongId', 'SkippedAt'],
      where: 'ServerId = ? AND UserId = ? AND SkippedAt >= ?',
      whereArgs: [
        _owner.serverId,
        userId,
        since.toUtc().millisecondsSinceEpoch,
      ],
    );
    return [
      for (final row in rows)
        (
          songId: row['SongId']! as String,
          at: DateTime.fromMillisecondsSinceEpoch(
            row['SkippedAt']! as int,
            isUtc: true,
          ),
        ),
    ];
  }

  /// Forgets skips older than [before], so the table stays small.
  Future<void> prune(DateTime before) async {
    final db = await _database;
    await db.delete(
      _table,
      where: 'ServerId = ? AND SkippedAt < ?',
      whereArgs: [_owner.serverId, before.toUtc().millisecondsSinceEpoch],
    );
  }
}
