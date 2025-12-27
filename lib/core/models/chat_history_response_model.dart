import 'package:mysivi_task/core/models/user_model.dart';

class ChatHistoryModel {
  final int? id;
  final String message;
  final String time;
  final UserModel user;

  ChatHistoryModel({this.id, required this.user, required this.message, required this.time});

  factory ChatHistoryModel.fromJson(Map<String, dynamic> json) {
    return ChatHistoryModel(
      id: json['id'] as int,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      message: json['message'] as String,
      time: json['time'] as String,

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'message': message,
      'time': time,
    };
  }
}