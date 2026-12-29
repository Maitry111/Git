import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;
import '../models/transaction.dart';

/// Loads `payment_methods` and `categories` lookup tables from Supabase.
/// Falls back to the built-in enum defaults if the tables are empty or unreachable.
class ReferenceDataProvider with ChangeNotifier {
  final _client = Supabase.instance.client;
  StreamSubscription<dynamic>? _authSub;

  static const List<PaymentMethod> _defaultPaymentMethods = PaymentMethod.values;

  static const List<TransactionCategory> _defaultExpenseCategories = [
    TransactionCategory.food,
    TransactionCategory.transport,
    TransactionCategory.entertainment,
    TransactionCategory.health,
    TransactionCategory.education,
    TransactionCategory.shopping,
    TransactionCategory.others,
  ];

  static const List<TransactionCategory> _defaultIncomeCategories = [
    TransactionCategory.salary,
    TransactionCategory.freelance,
    TransactionCategory.business,
    TransactionCategory.investment,
    TransactionCategory.gift,
    TransactionCategory.bonus,
    TransactionCategory.others,
  ];

  List<PaymentMethod> _paymentMethods = [..._defaultPaymentMethods];
  List<TransactionCategory> _expenseCategories = [..._defaultExpenseCategories];
  List<TransactionCategory> _incomeCategories = [..._defaultIncomeCategories];

  final Map<PaymentMethod, String> _paymentMethodLabels = {};
  final Map<TransactionCategory, String> _categoryLabels = {};

  bool _isLoaded = false;
  bool _isLoading = false;
  String? _loadedForUserId;
  String? lastError;

  ReferenceDataProvider() {
    _loadedForUserId = _client.auth.currentUser?.id;
    loadReferenceData();
    _authSub = _client.auth.onAuthStateChange.listen((data) {
      final newUserId = data.session?.user.id;
      if (newUserId != _loadedForUserId) {
        _loadedForUserId = newUserId;
        if (newUserId != null) {
          loadReferenceData();
        }
      }
    });
  }

  bool get isLoaded => _isLoaded;
  bool get isLoading => _isLoading;

  List<PaymentMethod> get paymentMethods =>
      _paymentMethods.isNotEmpty ? [..._paymentMethods] : [..._defaultPaymentMethods];

  List<TransactionCategory> categoriesFor(TransactionType type) {
    final list =
        type == TransactionType.expense ? _expenseCategories : _incomeCategories;
    if (list.isNotEmpty) return [...list];
    return type == TransactionType.expense
        ? [..._defaultExpenseCategories]
        : [..._defaultIncomeCategories];
  }

  String paymentMethodLabel(PaymentMethod method) {
    final remote = _paymentMethodLabels[method];
    if (remote != null && remote.trim().isNotEmpty) return remote;
    if (method == PaymentMethod.upi) return 'UPI';
    return _formatEnumName(method.name);
  }

  String categoryLabel(TransactionCategory category) {
    final remote = _categoryLabels[category];
    if (remote != null && remote.trim().isNotEmpty) return remote;
    return _formatEnumName(category.name);
  }

  Future<void> loadReferenceData() async {
    if (_isLoading) return;
    _isLoading = true;
    final errors = <String>[];

    try {
      final rows = await _client
          .from('payment_methods')
          .select('code, label, is_active')
          .eq('is_active', true);

      final parsedMethods = <PaymentMethod>[];
      final parsedLabels = <PaymentMethod, String>{};

      for (final row in rows) {
        final code = (row['code'] as String?)?.trim().toLowerCase();
        final label = (row['label'] as String?)?.trim();
        final method = _matchPaymentMethod(code);
        if (method != null) {
          if (!parsedMethods.contains(method)) {
            parsedMethods.add(method);
          }
          if (label != null && label.isNotEmpty) {
            parsedLabels[method] = label;
          }
        }
      }

      if (parsedMethods.isNotEmpty) {
        _paymentMethods = parsedMethods;
        _paymentMethodLabels
          ..clear()
          ..addAll(parsedLabels);
      }
    } catch (e) {
      errors.add('payment_methods: $e');
      debugPrint('Could not load payment_methods: $e');
    }

    try {
      final rows = await _client
          .from('categories')
          .select('code, label, type');

      final expenseList = <TransactionCategory>[];
      final incomeList = <TransactionCategory>[];
      final parsedLabels = <TransactionCategory, String>{};

      for (final row in rows) {
        final code = (row['code'] as String?)?.trim().toLowerCase();
        final label = (row['label'] as String?)?.trim();
        final type = (row['type'] as String?)?.trim().toLowerCase();
        final category = _matchCategory(code);
        if (category == null) continue;

        if (label != null && label.isNotEmpty) {
          parsedLabels[category] = label;
        }
        if (type == 'expense' || type == 'both') {
          if (!expenseList.contains(category)) expenseList.add(category);
        }
        if (type == 'income' || type == 'both') {
          if (!incomeList.contains(category)) incomeList.add(category);
        }
      }

      if (expenseList.isNotEmpty) _expenseCategories = expenseList;
      if (incomeList.isNotEmpty) _incomeCategories = incomeList;
      if (parsedLabels.isNotEmpty) {
        _categoryLabels
          ..clear()
          ..addAll(parsedLabels);
      }
    } catch (e) {
      errors.add('categories: $e');
      debugPrint('Could not load categories: $e');
    }

    lastError = errors.isEmpty ? null : errors.join(' | ');
    _isLoading = false;
    _isLoaded = true;
    notifyListeners();
  }

  static PaymentMethod? _matchPaymentMethod(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final m in PaymentMethod.values) {
      if (m.name.toLowerCase() == code) return m;
    }
    return null;
  }

  static TransactionCategory? _matchCategory(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final c in TransactionCategory.values) {
      if (c.name.toLowerCase() == code) return c;
    }
    return null;
  }

  static String _formatEnumName(String rawName) {
    final spaced = rawName.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (match) => '${match.group(1)} ${match.group(2)}',
    );
    return spaced
        .split(RegExp(r'[_\s]+'))
        .where((part) => part.isNotEmpty)
        .map(
          (part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
