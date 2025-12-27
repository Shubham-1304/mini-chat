import 'dart:math';
import 'package:mysivi_task/core/models/chat_history_response_model.dart';
import 'package:mysivi_task/core/models/user_model.dart';

class ChatHistoryRepository {
  ChatHistoryRepository();
  final Random _random = Random();

  String _getRandomTimeForCurrentDate() {
    final now = DateTime.now();
    final randomHour = _random.nextInt(24);
    final randomMinute = _random.nextInt(60);
    
    final randomTime = DateTime(
      now.year,
      now.month,
      now.day,
      randomHour,
      randomMinute,
    );
    
    final hour12 = randomTime.hour > 12 ? randomTime.hour - 12 : (randomTime.hour == 0 ? 12 : randomTime.hour);
    final period = randomTime.hour >= 12 ? 'PM' : 'AM';
    final minuteStr = randomTime.minute.toString().padLeft(2, '0');
    
    return '$hour12:$minuteStr $period';
  }

  String _generateRandomColor() {
    final r = _random.nextInt(180);
    final g = _random.nextInt(180);
    final b = _random.nextInt(180);
    final color1 = '0xFF${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}';
    
    final r2 = _random.nextInt(180);
    final g2 = _random.nextInt(180);
    final b2 = _random.nextInt(180);
    final color2 = '0xFF${r2.toRadixString(16).padLeft(2, '0')}${g2.toRadixString(16).padLeft(2, '0')}${b2.toRadixString(16).padLeft(2, '0')}';
    
    return '$color1,$color2';
  }

  List<ChatHistoryModel> _generateRandomChatHistory({int count = 10}) {
    final randomNames = [
      'John Doe',
      'Jane Smith',
      'Michael Brown',
      'Emily Davis',
      'David Wilson',
      'Sarah Johnson',
      'James Taylor',
      'Emma Martinez',
      'Robert Anderson',
      'Olivia Thomas',
      'William Garcia',
      'Sophia Rodriguez',
      'Daniel Lee',
      'Isabella White',
      'Matthew Harris',
    ];

    final randomMessages = [
      'Hello! How are you?',
      'What are you up to?',
      'That sounds great!',
      'I agree with you',
      'Let me know when you\'re free',
      'Thanks for the update',
      'Can we meet tomorrow?',
      'I\'ll get back to you soon',
      'Have a great day!',
      'See you later',
      'That\'s interesting',
      'I understand',
      'Let\'s discuss this later',
      'Perfect timing!',
      'I appreciate it',
    ];

    return List.generate(
      count,
      (index) => ChatHistoryModel(
        id: _random.nextInt(10000) + 1,
        user: UserModel(
          id: _random.nextInt(20) + 1,
          name: randomNames[_random.nextInt(randomNames.length)],
          color: _generateRandomColor(),
        ),
        message: randomMessages[_random.nextInt(randomMessages.length)],
        time: _getRandomTimeForCurrentDate(),
      ),
    );
  }

  Future<List<ChatHistoryModel>> getChatHistory() async {
    List<ChatHistoryModel> chatHistory = _generateRandomChatHistory(count: 15);
    return chatHistory;
  }
}