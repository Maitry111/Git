import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  final _client = Supabase.instance.client;
  final List<Transaction> _transactions = [];
  StreamSubscription<dynamic>? _authSub;

  bool _isLoaded = false;
  bool _isLoading = false;
  String? _loadedForUserId;
  String? lastError;

  TransactionProvider() {
    _handleUser(_client.auth.currentUser?.id);
    _authSub = _client.auth.onAuthStateChange.listen(
      (data) => _handleUser(data.session?.user.id),
    );
  }

  List<Transaction> get transactions => [..._transactions];
  bool get isLoaded => _isLoaded;
  bool get isLoading => _isLoading;

  void clearError() {
    if (lastError == null) return;
    lastError = null;
    notifyListeners();
  }

  double get totalBalance => totalIncome - totalExpense;

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, item) => sum + item.amount);

  // Load data when a user logs in, clear it when they log out.
  void _handleUser(String? userId) {
    if (userId == _loadedForUserId) return;
    _loadedForUserId = userId;

    if (userId == null) {
      _transactions.clear();
      lastError = null;
      _isLoading = false;
      _isLoaded = true;
      notifyListeners();
    } else {
      loadTransactions();
    }
  }

  Future<void> loadTransactions() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final rows = await _client
          .from('transactions')
          .select()
          .order('date', ascending: false);

      // Guard against logout/account switch while the request was in flight.
      if (_client.auth.currentUser?.id != userId) return;

      _transactions
        ..clear()
        ..addAll(rows.map(_fromRow));
      lastError = null;
    } catch (e) {
      lastError = 'Could not load transactions: $e';
      debugPrint(lastError);
    }
    _isLoading = false;
    _isLoaded = true;
    notifyListeners();
  }

  Future<String?> addTransaction(Transaction tx) async {
    _transactions.insert(0, tx);
    notifyListeners();

    try {
      await _client.from('transactions').insert(_toRow(tx));
      lastError = null;
      return null;
    } catch (e) {
      _transactions.removeWhere((t) => t.id == tx.id);
      lastError = 'Could not save transaction: $e';
      debugPrint(lastError);
      notifyListeners();
      return lastError;
    }
  }

  Future<String?> deleteTransaction(String id) async {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index < 0) return null;
    final removed = _transactions.removeAt(index);
    notifyListeners();

    try {
      await _client.from('transactions').delete().eq('id', id);
      lastError = null;
      return null;
    } catch (e) {
      _transactions.insert(index.clamp(0, _transactions.length), removed);
      lastError = 'Could not delete transaction: $e';
      debugPrint(lastError);
      notifyListeners();
      return lastError;
    }
  }

  Future<String?> editTransaction(Transaction updatedTx) async {
    final index = _transactions.indexWhere((t) => t.id == updatedTx.id);
    if (index < 0) return null;
    final old = _transactions[index];
    _transactions[index] = updatedTx;
    notifyListeners();

    try {
      await _client
          .from('transactions')
          .update(_toRow(updatedTx, includeId: false))
          .eq('id', updatedTx.id);
      lastError = null;
      return null;
    } catch (e) {
      final i = _transactions.indexWhere((t) => t.id == updatedTx.id);
      if (i >= 0) _transactions[i] = old;
      lastError = 'Could not update transaction: $e';
      debugPrint(lastError);
      notifyListeners();
      return lastError;
    }
  }

  Map<String, dynamic> _toRow(Transaction t, {bool includeId = true}) {
    return {
      if (includeId) 'id': t.id,
      'title': t.title,
      'amount': t.amount,
      'date': t.date.toUtc().toIso8601String(),
      'type': t.type.name,
      'category': t.category.name,
      'payment_method': t.paymentMethod.name,
      'note': t.note,
    };
  }

  Transaction _fromRow(Map<String, dynamic> m) {
    return Transaction(
      id: m['id'] as String,
      title: (m['title'] as String?) ?? '',
      amount: (m['amount'] as num).toDouble(),
      date: DateTime.parse(m['date'] as String).toLocal(),
      type: TransactionType.values.firstWhere(
        (t) => t.name == m['type'],
        orElse: () => TransactionType.expense,
      ),
      category: TransactionCategory.values.firstWhere(
        (c) => c.name == m['category'],
        orElse: () => TransactionCategory.others,
      ),
      paymentMethod: PaymentMethod.values.firstWhere(
        (p) => p.name == m['payment_method'],
        orElse: () => PaymentMethod.upi,
      ),
      note: m['note'] as String?,
    );
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}