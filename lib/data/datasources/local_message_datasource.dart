import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/message_model.dart';

class LocalMessageDataSource {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'chat_eleva.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE messages (
            id TEXT PRIMARY KEY,
            stanzaId TEXT,
            fromJid TEXT NOT NULL,
            toJid TEXT NOT NULL,
            partnerJid TEXT NOT NULL,
            body TEXT NOT NULL,
            timestamp INTEGER NOT NULL,
            isOutgoing INTEGER NOT NULL,
            status TEXT NOT NULL DEFAULT 'sent',
            UNIQUE(partnerJid, stanzaId)
          )
        ''');
        await db.execute('''
          CREATE INDEX idx_messages_partner ON messages(partnerJid, timestamp DESC)
        ''');
      },
    );
  }

  Future<void> closeDb() async {
    await _db?.close();
    _db = null;
  }

  Future<void> clearDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'chat_eleva.db');
    await _db?.close();
    _db = null;
    await deleteDatabase(path);
  }

  Future<void> insertMessage(MessageModel message) async {
    final db = await database;
    await db.insert(
      'messages',
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> updateMessageStatus(String id, String status) async {
    final db = await database;
    await db.update(
      'messages',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<MessageModel>> getMessagesForContact(
    String jid, {
    int limit = 50,
    int offset = 0,
  }) async {
    final db = await database;
    final rows = await db.query(
      'messages',
      where: 'partnerJid = ?',
      whereArgs: [jid],
      orderBy: 'timestamp DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map((r) => MessageModel.fromMap(r)).toList();
  }

  Future<List<MessageModel>> getConversations() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT * FROM messages
      WHERE id IN (
        SELECT id FROM messages
        GROUP BY partnerJid
        HAVING MAX(timestamp)
      )
      ORDER BY timestamp DESC
    ''');
    return rows.map((r) => MessageModel.fromMap(r)).toList();
  }

  Future<MessageModel?> getMessageByStanzaId(String stanzaId) async {
    final db = await database;
    final rows = await db.query(
      'messages',
      where: 'stanzaId = ?',
      whereArgs: [stanzaId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return MessageModel.fromMap(rows.first);
  }

  Future<List<MessageModel>> getFailedMessages() async {
    final db = await database;
    final rows = await db.query(
      'messages',
      where: 'status IN (?, ?) AND isOutgoing = 1',
      whereArgs: ['pending', 'failed'],
    );
    return rows.map((r) => MessageModel.fromMap(r)).toList();
  }

  Future<int> getUnreadCount(String partnerJid) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM messages WHERE partnerJid = ? AND isOutgoing = 0 AND status = ?',
      [partnerJid, 'sent'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Map<String, int>> getAllUnreadCounts() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT partnerJid, COUNT(*) AS cnt FROM messages WHERE isOutgoing = 0 AND status = ? GROUP BY partnerJid',
      ['sent'],
    );
    return {
      for (final row in rows)
        row['partnerJid'] as String: (row['cnt'] as num).toInt(),
    };
  }

  Future<void> markIncomingAsRead(String partnerJid) async {
    final db = await database;
    await db.update(
      'messages',
      {'status': 'read'},
      where: 'partnerJid = ? AND isOutgoing = 0 AND status = ?',
      whereArgs: [partnerJid, 'sent'],
    );
  }
}
