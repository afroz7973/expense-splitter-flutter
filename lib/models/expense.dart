class Expense {
  final int id;
  final int group;
  final int paidBy;
  final String amount;
  final String category;
  final String description;
  final String createdAt;

  Expense({
    required this.id,
    required this.group,
    required this.paidBy,
    required this.amount,
    required this.category,
    required this.description,
    required this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      group: json['group'],
      paidBy: json['paid_by'],
      amount: json['amount'],
      category: json['category'],
      description: json['description'] ?? '',
      createdAt: json['created_at'],
    );
  }
}
