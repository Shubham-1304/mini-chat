import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/core/services/database/local_database_manager.dart';
import 'package:mysivi_task/modules/chat_users/services/chat_users_local_service.dart';

class MockLocalDatabaseManager extends Mock implements LocalDatabaseManager {}

void main() {
  late ChatUsersLocalService chatUsersLocalService;
  late MockLocalDatabaseManager mockLocalDatabaseManager;

  setUp(() {
    mockLocalDatabaseManager = MockLocalDatabaseManager();
    chatUsersLocalService = ChatUsersLocalService(mockLocalDatabaseManager);
  });

  group('getChatUsers', () {
    test('should return list of UserModel when database returns users', () async {
      final mockUsers = [
        {'id': 1, 'name': 'John Doe', 'color': '0xFFFF5733'},
        {'id': 2, 'name': 'Jane Smith', 'color': '0xFF33FF57'},
      ];

      when(() => mockLocalDatabaseManager.getAllUsers())
          .thenAnswer((_) async => mockUsers);

      final result = await chatUsersLocalService.getChatUsers();

      expect(result, isA<List<UserModel>>());
      expect(result.length, 2);
      expect(result[0].id, 1);
      expect(result[0].name, 'John Doe');
      expect(result[0].color, '0xFFFF5733');
      expect(result[1].id, 2);
      expect(result[1].name, 'Jane Smith');
      expect(result[1].color, '0xFF33FF57');

      verify(() => mockLocalDatabaseManager.getAllUsers()).called(1);
    });

    test('should return empty list when database returns empty list', () async {
      when(() => mockLocalDatabaseManager.getAllUsers())
          .thenAnswer((_) async => []);

      final result = await chatUsersLocalService.getChatUsers();

      expect(result, isEmpty);
      verify(() => mockLocalDatabaseManager.getAllUsers()).called(1);
    });

    test('should propagate exception when database throws error', () async {
      when(() => mockLocalDatabaseManager.getAllUsers())
          .thenThrow(Exception('Database error'));

      expect(
        () => chatUsersLocalService.getChatUsers(),
        throwsException,
      );

      verify(() => mockLocalDatabaseManager.getAllUsers()).called(1);
    });
  });

  group('addUser', () {
    test('should insert user successfully when database operation succeeds',
        () async {
      when(() => mockLocalDatabaseManager.insertUser(any()))
          .thenAnswer((_) async => 1);

      await chatUsersLocalService.addUser(
        name: 'John Doe',
        color: '0xFFFF5733',
      );

      verify(() => mockLocalDatabaseManager.insertUser({
            'name': 'John Doe',
            'color': '0xFFFF5733',
          })).called(1);
    });

    test('should throw exception when database operation fails', () async {
      when(() => mockLocalDatabaseManager.insertUser(any()))
          .thenThrow(Exception('Database error'));

      expect(
        () => chatUsersLocalService.addUser(
          name: 'John Doe',
          color: '0xFFFF5733',
        ),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('User Not Added'),
        )),
      );

      verify(() => mockLocalDatabaseManager.insertUser({
            'name': 'John Doe',
            'color': '0xFFFF5733',
          })).called(1);
    });

    test('should pass correct user details to database', () async {
      when(() => mockLocalDatabaseManager.insertUser(any()))
          .thenAnswer((_) async => 1);

      await chatUsersLocalService.addUser(
        name: 'Test User',
        color: '0xFFABCDEF',
      );

      verify(() => mockLocalDatabaseManager.insertUser({
            'name': 'Test User',
            'color': '0xFFABCDEF',
          })).called(1);
    });
  });
}
