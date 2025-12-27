import 'package:get_it/get_it.dart';
import 'package:mysivi_task/core/helper/api_base_helper.dart';
import 'package:mysivi_task/modules/chat_details/providers/chat_details_provider.dart';
import 'package:mysivi_task/modules/chat_details/repositories/chat_details_repository.dart';
import 'package:mysivi_task/modules/chat_details/services/chat_details_service.dart';
import 'package:mysivi_task/modules/chat_history/provider/chat_history_provider.dart';
import 'package:mysivi_task/modules/chat_history/repository/chat_history_repository.dart';
import '../services/database/local_database_manager.dart';
import '../../modules/chat_users/services/chat_users_local_service.dart';
import '../../modules/chat_users/repositories/chat_users_repository.dart';
import '../../modules/chat_users/providers/chat_users_provider.dart';
import '../../modules/common/providers/bottom_navigation_provider.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerLazySingletonAsync<LocalDatabaseManager>(
    () => LocalDatabaseManager.create(),
  );

  await sl.isReady<LocalDatabaseManager>();

  sl.registerLazySingleton<ApiBaseHelper>(
    () => ApiBaseHelper(),
  );

  sl.registerLazySingleton<ChatUsersLocalService>(
    () => ChatUsersLocalService(sl<LocalDatabaseManager>()),
  );

  sl.registerLazySingleton<ChatDetailsService>(
    () => ChatDetailsService(sl<ApiBaseHelper>()),
  );

  sl.registerLazySingleton<ChatUsersRepository>(
    () => ChatUsersRepository(sl()),
  );

  sl.registerLazySingleton<ChatDetailsRepository>(
    () => ChatDetailsRepository(sl()),
  );

  sl.registerFactory<ChatUsersProvider>(
    () => ChatUsersProvider(sl()),
  );

  sl.registerFactory<ChatHistoryRepository>(
    () => ChatHistoryRepository(),
  );

  sl.registerFactory<BottomNavigationProvider>(
    () => BottomNavigationProvider(),
  );

  sl.registerFactory<ChatDetailsProvider>(
    () => ChatDetailsProvider(sl()),
  );

  sl.registerFactory<ChatHistoryProvider>(
    () => ChatHistoryProvider(sl()),
  );
}