import 'package:flutter/material.dart';
import 'package:mysivi_task/core/enums/provider_status_enum.dart';
import 'package:mysivi_task/core/models/user_model.dart';
import 'package:mysivi_task/modules/chat_users/repositories/chat_users_repository.dart';

class ChatUsersProvider extends ChangeNotifier {
  ChatUsersProvider(this._chatUsersRepository);

  final ChatUsersRepository _chatUsersRepository;

  List<UserModel> _users = [];
  List<UserModel> get users => _users;

  ProviderStatusEnum _fetchUsersStatus = ProviderStatusEnum.initial;
  ProviderStatusEnum get fetchUsersStatus => _fetchUsersStatus;

  ProviderStatusEnum _addUserStatus = ProviderStatusEnum.initial;
  ProviderStatusEnum get addUserStatus => _addUserStatus;

  String? _fetchUserMessage;
  String? get fetchUserMessage => _fetchUserMessage;

  String? _addUserMessage;
  String? get addUserMessage => _addUserMessage;

  Future<void> fetchChatUsers() async {
    _fetchUsersStatus = ProviderStatusEnum.loading;
    _fetchUserMessage = null;
    _addUserMessage = null;
    notifyListeners();

    try {
      _users = await _chatUsersRepository.getChatUsers();
      _fetchUserMessage = null;
      _fetchUsersStatus = ProviderStatusEnum.success;
    } catch (e) {
      _fetchUserMessage = e.toString();
      _users = [];
      _fetchUsersStatus = ProviderStatusEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> addUser() async {
    _addUserMessage = null;
    notifyListeners();

    try {
      await _chatUsersRepository.addUser(name: "New User ${_users.length + 1}",);
      await fetchChatUsers();
      _addUserMessage = 'User added';
      _addUserStatus = ProviderStatusEnum.success;
    } catch (e) {
      _addUserMessage = e.toString();
      _addUserStatus = ProviderStatusEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void clearMessages() {
    _addUserMessage = null;
    _fetchUserMessage = null;
    notifyListeners();
  }
}

