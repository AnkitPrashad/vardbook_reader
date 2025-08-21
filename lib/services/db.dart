import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();
  Database? _db;
  Database get db => _db!;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, 'vardbook.db'),
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''
          CREATE TABLE books (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            author TEXT,
            format TEXT NOT NULL,
            source_url TEXT NOT NULL,
            file_path TEXT NOT NULL,
            size_bytes INTEGER,
            checksum_sha256 TEXT,
            status TEXT NOT NULL,
            added_at INTEGER NOT NULL,
            last_opened_at INTEGER,
            progress_cfi TEXT,
            version INTEGER NOT NULL DEFAULT 1
          );
        ''');
      },
    );
  }
}
