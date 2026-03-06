import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../utils/constants.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE events (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT DEFAULT '',
        solar_date TEXT NOT NULL,
        lunar_date TEXT DEFAULT '',
        category TEXT DEFAULT 'Khác',
        priority INTEGER DEFAULT 1,
        reminder_minutes INTEGER DEFAULT 0,
        recurrence_type INTEGER DEFAULT 0,
        recurrence_interval INTEGER DEFAULT 1,
        recurrence_end_date TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_events_solar_date ON events(solar_date)
    ''');

    await db.execute('''
      CREATE INDEX idx_events_category ON events(category)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE events ADD COLUMN recurrence_type INTEGER DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE events ADD COLUMN recurrence_interval INTEGER DEFAULT 1',
      );
      await db.execute(
        'ALTER TABLE events ADD COLUMN recurrence_end_date TEXT',
      );
    }
  }

  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
