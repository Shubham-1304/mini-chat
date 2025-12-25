import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabaseManager {
  static final LocalDatabaseManager instance = LocalDatabaseManager._init();
  static Database? _database;

  LocalDatabaseManager._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Chats (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        message TEXT NOT NULL,
        time TEXT NOT NULL,
        receiver_id INTEGER NOT NULL,
        FOREIGN KEY (receiver_id) REFERENCES Users (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert('Users', user);
  }

  Future<int> insertChat(Map<String, dynamic> chat) async {
    final db = await database;
    return await db.insert('Chats', chat);
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('Users');
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final results = await db.query(
      'Users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getAllChats() async {
    final db = await database;
    return await db.query('Chats');
  }

  Future<List<Map<String, dynamic>>> getChatsByReceiverId(int receiverId) async {
    final db = await database;
    return await db.query(
      'Chats',
      where: 'receiver_id = ?',
      whereArgs: [receiverId],
    );
  }

  Future<Map<String, dynamic>?> getChatById(int id) async {
    final db = await database;
    final results = await db.query(
      'Chats',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<int> updateUser(int id, Map<String, dynamic> user) async {
    final db = await database;
    return await db.update(
      'Users',
      user,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateChat(int id, Map<String, dynamic> chat) async {
    final db = await database;
    return await db.update(
      'Chats',
      chat,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      'Users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteChat(int id) async {
    final db = await database;
    return await db.delete(
      'Chats',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllChatsForUser(int receiverId) async {
    final db = await database;
    return await db.delete(
      'Chats',
      where: 'receiver_id = ?',
      whereArgs: [receiverId],
    );
  }

  Future<List<Map<String, dynamic>>> getChatsWithUserDetails() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT Chats.*, Users.name, Users.color 
      FROM Chats 
      INNER JOIN Users ON Chats.receiver_id = Users.id
    ''');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

