

import 'package:flutter/material.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/core/models/chat_history_response_model.dart';
import 'package:mysivi_task/modules/chat_history/repository/chat_history_repository.dart';

class ChatHistoryProvider extends ChangeNotifier {
  ChatHistoryProvider(this._chatHistoryRepository);

  final ChatHistoryRepository _chatHistoryRepository;

  List<ChatHistoryModel> _chats = [];
  List<ChatHistoryModel> get chats => _chats;

  ProviderStatusEnum _fetchChatsStatus = ProviderStatusEnum.initial;
  ProviderStatusEnum get fetchChatsStatus => _fetchChatsStatus;

  String? _fetchChatMessage;
  String? get fetchChatMessage => _fetchChatMessage;

  Future<void> fetchChatHistory() async {
    _fetchChatsStatus = ProviderStatusEnum.loading;
    _fetchChatMessage = null;
    notifyListeners();

    try {
      _chats = await _chatHistoryRepository.getChatHistory(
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

  void clearMessages() {
    _fetchChatMessage = null;
    notifyListeners();
  }
}