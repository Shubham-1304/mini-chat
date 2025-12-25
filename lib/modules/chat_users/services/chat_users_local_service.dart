import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/core/services/database/local_database_manager.dart';

class ChatUsersLocalService {
  ChatUsersLocalService(this._localDatabaseManager);

  final LocalDatabaseManager _localDatabaseManager;

  Future<List<UserModel>> getChatUsers() async {
    final users = await _localDatabaseManager.getAllUsers();
    return users.map((user) => UserModel.fromJson(user)).toList();
  }
}