import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/core/services/database/local_database_manager.dart';

class ChatUsersLocalService {
  ChatUsersLocalService(this._localDatabaseManager);

  final LocalDatabaseManager _localDatabaseManager;

  Future<List<UserModel>> getChatUsers() async {
    final users = await _localDatabaseManager.getAllUsers();
    print("users: $users");
    return users.map((user) => UserModel.fromJson(user)).toList();
  }

  Future<void> addUser({required String name, required String color}) async{
    try{
    final details = {"name": name, "color": color};
    await _localDatabaseManager.insertUser(details);
    }catch(e){
      print("Error while adding user: $e");
      throw Exception("User Not Added");
    }

  }
}