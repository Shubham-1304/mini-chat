
class ChatModel {
  final int id;
  final String message;
  final String? time;
  final int? userId;

  ChatModel({required this.id, required this.message, this.time, this.userId,});

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as int,
      message: json['message'] as String,
      time: json['time'] as String,
      userId: json['userId'] as int,
    );
  }

  factory ChatModel.fromDummyApi(Map<String, dynamic> json){
    return ChatModel(
      id: json['id'] as int,
      message: json['body'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'time': time,
      'userId': userId,
    };
  }

  ChatModel copyWith({
    int? id,
    String? message,
    String? time,
    int? userId,
  }) {
    return ChatModel(
      id: id ?? this.id,
      message: message ?? this.message,
      time: time ?? this.time,
      userId: userId ?? this.userId,
    );
  }

}
