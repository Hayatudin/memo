import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/memory_item.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'memory_ai.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        imagePath TEXT,
        url TEXT,
        extractedText TEXT,
        category TEXT,
        createdAt TEXT
      )
    ''');
  }

  Future<int> insertItem(MemoryItem item) async {
    Database db = await database;
    return await db.insert(
      'items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MemoryItem>> getItems() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) {
      return MemoryItem.fromMap(maps[i]);
    });
  }

  Future<int> deleteItem(int id) async {
    Database db = await database;
    return await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
