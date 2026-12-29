import 'package:uuid/uuid.dart';

// Defines if the transaction is money coming in or going out
enum TransactionType { income, expense }

// Payment methods supported by transactions
enum PaymentMethod {
  upi,
  cash,
  card,
  bank,
}

// Categories for better organization
enum TransactionCategory {
  // Expense categories
  food,
  transport,
  entertainment,
  health,
  education,
  shopping,

  // Income categories
  salary,
  freelance,
  business,
  investment,
  gift,
  bonus,

  // Shared / fallback
  others,
}

class Transaction {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final TransactionCategory category;
  final PaymentMethod paymentMethod;
  final String? note;

  Transaction({
    String? id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
    this.paymentMethod = PaymentMethod.upi,
    this.note,
  }) : id = id ?? const Uuid().v4();
}