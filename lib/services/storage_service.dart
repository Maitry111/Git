import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class StorageService {
  static const String _transactionsKey = 'saved_transactions_v1';

  Future<void> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      transactions.map(_transactionToMap).toList(),
    );
    await prefs.setString(_transactionsKey, encoded);
  }

  Future<List<Transaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_transactionsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => _transactionFromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> clearTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_transactionsKey);
  }

  Map<String, dynamic> _transactionToMap(Transaction tx) {
    return {
      'id': tx.id,
      'title': tx.title,
      'amount': tx.amount,
      'date': tx.date.toIso8601String(),
      'type': tx.type.name,
      'category': tx.category.name,
    };
  }

  Transaction _transactionFromMap(Map<String, dynamic> map) {
    final typeName = map['type'] as String?;
    final categoryName = map['category'] as String?;

    return Transaction(
      id: map['id'] as String?,
      title: (map['title'] as String?) ?? '',
      amount: ((map['amount'] as num?) ?? 0).toDouble(),
      date: DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => TransactionType.expense,
      ),
      category: TransactionCategory.values.firstWhere(
        (e) => e.name == categoryName,
        orElse: () => TransactionCategory.others,
      ),
    );
  }
}