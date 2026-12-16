import 'package:material_ui/material_ui.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';

class TransactionProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final List<Transaction> _transactions = [];
  bool _isLoaded = false;

  TransactionProvider() {
    loadTransactions();
  }

  List<Transaction> get transactions => [..._transactions];
  bool get isLoaded => _isLoaded;

  double get totalBalance => totalIncome - totalExpense;

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, item) => sum + item.amount);

  Future<void> loadTransactions() async {
    final saved = await _storageService.loadTransactions();
    _transactions
      ..clear()
      ..addAll(saved);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storageService.saveTransactions(_transactions);
  }

  void addTransaction(Transaction tx) {
    _transactions.insert(0, tx);
    notifyListeners();
    _persist();
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();
    _persist();
  }

  void editTransaction(Transaction updatedTx) {
    final index = _transactions.indexWhere((tx) => tx.id == updatedTx.id);
    if (index >= 0) {
      _transactions[index] = updatedTx;
      notifyListeners();
      _persist();
    }
  }
}