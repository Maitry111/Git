import 'package:material_ui/material_ui.dart';
import '../models/transaction.dart';

class CategoryUtils {
  static IconData getIcon(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food:
        return Icons.restaurant;
      case TransactionCategory.transport:
        return Icons.directions_bus;
      case TransactionCategory.entertainment:
        return Icons.movie;
      case TransactionCategory.health:
        return Icons.medical_services;
      case TransactionCategory.education:
        return Icons.school;
      case TransactionCategory.shopping:
        return Icons.shopping_bag;
      case TransactionCategory.salary:
        return Icons.payments;
      case TransactionCategory.freelance:
        return Icons.laptop_mac;
      case TransactionCategory.business:
        return Icons.business_center;
      case TransactionCategory.investment:
        return Icons.trending_up;
      case TransactionCategory.gift:
        return Icons.card_giftcard;
      case TransactionCategory.bonus:
        return Icons.star;
      case TransactionCategory.others:
        return Icons.more_horiz;
    }
  }

  static Color getColor(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food:
        return Colors.orange;
      case TransactionCategory.transport:
        return Colors.blue;
      case TransactionCategory.entertainment:
        return Colors.purple;
      case TransactionCategory.health:
        return Colors.red;
      case TransactionCategory.education:
        return Colors.indigo;
      case TransactionCategory.shopping:
        return Colors.pink;
      case TransactionCategory.salary:
        return Colors.green;
      case TransactionCategory.freelance:
        return Colors.teal;
      case TransactionCategory.business:
        return Colors.cyan;
      case TransactionCategory.investment:
        return Colors.lightGreen;
      case TransactionCategory.gift:
        return Colors.amber;
      case TransactionCategory.bonus:
        return Colors.deepOrange;
      case TransactionCategory.others:
        return Colors.grey;
    }
  }
}