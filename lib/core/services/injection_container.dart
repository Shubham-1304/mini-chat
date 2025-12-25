import 'package:get_it/get_it.dart';
import '../services/database/local_database_manager.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerLazySingleton<LocalDatabaseManager>(() => LocalDatabaseManager.instance);
}