import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/saved_note.dart';

/// مستودع SQLite المحلي لحفظ النصوص المستخرجة على الجهاز.
class NotesRepository {
  NotesRepository({String databaseName = 'hassan_altamimi_ocr.db'})
    : _databaseName = databaseName;

  static const String _tableName = 'notes';

  final String _databaseName;

  Database? _db;
  Future<Database>? _opening;

  Future<Database> _database() async {
    final Database? existing = _db;
    if (existing != null) return existing;

    final Future<Database> opening = _opening ??= _openDatabase();
    try {
      final Database db = await opening;
      _db = db;
      return db;
    } finally {
      if (identical(_opening, opening)) {
        _opening = null;
      }
    }
  }

  Future<Database> _openDatabase() async {
    final String databasesPath = await getDatabasesPath();
    final String path = p.join(databasesPath, _databaseName);

    return openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// جميع النصوص المحفوظة، الأحدث أولاً.
  Future<List<SavedNote>> getAllNotes() async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query(
      _tableName,
      orderBy: 'id DESC',
    );
    return rows.map(SavedNote.fromMap).toList();
  }

  /// حفظ نص جديد وإرجاعه بعد إضافة المعرّف الذي ولّدته قاعدة البيانات.
  Future<SavedNote> insertNote(SavedNote note) async {
    final Database db = await _database();
    final Map<String, Object?> values = note.toMap()..remove('id');
    final int id = await db.insert(_tableName, values);
    return note.copyWith(id: id);
  }

  /// حذف نص محفوظ بواسطة معرّفه.
  Future<void> deleteNote(int id) async {
    final Database db = await _database();
    await db.delete(_tableName, where: 'id = ?', whereArgs: <Object?>[id]);
  }
}
