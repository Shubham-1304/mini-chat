import 'package:flutter/material.dart';

class BottomNavigationProvider extends ChangeNotifier {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  ScrollController? _userListController;
  ScrollController? _chatHistoryController;

  ScrollController? get userListController => _userListController;
  ScrollController? get chatHistoryController => _chatHistoryController;

  void setUserListController(ScrollController controller) {
    _userListController = controller;
    notifyListeners();
  }

  void setChatHistoryController(ScrollController controller) {
    _chatHistoryController = controller;
    notifyListeners();
  }

  void setIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  void resetToHome() {
    setIndex(0);
  }
}

