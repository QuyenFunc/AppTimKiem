import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class AnalyticsProvider extends ChangeNotifier {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('search_logs');
  
  Map<String, int> _trendingKeywords = {};
  bool _isLoading = false;

  Map<String, int> get trendingKeywords => _trendingKeywords;
  bool get isLoading => _isLoading;

  Future<void> fetchTrendingKeywords() async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final sevenDaysAgo = now - (7 * 24 * 60 * 60 * 1000);

      // Lấy các bản ghi trong 7 ngày qua
      final snapshot = await _dbRef
          .orderByChild('timestamp')
          .startAt(sevenDaysAgo)
          .get();

      if (snapshot.exists) {
        final Map<String, int> counts = {};
        final Map<dynamic, dynamic> logs = snapshot.value as Map;

        logs.forEach((key, value) {
          final query = value['query'] as String;
          counts[query] = (counts[query] ?? 0) + 1;
        });

        // Sắp xếp và lấy Top 10
        final sortedEntries = counts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        
        _trendingKeywords = Map.fromEntries(sortedEntries.take(10));
      } else {
        _trendingKeywords = {};
      }
    } catch (e) {
      debugPrint('Error fetching analytics: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
