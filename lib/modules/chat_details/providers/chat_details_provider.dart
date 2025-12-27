import 'package:flutter/material.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/core/models/chat_response_model.dart';
import 'package:mysivi_task/core/models/word_meaning_response_model.dart';
import 'package:mysivi_task/modules/chat_details/repositories/chat_details_repository.dart';

class ChatDetailsProvider extends ChangeNotifier {
  ChatDetailsProvider(this._chatDetailsReChatDetailsRepository);

  final ChatDetailsRepository _chatDetailsReChatDetailsRepository;

  List<ChatModel> _chats = [];
  List<ChatModel> get chats => _chats;

  WordMeaningResponse? _meanings;
  WordMeaningResponse? get meanings => _meanings;

  ProviderStatusEnum _fetchWordMeaningStatus = ProviderStatusEnum.initial;
  ProviderStatusEnum get fetchWordMeaningStatus => _fetchWordMeaningStatus;

  String? _fetchWordMeaningMessage;
  String? get fetchWordMeaningMessage => _fetchWordMeaningMessage;

  ProviderStatusEnum _fetchChatsStatus = ProviderStatusEnum.initial;
  ProviderStatusEnum get fetchChatsStatus => _fetchChatsStatus;

  String? _fetchChatMessage;
  String? get fetchChatMessage => _fetchChatMessage;

  Future<void> fetchChats({required int userId}) async {
    _fetchChatsStatus = ProviderStatusEnum.loading;
    _fetchChatMessage = null;
    notifyListeners();

    try {
      _chats = await _chatDetailsReChatDetailsRepository.getChats(
        userId: userId,
      );
      _fetchChatMessage = null;
      _fetchChatsStatus = ProviderStatusEnum.success;
    } catch (e) {
      _fetchChatMessage = e.toString();
      _chats = [];
      _fetchChatsStatus = ProviderStatusEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchWordMeaning({required String word}) async {
    _fetchWordMeaningStatus = ProviderStatusEnum.loading;
    _fetchWordMeaningMessage = null;
    notifyListeners();
    try {
      final wordMeanings = await _chatDetailsReChatDetailsRepository.getWordMeaning(
        word: word,
      );
      _meanings = wordMeanings[0];
      _fetchWordMeaningMessage = null;
      _fetchWordMeaningStatus = ProviderStatusEnum.success;
    } catch (e) {
      _fetchWordMeaningMessage = 'No definition found for $word';
      _meanings = null;
      _fetchWordMeaningStatus = ProviderStatusEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void clearMessages() {
    _fetchChatMessage = null;
    _fetchWordMeaningMessage = null;
    notifyListeners();
  }
}
