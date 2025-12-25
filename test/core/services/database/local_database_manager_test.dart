import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mysivi_task/core/services/database/local_database_manager.dart';

void main() {
  late Database testDatabase;
  late LocalDatabaseManager dbManager;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    testDatabase = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (db, version) async {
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
      },
    );

    dbManager = LocalDatabaseManager(testDatabase);
  });

  tearDown(() async {
    await testDatabase.close();
  });

  group('Users Table Operations', () {
    test('insertUser should insert a user and return id', () async {
      final userId = await dbManager.insertUser({
        'name': 'John Doe',
        'color': '0xFFFF5733',
      });

      expect(userId, isA<int>());
      expect(userId, greaterThan(0));
    });

    test('getAllUsers should return all users', () async {
      await dbManager.insertUser({'name': 'User 1', 'color': '0xFFFF5733'});
      await dbManager.insertUser({'name': 'User 2', 'color': '0xFF33FF57'});
      await dbManager.insertUser({'name': 'User 3', 'color': '0xFF3357FF'});

      final users = await dbManager.getAllUsers();

      expect(users.length, 3);
      expect(users[0]['name'], 'User 1');
      expect(users[1]['name'], 'User 2');
      expect(users[2]['name'], 'User 3');
    });

    test('getUserById should return correct user', () async {
      final userId = await dbManager.insertUser({
        'name': 'John Doe',
        'color': '0xFFFF5733',
      });

      final user = await dbManager.getUserById(userId);

      expect(user, isNotNull);
      expect(user!['id'], userId);
      expect(user['name'], 'John Doe');
      expect(user['color'], '0xFFFF5733');
    });

    test('getUserById should return null for non-existent user', () async {
      final user = await dbManager.getUserById(999);

      expect(user, isNull);
    });

    test('updateUser should update user details', () async {
      final userId = await dbManager.insertUser({
        'name': 'John Doe',
        'color': '0xFFFF5733',
      });

      final rowsAffected = await dbManager.updateUser(userId, {
        'name': 'Jane Doe',
        'color': '0xFF33FF57',
      });

      expect(rowsAffected, 1);

      final updatedUser = await dbManager.getUserById(userId);
      expect(updatedUser!['name'], 'Jane Doe');
      expect(updatedUser['color'], '0xFF33FF57');
    });

    test('deleteUser should delete user', () async {
      final userId = await dbManager.insertUser({
        'name': 'John Doe',
        'color': '0xFFFF5733',
      });

      final rowsDeleted = await dbManager.deleteUser(userId);

      expect(rowsDeleted, 1);

      final user = await dbManager.getUserById(userId);
      expect(user, isNull);
    });
  });

  group('Chats Table Operations', () {
    late int testUserId;

    setUp(() async {
      testUserId = await dbManager.insertUser({
        'name': 'Test User',
        'color': '0xFFFF5733',
      });
    });

    test('insertChat should insert a chat and return id', () async {
      final chatId = await dbManager.insertChat({
        'message': 'Hello World',
        'time': '2024-01-01 10:00:00',
        'receiver_id': testUserId,
      });

      expect(chatId, isA<int>());
      expect(chatId, greaterThan(0));
    });

    test('getAllChats should return all chats', () async {
      await dbManager.insertChat({
        'message': 'Message 1',
        'time': '2024-01-01 10:00:00',
        'receiver_id': testUserId,
      });
      await dbManager.insertChat({
        'message': 'Message 2',
        'time': '2024-01-01 11:00:00',
        'receiver_id': testUserId,
      });

      final chats = await dbManager.getAllChats();

      expect(chats.length, 2);
      expect(chats[0]['message'], 'Message 1');
      expect(chats[1]['message'], 'Message 2');
    });

    test('getChatById should return correct chat', () async {
      final chatId = await dbManager.insertChat({
        'message': 'Test Message',
        'time': '2024-01-01 10:00:00',
        'receiver_id': testUserId,
      });

      final chat = await dbManager.getChatById(chatId);

      expect(chat, isNotNull);
      expect(chat!['id'], chatId);
      expect(chat['message'], 'Test Message');
      expect(chat['receiver_id'], testUserId);
    });

    test('getChatById should return null for non-existent chat', () async {
      final chat = await dbManager.getChatById(999);

      expect(chat, isNull);
    });

    test('getChatsByReceiverId should return chats for specific user',
        () async {
      final user2Id = await dbManager.insertUser({
        'name': 'User 2',
        'color': '0xFF33FF57',
      });

      await dbManager.insertChat({
        'message': 'Message for User 1',
        'time': '2024-01-01 10:00:00',
        'receiver_id': testUserId,
      });
      await dbManager.insertChat({
        'message': 'Another message for User 1',
        'time': '2024-01-01 11:00:00',
        'receiver_id': testUserId,
      });
      await dbManager.insertChat({
        'message': 'Message for User 2',
        'time': '2024-01-01 12:00:00',
        'receiver_id': user2Id,
      });

      final chatsForUser1 = await dbManager.getChatsByReceiverId(testUserId);

      expect(chatsForUser1.length, 2);
      expect(chatsForUser1[0]['message'], 'Message for User 1');
      expect(chatsForUser1[1]['message'], 'Another message for User 1');
    });

    test('updateChat should update chat details', () async {
      final chatId = await dbManager.insertChat({
        'message': 'Original Message',
        'time': '2024-01-01 10:00:00',
        'receiver_id': testUserId,
      });

      final rowsAffected = await dbManager.updateChat(chatId, {
        'message': 'Updated Message',
        'time': '2024-01-01 11:00:00',
        'receiver_id': testUserId,
      });

      expect(rowsAffected, 1);

      final updatedChat = await dbManager.getChatById(chatId);
      expect(updatedChat!['message'], 'Updated Message');
      expect(updatedChat['time'], '2024-01-01 11:00:00');
    });

    test('deleteChat should delete chat', () async {
      final chatId = await dbManager.insertChat({
        'message': 'Test Message',
        'time': '2024-01-01 10:00:00',
        'receiver_id': testUserId,
      });

      final rowsDeleted = await dbManager.deleteChat(chatId);

      expect(rowsDeleted, 1);

      final chat = await dbManager.getChatById(chatId);
      expect(chat, isNull);
    });

    test('deleteAllChatsForUser should delete all chats for specific user',
        () async {
      await dbManager.insertChat({
        'message': 'Message 1',
        'time': '2024-01-01 10:00:00',
        'receiver_id': testUserId,
      });
      await dbManager.insertChat({
        'message': 'Message 2',
        'time': '2024-01-01 11:00:00',
        'receiver_id': testUserId,
      });
      await dbManager.insertChat({
        'message': 'Message 3',
        'time': '2024-01-01 12:00:00',
        'receiver_id': testUserId,
      });

      final rowsDeleted = await dbManager.deleteAllChatsForUser(testUserId);

      expect(rowsDeleted, 3);

      final chats = await dbManager.getChatsByReceiverId(testUserId);
      expect(chats.length, 0);
    });
  });

  group('Join Queries', () {
    test('getChatsWithUserDetails should return chats with user info',
        () async {
      final user1Id = await dbManager.insertUser({
        'name': 'User 1',
        'color': '0xFFFF5733',
      });
      final user2Id = await dbManager.insertUser({
        'name': 'User 2',
        'color': '0xFF33FF57',
      });

      await dbManager.insertChat({
        'message': 'Message from User 1',
        'time': '2024-01-01 10:00:00',
        'receiver_id': user1Id,
      });
      await dbManager.insertChat({
        'message': 'Message from User 2',
        'time': '2024-01-01 11:00:00',
        'receiver_id': user2Id,
      });

      final chatsWithUserDetails = await dbManager.getChatsWithUserDetails();

      expect(chatsWithUserDetails.length, 2);
      expect(chatsWithUserDetails[0]['message'], 'Message from User 1');
      expect(chatsWithUserDetails[0]['name'], 'User 1');
      expect(chatsWithUserDetails[0]['color'], '0xFFFF5733');
      expect(chatsWithUserDetails[1]['message'], 'Message from User 2');
      expect(chatsWithUserDetails[1]['name'], 'User 2');
      expect(chatsWithUserDetails[1]['color'], '0xFF33FF57');
    });
  });

  group('Edge Cases', () {
    test('getAllUsers should return empty list when no users exist', () async {
      final users = await dbManager.getAllUsers();

      expect(users, isEmpty);
    });

    test('getAllChats should return empty list when no chats exist', () async {
      final chats = await dbManager.getAllChats();

      expect(chats, isEmpty);
    });

    test('updateUser should return 0 for non-existent user', () async {
      final rowsAffected = await dbManager.updateUser(999, {
        'name': 'Non Existent',
        'color': '0xFFFF5733',
      });

      expect(rowsAffected, 0);
    });

    test('deleteUser should return 0 for non-existent user', () async {
      final rowsDeleted = await dbManager.deleteUser(999);

      expect(rowsDeleted, 0);
    });
  });
}
