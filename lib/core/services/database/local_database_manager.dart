import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabaseManager {
  LocalDatabaseManager(this._database);

  final Database _database;

  Database get database => _database;

  static Future<LocalDatabaseManager> create() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');

    final database = await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );

    return LocalDatabaseManager(database);
  }

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _createDB(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');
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
    return await database.insert('Users', user);
  }

  Future<int> insertChat(Map<String, dynamic> chat) async {
    return await database.insert('Chats', chat);
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    return await database.query('Users');
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final results = await database.query(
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
    return await database.query('Chats');
  }

  Future<List<Map<String, dynamic>>> getChatsByReceiverId(int receiverId) async {
    return await database.query(
      'Chats',
      where: 'receiver_id = ?',
      whereArgs: [receiverId],
    );
  }

  Future<Map<String, dynamic>?> getChatById(int id) async {
    final results = await database.query(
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
    return await database.update(
      'Users',
      user,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateChat(int id, Map<String, dynamic> chat) async {
    return await database.update(
      'Chats',
      chat,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteUser(int id) async {
    return await database.delete(
      'Users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteChat(int id) async {
    return await database.delete(
      'Chats',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllChatsForUser(int receiverId) async {
    return await database.delete(
      'Chats',
      where: 'receiver_id = ?',
      whereArgs: [receiverId],
    );
  }

  Future<List<Map<String, dynamic>>> getChatsWithUserDetails() async {
    return await database.rawQuery('''
      SELECT Chats.*, Users.name, Users.color 
      FROM Chats 
      INNER JOIN Users ON Chats.receiver_id = Users.id
    ''');
  }

  Future<void> close() async {
    await database.close();
  }
}

