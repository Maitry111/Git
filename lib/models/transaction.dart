import 'package:uuid/uuid.dart';

// Defines if the transaction is money coming in or going out
enum TransactionType { income, expense }

// Categories for better organization
enum TransactionCategory {
  food,
  transport,
  entertainment,
  health,
  education,
  shopping,
  salary,
  others,
}

class Transaction {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final TransactionCategory category;

  Transaction({
    String? id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
  }) : id = id ?? const Uuid().v4(); // Automatically generates a unique ID
}