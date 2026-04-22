import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../domain/entities/expense_entity.dart';

class ExpenseProvider extends ChangeNotifier {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('expenses');
  List<ExpenseNote> _expenses = [];
  String? _currentUserId;

  List<ExpenseNote> get expenses => _expenses;

  double get totalSpending => _expenses.fold(0, (sum, e) => sum + e.amount);

  void setUser(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      if (userId != null) {
        fetchExpenses();
      } else {
        _expenses = [];
        notifyListeners();
      }
    }
  }

  Future<void> fetchExpenses() async {
    if (_currentUserId == null) return;

    try {
      final snapshot = await _dbRef.child(_currentUserId!).get();
      if (snapshot.exists) {
        final Map<dynamic, dynamic> data = snapshot.value as Map;
        final List<ExpenseNote> loadedExpenses = [];
        
        data.forEach((key, value) {
          loadedExpenses.add(ExpenseNote(
            id: key,
            amount: (value['amount'] as num).toDouble(),
            category: value['category'],
            note: value['note'],
            createdAt: DateTime.parse(value['createdAt']),
          ));
        });

        _expenses = loadedExpenses..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      } else {
        _expenses = [];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching expenses: $e');
    }
  }

  Future<void> addExpense(double amount, String category, String note) async {
    if (_currentUserId == null) return;

    final newExpenseRef = _dbRef.child(_currentUserId!).push();
    final expense = ExpenseNote(
      id: newExpenseRef.key!,
      amount: amount,
      category: category,
      note: note,
      createdAt: DateTime.now(),
    );

    try {
      await newExpenseRef.set({
        'amount': expense.amount,
        'category': expense.category,
        'note': expense.note,
        'createdAt': expense.createdAt.toIso8601String(),
      });
      
      _expenses.insert(0, expense);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding expense: $e');
    }
  }

  void clearExpenses() {
    _expenses = [];
    _currentUserId = null;
    notifyListeners();
  }
}
