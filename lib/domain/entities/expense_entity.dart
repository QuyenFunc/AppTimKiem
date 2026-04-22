class ExpenseNote {
  final String id;
  final double amount;
  final String category;
  final String note;
  final DateTime createdAt;

  ExpenseNote({
    required this.id,
    required this.amount,
    required this.category,
    required this.note,
    required this.createdAt,
  });
}
