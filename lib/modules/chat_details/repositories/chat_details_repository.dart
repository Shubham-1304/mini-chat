import 'dart:math';
import 'package:mysivi_task/core/models/chat_response_model.dart';
import 'package:mysivi_task/core/models/word_meaning_response_model.dart';
import 'package:mysivi_task/modules/chat_details/services/chat_details_service.dart';

class ChatDetailsRepository {
  ChatDetailsRepository(this._chatDetailsService);

  final ChatDetailsService _chatDetailsService;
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

  int _parseTimeToMinutes(String? timeString) {
    if (timeString == null || timeString.isEmpty) {
      return 0;
    }
    
    try {
      final parts = timeString.split(' ');
      if (parts.length != 2) return 0;
      
      final timePart = parts[0];
      final period = parts[1].toUpperCase();
      
      final timeComponents = timePart.split(':');
      if (timeComponents.length != 2) return 0;
      
      int hour = int.parse(timeComponents[0]);
      final minute = int.parse(timeComponents[1]);
      
      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }
      
      return hour * 60 + minute;
    } catch (e) {
      return 0;
    }
  }

  Future<List<ChatModel>> getChats({required int userId}) async {
    List<ChatModel> chats = [];
    final receivedChats = await _chatDetailsService.getChatsReceived(userId: userId);
    print("received chats: ${receivedChats.length}");
    chats = receivedChats.map((chat) => chat.copyWith(time: _getRandomTimeForCurrentDate(), userId: userId)).toList();
    chats.addAll(getRandomChatModels(count: 10));
    print("total chats: ${chats.length}");
    
    chats.sort((a, b) {
      final timeA = _parseTimeToMinutes(a.time);
      final timeB = _parseTimeToMinutes(b.time);
      return timeA.compareTo(timeB);
    });
    
    return chats;
  }

  List<ChatModel> getRandomChatModels({int count = 10}) {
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
      'No problem at all',
      'Sounds good to me',
      'Looking forward to it',
      'Take care!',
      'Talk to you soon',
    ];

    return List.generate(
      count,
      (index) => ChatModel(
        id: _random.nextInt(10000) + 1,
        message: randomMessages[_random.nextInt(randomMessages.length)],
        time: _getRandomTimeForCurrentDate(),
      ),
    );
  }

  Future<List<WordMeaningResponse>> getWordMeaning({required String word}) async {
    final wordMeaning = await _chatDetailsService.getWordMeaning(word: word);
    return wordMeaning;
  }

  
}