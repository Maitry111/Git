import 'package:material_ui/material_ui.dart';
import '../models/transaction.dart';

class CategoryUtils {
  static IconData getIcon(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food: return Icons.restaurant;
      case TransactionCategory.transport: return Icons.directions_bus;
      case TransactionCategory.entertainment: return Icons.movie;
      case TransactionCategory.health: return Icons.medical_services;
      case TransactionCategory.education: return Icons.school;
      case TransactionCategory.shopping: return Icons.shopping_bag;
      case TransactionCategory.salary: return Icons.payments;
      case TransactionCategory.others: return Icons.more_horiz;
    }
  }

  static Color getColor(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food: return Colors.orange;
      case TransactionCategory.transport: return Colors.blue;
      case TransactionCategory.entertainment: return Colors.purple;
      case TransactionCategory.health: return Colors.red;
      case TransactionCategory.education: return Colors.indigo;
      case TransactionCategory.shopping: return Colors.pink;
      case TransactionCategory.salary: return Colors.green;
      case TransactionCategory.others: return Colors.grey;
    }
  }
}