import 'package:get_it/get_it.dart';
import '../services/database/local_database_manager.dart';
import '../../modules/chat_users/services/chat_users_local_service.dart';
import '../../modules/chat_users/repositories/chat_users_repository.dart';
import '../../modules/chat_users/providers/chat_users_provider.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerLazySingletonAsync<LocalDatabaseManager>(
    () => LocalDatabaseManager.create(),
  );

  sl.registerLazySingleton<ChatUsersLocalService>(
    () => ChatUsersLocalService(sl<LocalDatabaseManager>()),
  );

  sl.registerLazySingleton<ChatUsersRepository>(
    () => ChatUsersRepository(sl()),
  );

  sl.registerFactory<ChatUsersProvider>(
    () => ChatUsersProvider(sl()),
  );

  await sl.allReady();
}