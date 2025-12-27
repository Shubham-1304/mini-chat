import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/core/services/database/local_database_manager.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/chat_users/repositories/chat_users_repository.dart';
import 'package:mysivi_task/modules/chat_users/services/chat_users_local_service.dart';
import 'package:mysivi_task/modules/chat_users/ui/screens/chat_users_screen.dart';
import 'package:mysivi_task/modules/common/providers/bottom_navigation_provider.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalDatabaseManager databaseManager;
  late ChatUsersLocalService chatUsersLocalService;
  late ChatUsersRepository chatUsersRepository;
  late ChatUsersProvider chatUsersProvider;
  late BottomNavigationProvider bottomNavigationProvider;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final database = await openDatabase(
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

    databaseManager = LocalDatabaseManager(database);
    chatUsersLocalService = ChatUsersLocalService(databaseManager);
    chatUsersRepository = ChatUsersRepository(chatUsersLocalService);
    chatUsersProvider = ChatUsersProvider(chatUsersRepository);
    bottomNavigationProvider = BottomNavigationProvider();
  });

  tearDown(() async {
    await databaseManager.close();
  });

  Widget createTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ChatUsersProvider>.value(
          value: chatUsersProvider,
        ),
        ChangeNotifierProvider<BottomNavigationProvider>.value(
          value: bottomNavigationProvider,
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        child: MaterialApp(
          home: ChatUsersScreen(),
        ),
      ),
    );
  }

  group('Chat Users Integration Tests', () {
    testWidgets('should display no users message when database is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('No users found'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('should add multiple users sequentially',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('New User 1'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('New User 2'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('New User 3'), findsOneWidget);

      expect(find.byType(ListTile), findsNWidgets(3));
    });

    testWidgets('should persist users across provider instances',
        (WidgetTester tester) async {
      await databaseManager.insertUser({
        'name': 'Persistent User',
        'color': '0xFF123456,0xFF654321',
      });

      final newProvider = ChatUsersProvider(chatUsersRepository);
      await newProvider.fetchChatUsers();

      expect(newProvider.users.length, 1);
      expect(newProvider.users.first.name, 'Persistent User');
    });

    testWidgets('should navigate to chat details screen when user is tapped',
        (WidgetTester tester) async {
      await databaseManager.insertUser({
        'name': 'Test User',
        'color': '0xFF123456,0xFF654321',
      });

      await chatUsersProvider.fetchChatUsers();

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Test User'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatUsersScreen), findsNothing);
    });

    testWidgets('should clear messages after displaying snackbar',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();

      expect(chatUsersProvider.addUserMessage, isNotNull);

      await tester.pumpAndSettle();

      expect(chatUsersProvider.addUserMessage, isNull);
      expect(chatUsersProvider.fetchUserMessage, isNull);
    });

    testWidgets('should maintain user list state after adding new user',
        (WidgetTester tester) async {
      await databaseManager.insertUser({
        'name': 'Existing User',
        'color': '0xFF123456,0xFF654321',
      });

      await chatUsersProvider.fetchChatUsers();

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Existing User'), findsOneWidget);
      expect(find.byType(ListTile), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('Existing User'), findsOneWidget);
      expect(find.text('New User 2'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(2));
    });
  });

  group('Chat Users Provider Integration Tests', () {
    test('should fetch users successfully', () async {
      await databaseManager.insertUser({
        'name': 'User 1',
        'color': '0xFF123456,0xFF654321',
      });

      await chatUsersProvider.fetchChatUsers();

      expect(chatUsersProvider.users.length, 1);
      expect(chatUsersProvider.users.first.name, 'User 1');
      expect(chatUsersProvider.fetchUsersStatus.name, 'success');
    });

    test('should add user and refresh list', () async {
      await chatUsersProvider.addUser();

      expect(chatUsersProvider.users.length, 1);
      expect(chatUsersProvider.users.first.name, 'New User 1');
      expect(chatUsersProvider.addUserStatus.name, 'success');
      expect(chatUsersProvider.addUserMessage, 'User added');
    });

    test('should clear messages', () async {
      await chatUsersProvider.addUser();
      expect(chatUsersProvider.addUserMessage, isNotNull);

      chatUsersProvider.clearMessages();

      expect(chatUsersProvider.addUserMessage, isNull);
      expect(chatUsersProvider.fetchUserMessage, isNull);
    });

    test('should handle multiple user additions', () async {
      await chatUsersProvider.addUser();
      expect(chatUsersProvider.users.length, 1);

      await chatUsersProvider.addUser();
      expect(chatUsersProvider.users.length, 2);

      await chatUsersProvider.addUser();
      expect(chatUsersProvider.users.length, 3);

      expect(chatUsersProvider.users[0].name, 'New User 1');
      expect(chatUsersProvider.users[1].name, 'New User 2');
      expect(chatUsersProvider.users[2].name, 'New User 3');
    });
  });

  group('Chat Users Repository Integration Tests', () {
    test('should get users from local service', () async {
      await databaseManager.insertUser({
        'name': 'Test User',
        'color': '0xFF123456,0xFF654321',
      });

      final users = await chatUsersRepository.getChatUsers();

      expect(users.length, 1);
      expect(users.first.name, 'Test User');
      expect(users.first.color, '0xFF123456,0xFF654321');
    });

    test('should add user with generated colors', () async {
      await chatUsersRepository.addUser(name: 'New User');

      final users = await databaseManager.getAllUsers();

      expect(users.length, 1);
      expect(users.first['name'], 'New User');
      expect(users.first['color'], isNotNull);
      expect(users.first['color'].toString().contains(','), true);
    });

    test('should generate different colors for different users', () async {
      await chatUsersRepository.addUser(name: 'User 1');
      await chatUsersRepository.addUser(name: 'User 2');
      await chatUsersRepository.addUser(name: 'User 3');

      final users = await databaseManager.getAllUsers();

      expect(users.length, 3);
      final colors = users.map((u) => u['color']).toSet();
      expect(colors.length, greaterThan(1));
    });
  });

  group('Chat Users Local Service Integration Tests', () {
    test('should get all users from database', () async {
      await databaseManager.insertUser({
        'name': 'User 1',
        'color': '0xFF111111,0xFF222222',
      });
      await databaseManager.insertUser({
        'name': 'User 2',
        'color': '0xFF333333,0xFF444444',
      });

      final users = await chatUsersLocalService.getChatUsers();

      expect(users.length, 2);
      expect(users[0].name, 'User 1');
      expect(users[1].name, 'User 2');
    });

    test('should add user to database', () async {
      await chatUsersLocalService.addUser(
        name: 'New User',
        color: '0xFF123456,0xFF654321',
      );

      final users = await databaseManager.getAllUsers();

      expect(users.length, 1);
      expect(users.first['name'], 'New User');
      expect(users.first['color'], '0xFF123456,0xFF654321');
    });

    test('should handle empty database', () async {
      final users = await chatUsersLocalService.getChatUsers();

      expect(users.length, 0);
      expect(users, isEmpty);
    });

    test('should return UserModel instances', () async {
      await databaseManager.insertUser({
        'name': 'Test User',
        'color': '0xFF123456,0xFF654321',
      });

      final users = await chatUsersLocalService.getChatUsers();

      expect(users.first, isA<UserModel>());
      expect(users.first.id, isNotNull);
      expect(users.first.name, 'Test User');
      expect(users.first.color, '0xFF123456,0xFF654321');
    });
  });

  group('End-to-End Integration Tests', () {

    test('full data flow: service -> repository -> provider', () async {
      await chatUsersLocalService.addUser(
        name: 'Flow Test User',
        color: '0xFF123456,0xFF654321',
      );

      final repoUsers = await chatUsersRepository.getChatUsers();
      expect(repoUsers.length, 1);

      await chatUsersProvider.fetchChatUsers();
      expect(chatUsersProvider.users.length, 1);
      expect(chatUsersProvider.users.first.name, 'Flow Test User');
    });

    test('should maintain data consistency across operations', () async {
      await chatUsersProvider.addUser();
      final firstCount = chatUsersProvider.users.length;

      await chatUsersProvider.addUser();
      final secondCount = chatUsersProvider.users.length;

      await chatUsersProvider.fetchChatUsers();
      final refreshedCount = chatUsersProvider.users.length;

      expect(firstCount, 1);
      expect(secondCount, 2);
      expect(refreshedCount, 2);

      final dbUsers = await databaseManager.getAllUsers();
      expect(dbUsers.length, refreshedCount);
    });
  });
}

