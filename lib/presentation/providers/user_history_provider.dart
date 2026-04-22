import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class UserHistoryProvider extends ChangeNotifier {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('search_logs');
  
  String? _lastSearchQuery;
  String? _lastVisitedCategory;
  bool _hasShownIntentPopup = false;
  DateTime? _nextAllowedPopupTime;
  Timer? _inactivityTimer;

  String? get lastSearchQuery => _lastSearchQuery;
  String? get lastVisitedCategory => _lastVisitedCategory;
  bool get hasShownIntentPopup => _hasShownIntentPopup;

  bool get shouldShowPopup {
    if (_lastSearchQuery == null || _hasShownIntentPopup) return false;
    if (_nextAllowedPopupTime != null && DateTime.now().isBefore(_nextAllowedPopupTime!)) return false;
    return true;
  }

  void setLastSearchQuery(String query) {
    if (query.trim().isEmpty) return;
    _lastSearchQuery = query;
    _hasShownIntentPopup = false; 
    logSearch(query);
    
    // Reset inactivity timer
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(minutes: 1), () {
      notifyListeners(); // Trigger popup check after 1 minute of inactivity
    });
    
    notifyListeners();
  }

  Future<void> logSearch(String query) async {
    try {
      await _dbRef.push().set({
        'query': query.toLowerCase().trim(),
        'timestamp': ServerValue.timestamp,
      });
    } catch (e) {
      debugPrint('Error logging search: $e');
    }
  }

  void markPopupAsShown() {
    _hasShownIntentPopup = true;
    notifyListeners();
  }

  void snoozePopup() {
    _nextAllowedPopupTime = DateTime.now().add(const Duration(hours: 1));
    _hasShownIntentPopup = false; // Reset to allow showing again after 1 hour
    notifyListeners();
  }

  void setLastVisitedCategory(String category) {
    _lastVisitedCategory = category;
    notifyListeners();
  }

  void resetIntent() {
    _lastSearchQuery = null;
    _hasShownIntentPopup = false;
    _inactivityTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }
}
