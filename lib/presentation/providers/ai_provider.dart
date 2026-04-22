import 'package:flutter/material.dart';
import '../../domain/entities/restaurant_entity.dart';

class AiProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _messages = [
    {'role': 'ai', 'content': 'Chào bạn! Mình có thể giúp gì cho bạn hôm nay? Ví dụ: "Tìm quán lẩu Thái ngon rẻ có chỗ đỗ ô tô"'}
  ];
  final List<Map<String, String>> _chatHistory = [];
  List<RestaurantEntity> _recommendedRestaurants = [];

  List<Map<String, dynamic>> get messages => _messages;
  List<Map<String, String>> get chatHistory => _chatHistory;
  List<RestaurantEntity> get recommendedRestaurants => _recommendedRestaurants;

  void addMessage(Map<String, dynamic> msg) {
    _messages.add(msg);
    notifyListeners();
  }

  void updateHistory(Map<String, String> historyEntry) {
    _chatHistory.add(historyEntry);
    notifyListeners();
  }

  void setRecommendations(List<RestaurantEntity> restaurants) {
    _recommendedRestaurants = restaurants;
    notifyListeners();
  }

  void clearHistory() {
    _messages.clear();
    _messages.add({'role': 'ai', 'content': 'Chào bạn! Mình có thể giúp gì cho bạn hôm nay?'});
    _chatHistory.clear();
    _recommendedRestaurants = [];
    notifyListeners();
  }
}
