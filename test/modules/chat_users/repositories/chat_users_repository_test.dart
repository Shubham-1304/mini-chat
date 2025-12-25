import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/modules/chat_users/repositories/chat_users_repository.dart';
import 'package:mysivi_task/modules/chat_users/services/chat_users_local_service.dart';

class MockChatUsersLocalService extends Mock implements ChatUsersLocalService {}

void main() {
  late ChatUsersRepository chatUsersRepository;
  late MockChatUsersLocalService mockChatUsersLocalService;

  setUp(() {
    mockChatUsersLocalService = MockChatUsersLocalService();
    chatUsersRepository = ChatUsersRepository(mockChatUsersLocalService);
  });

  group('getChatUsers', () {
    test('should return list of UserModel from service', () async {
      final mockUsers = [
        UserModel(id: 1, name: 'John Doe', color: '#FF5733'),
        UserModel(id: 2, name: 'Jane Smith', color: '#33FF57'),
      ];

      when(() => mockChatUsersLocalService.getChatUsers())
          .thenAnswer((_) async => mockUsers);

      final result = await chatUsersRepository.getChatUsers();

      expect(result, isA<List<UserModel>>());
      expect(result.length, 2);
      expect(result[0].id, 1);
      expect(result[0].name, 'John Doe');
      expect(result[1].id, 2);
      expect(result[1].name, 'Jane Smith');

      verify(() => mockChatUsersLocalService.getChatUsers()).called(1);
    });

    test('should return empty list when service returns empty list', () async {
      when(() => mockChatUsersLocalService.getChatUsers())
          .thenAnswer((_) async => []);

      final result = await chatUsersRepository.getChatUsers();

      expect(result, isEmpty);
      verify(() => mockChatUsersLocalService.getChatUsers()).called(1);
    });

    test('should propagate exception when service throws error', () async {
      when(() => mockChatUsersLocalService.getChatUsers())
          .thenThrow(Exception('Service error'));

      expect(
        () => chatUsersRepository.getChatUsers(),
        throwsException,
      );

      verify(() => mockChatUsersLocalService.getChatUsers()).called(1);
    });
  });

  group('addUser', () {
    test('should call service addUser method with generated color', () async {
      when(() => mockChatUsersLocalService.addUser(
            name: any(named: 'name'),
            color: any(named: 'color'),
          )).thenAnswer((_) async => Future.value());

      await chatUsersRepository.addUser(
        name: 'John Doe',
      );

      verify(() => mockChatUsersLocalService.addUser(
            name: 'John Doe',
            color: any(named: 'color'),
          )).called(1);
    });

    test('should generate valid Flutter color format with gradient colors', () async {
      String? capturedColor;
      when(() => mockChatUsersLocalService.addUser(
            name: any(named: 'name'),
            color: any(named: 'color'),
          )).thenAnswer((invocation) async {
        capturedColor = invocation.namedArguments[#color] as String;
        return Future.value();
      });

      await chatUsersRepository.addUser(
        name: 'John Doe',
      );

      expect(capturedColor, isNotNull);
      expect(capturedColor, contains(','));
      
      final colors = capturedColor!.split(',');
      expect(colors.length, 2);
      
      for (final color in colors) {
        expect(color, startsWith('0xFF'));
        expect(color.length, 10);
        expect(RegExp(r'^0xFF[0-9a-fA-F]{6}$').hasMatch(color), isTrue);
      }
    });

    test('should generate dark colors for white text contrast', () async {
      String? capturedColor;
      when(() => mockChatUsersLocalService.addUser(
            name: any(named: 'name'),
            color: any(named: 'color'),
          )).thenAnswer((invocation) async {
        capturedColor = invocation.namedArguments[#color] as String;
        return Future.value();
      });

      await chatUsersRepository.addUser(
        name: 'John Doe',
      );

      final colors = capturedColor!.split(',');
      
      for (final colorStr in colors) {
        final hexValue = colorStr.substring(4);
        final r = int.parse(hexValue.substring(0, 2), radix: 16);
        final g = int.parse(hexValue.substring(2, 4), radix: 16);
        final b = int.parse(hexValue.substring(4, 6), radix: 16);
        
        expect(r, lessThanOrEqualTo(180));
        expect(g, lessThanOrEqualTo(180));
        expect(b, lessThanOrEqualTo(180));
      }
    });

    test('should propagate exception when service throws error', () async {
      when(() => mockChatUsersLocalService.addUser(
            name: any(named: 'name'),
            color: any(named: 'color'),
          )).thenThrow(Exception('Service error'));

      expect(
        () => chatUsersRepository.addUser(
          name: 'John Doe',
        ),
        throwsException,
      );

      verify(() => mockChatUsersLocalService.addUser(
            name: 'John Doe',
            color: any(named: 'color'),
          )).called(1);
    });

    test('should pass different user names correctly', () async {
      when(() => mockChatUsersLocalService.addUser(
            name: any(named: 'name'),
            color: any(named: 'color'),
          )).thenAnswer((_) async => Future.value());

      await chatUsersRepository.addUser(
        name: 'Test User',
      );

      verify(() => mockChatUsersLocalService.addUser(
            name: 'Test User',
            color: any(named: 'color'),
          )).called(1);
    });
  });
}
