import 'dart:math';

import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/modules/chat_users/services/chat_users_local_service.dart';

class ChatUsersRepository {
  ChatUsersRepository(this._chatUsersLocalService);

  final ChatUsersLocalService _chatUsersLocalService;

  Future<List<UserModel>> getChatUsers() async {
    return await _chatUsersLocalService.getChatUsers();
  }

  String _generateDarkColor() {
    final random = Random();
    final r = random.nextInt(180);
    final g = random.nextInt(180);
    final b = random.nextInt(180);
    return '0xFF${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}';
  }

  Future<void> addUser({required String name}) async {
    final color1 = _generateDarkColor();
    final color2 = _generateDarkColor();
    final gradientColors = "$color1,$color2";
    print("color: $gradientColors");
    await _chatUsersLocalService.addUser(name: name, color: gradientColors);
  }
}

