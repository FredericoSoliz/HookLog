import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the app SQLite database and creates its tables.
class AppDatabase {
  AppDatabase._();

  static const String fileName = 'hooklog.db';
  static const int version = 1;

  static const String spotsTable = 'spots';
  static const String catchesTable = 'catches';

  /// Opens the database at [path], or at the default app location if null.
  static Future<Database> open({String? path}) async {
    final dbPath = path ?? join(await getDatabasesPath(), fileName);
    return openDatabase(
      dbPath,
      version: version,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  /// Turns on foreign key support, which SQLite disables by default.
  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Creates the tables of the first schema version.
  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $spotsTable (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT    NOT NULL,
        type        TEXT    NOT NULL,
        latitude    REAL    NOT NULL,
        longitude   REAL    NOT NULL,
        notes       TEXT,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        created_at  TEXT    NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $catchesTable (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        species      TEXT    NOT NULL,
        weight_kg    REAL,
        length_cm    REAL,
        bait         TEXT,
        technique    TEXT,
        caught_at    TEXT    NOT NULL,
        latitude     REAL    NOT NULL,
        longitude    REAL    NOT NULL,
        spot_id      INTEGER REFERENCES $spotsTable(id) ON DELETE SET NULL,
        photo_file   TEXT,
        released     INTEGER NOT NULL DEFAULT 0,
        notes        TEXT,
        weather_json TEXT
      )
    ''');
  }
}
