import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('vault.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, 
      onCreate: _createDB,
      onUpgrade: _upgradeDB, 
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE passwords (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        site TEXT NOT NULL,
        user TEXT NOT NULL,
        pass TEXT NOT NULL,
        category TEXT NOT NULL,
        extra TEXT DEFAULT '[]'
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE passwords ADD COLUMN extra TEXT DEFAULT '[]'");
    }
  }

  Future<int> insert(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('passwords', row);
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await instance.database;
    return await db.query('passwords', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getByCategory(String category) async {
    final db = await instance.database;
    return await db.query(
      'passwords',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'id DESC',
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('passwords', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> update(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update('passwords', row, where: 'id = ?', whereArgs: [row['id']]);
  }

  Future<void> clearAll() async {
    final db = await instance.database;
    await db.delete('passwords');
  }
  
}