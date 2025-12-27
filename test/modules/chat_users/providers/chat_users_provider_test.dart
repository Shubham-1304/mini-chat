import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/modules/chat_users/providers/chat_users_provider.dart';
import 'package:mysivi_task/modules/chat_users/repositories/chat_users_repository.dart';

class MockChatUsersRepository extends Mock implements ChatUsersRepository {}

void main() {
  late ChatUsersProvider chatUsersProvider;
  late MockChatUsersRepository mockChatUsersRepository;

  setUp(() {
    mockChatUsersRepository = MockChatUsersRepository();
    chatUsersProvider = ChatUsersProvider(mockChatUsersRepository);
  });

  group('fetchChatUsers', () {
    test('should set loading status and fetch users successfully', () async {
      final mockUsers = [
        UserModel(id: 1, name: 'John Doe', color: '#FF5733'),
        UserModel(id: 2, name: 'Jane Smith', color: '#33FF57'),
      ];

      when(() => mockChatUsersRepository.getChatUsers())
          .thenAnswer((_) async => mockUsers);

      expect(chatUsersProvider.fetchUsersStatus, ProviderStatusEnum.initial);
      expect(chatUsersProvider.users, isEmpty);
      expect(chatUsersProvider.fetchUserMessage, isNull);

      await chatUsersProvider.fetchChatUsers();

      expect(chatUsersProvider.fetchUsersStatus, ProviderStatusEnum.success);
      expect(chatUsersProvider.users.length, 2);
      expect(chatUsersProvider.users[0].name, 'John Doe');
      expect(chatUsersProvider.users[1].name, 'Jane Smith');
      expect(chatUsersProvider.fetchUserMessage, isNull);
      expect(chatUsersProvider.addUserMessage, isNull);

      verify(() => mockChatUsersRepository.getChatUsers()).called(1);
    });

    test('should set error status when repository throws exception', () async {
      when(() => mockChatUsersRepository.getChatUsers())
          .thenThrow(Exception('Repository error'));

      await chatUsersProvider.fetchChatUsers();

      expect(chatUsersProvider.fetchUsersStatus, ProviderStatusEnum.error);
      expect(chatUsersProvider.users, isEmpty);
      expect(chatUsersProvider.fetchUserMessage, contains('Repository error'));

      verify(() => mockChatUsersRepository.getChatUsers()).called(1);
    });

    test('should set loading status during fetch', () async {
      final mockUsers = [
        UserModel(id: 1, name: 'John Doe', color: '#FF5733'),
      ];

      when(() => mockChatUsersRepository.getChatUsers())
          .thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 10));
        return mockUsers;
      });

      final future = chatUsersProvider.fetchChatUsers();

      expect(chatUsersProvider.fetchUsersStatus, ProviderStatusEnum.loading);

      await future;

      expect(chatUsersProvider.fetchUsersStatus, ProviderStatusEnum.success);
    });

    test('should clear addUserMessage when fetching users', () async {
      when(() => mockChatUsersRepository.getChatUsers())
          .thenAnswer((_) async => []);

      await chatUsersProvider.fetchChatUsers();

      expect(chatUsersProvider.addUserMessage, isNull);
    });
  });

  group('addUser', () {
    test('should add user successfully and refresh users list', () async {
      final updatedUsers = [
        UserModel(id: 1, name: 'John Doe', color: '#FF5733'),
        UserModel(id: 2, name: 'Jane Smith', color: '#33FF57'),
      ];

      when(() => mockChatUsersRepository.addUser(
            name: any(named: 'name'),
          )).thenAnswer((_) async => Future.value());

      when(() => mockChatUsersRepository.getChatUsers())
          .thenAnswer((_) async => updatedUsers);

      await chatUsersProvider.addUser(
        // name: 'Jane Smith',
      );

      expect(chatUsersProvider.addUserMessage, 'User added');
      expect(chatUsersProvider.addUserStatus, ProviderStatusEnum.error);
      expect(chatUsersProvider.users.length, 2);
      expect(chatUsersProvider.users[1].name, 'Jane Smith');

      verify(() => mockChatUsersRepository.addUser(
            name: 'Jane Smith',
          )).called(1);
      verify(() => mockChatUsersRepository.getChatUsers()).called(1);
    });

    test('should set error message when repository throws exception',
        () async {
      when(() => mockChatUsersRepository.addUser(
            name: any(named: 'name'),
          )).thenThrow(Exception('Repository error'));

      await chatUsersProvider.addUser(
        // name: 'John Doe',
      );

      expect(chatUsersProvider.addUserMessage, contains('Repository error'));
      expect(chatUsersProvider.addUserStatus, ProviderStatusEnum.error);

      verify(() => mockChatUsersRepository.addUser(
            name: 'John Doe',
          )).called(1);
      verifyNever(() => mockChatUsersRepository.getChatUsers());
    });

    test('should clear addUserMessage before adding user', () async {
      when(() => mockChatUsersRepository.addUser(
            name: any(named: 'name'),
          )).thenAnswer((_) async => Future.value());

      when(() => mockChatUsersRepository.getChatUsers())
          .thenAnswer((_) async => []);

      final future = chatUsersProvider.addUser(
        // name: 'John Doe',
      );

      expect(chatUsersProvider.addUserMessage, isNull);

      await future;

      expect(chatUsersProvider.addUserMessage, 'User added');
    });

    test('should call fetchChatUsers after successful user addition', () async {
      when(() => mockChatUsersRepository.addUser(
            name: any(named: 'name'),
          )).thenAnswer((_) async => Future.value());

      when(() => mockChatUsersRepository.getChatUsers())
          .thenAnswer((_) async => [
                UserModel(id: 1, name: 'John Doe', color: '#FF5733'),
              ]);

      await chatUsersProvider.addUser(
        // name: 'John Doe',
      );

      verify(() => mockChatUsersRepository.getChatUsers()).called(1);
    });
  });

  group('State Management', () {
    test('should initialize with correct default values', () {
      expect(chatUsersProvider.users, isEmpty);
      expect(chatUsersProvider.fetchUsersStatus, ProviderStatusEnum.initial);
      expect(chatUsersProvider.addUserStatus, ProviderStatusEnum.initial);
      expect(chatUsersProvider.fetchUserMessage, isNull);
      expect(chatUsersProvider.addUserMessage, isNull);
    });

    test('should notify listeners on state changes', () async {
      var listenerCalled = false;
      chatUsersProvider.addListener(() {
        listenerCalled = true;
      });

      when(() => mockChatUsersRepository.getChatUsers())
          .thenAnswer((_) async => []);

      await chatUsersProvider.fetchChatUsers();

      expect(listenerCalled, isTrue);
    });
  });
}
