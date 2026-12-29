import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/reference_data_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final String transactionId;

  const TransactionDetailsScreen({
    super.key,
    required this.transactionId,
  });

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final refData = context.watch<ReferenceDataProvider>();
    Transaction? matchedTx;
    for (final item in txProvider.transactions) {
      if (item.id == transactionId) {
        matchedTx = item;
        break;
      }
    }

    if (matchedTx == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          title: const Text(
            'Transaction Details',
            style: TextStyle(color: Colors.teal),
          ),
          iconTheme: const IconThemeData(color: Colors.teal),
        ),
        body: Center(
          child: Text(
            'Transaction not found.',
            style: AppTextStyles.bodyMain.copyWith(color: Colors.teal),
          ),
        ),
      );
    }

    final tx = matchedTx;
    final isExpense = tx.type == TransactionType.expense;
    final amountColor = isExpense ? Colors.redAccent : Colors.green;
    final amountPrefix = isExpense ? '-' : '+';

    final sameMonthSameTypeSameCat = txProvider.transactions
        .where(
          (item) =>
              item.type == tx.type &&
              item.category == tx.category &&
              item.date.year == tx.date.year &&
              item.date.month == tx.date.month,
        )
        .toList();

    final categoryMonthlyTotal = sameMonthSameTypeSameCat.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
    final shareOfCategoryPct = categoryMonthlyTotal > 0
        ? (tx.amount / categoryMonthlyTotal) * 100
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.teal),
        title: const Text(
          'Transaction Details',
          style: TextStyle(color: Colors.teal),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_all_outlined, color: Colors.teal),
            tooltip: 'Copy Summary',
            onPressed: () => _copySummary(context, tx),
          ),
          IconButton(
            icon: const Icon(Icons.repeat_rounded, color: Colors.teal),
            tooltip: 'Repeat Today',
            onPressed: () => _repeatTransaction(context, tx),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.teal),
            tooltip: 'Edit',
            onPressed: () => _showEditDialog(context, tx),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context, tx),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Amount & Title Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.teal.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.teal.withValues(alpha: 0.14),
                      child: Icon(
                        _categoryIcon(tx.category),
                        color: Colors.teal,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      tx.title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.heading.copyWith(color: Colors.teal),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$amountPrefix\u2002₹${tx.amount.toStringAsFixed(2)}',
                      style: AppTextStyles.heading.copyWith(
                        color: amountColor,
                        fontSize: 32,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: amountColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isExpense ? 'Expense' : 'Income',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: amountColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Metadata Breakdown Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.teal.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(
                      label: 'Category',
                      value: refData.categoryLabel(tx.category),
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Payment Method',
                      value: refData.paymentMethodLabel(tx.paymentMethod),
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Date',
                      value: _formatDate(tx.date),
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Reference ID',
                      value: tx.id.length > 8
                          ? '${tx.id.substring(0, 8)}...'
                          : tx.id,
                    ),
                    if (tx.note != null && tx.note!.trim().isNotEmpty) ...[
                      const Divider(height: 24),
                      Text(
                        'Note',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tx.note!.trim(),
                        style: AppTextStyles.bodyMain.copyWith(
                          color: Colors.teal,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Category Context Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.teal.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${refData.categoryLabel(tx.category)} Context (${_monthLabel(tx.date)})',
                      style: AppTextStyles.bodyMain.copyWith(
                        color: Colors.teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'This entry is ${shareOfCategoryPct.toStringAsFixed(0)}% of your ₹${categoryMonthlyTotal.toStringAsFixed(2)} ${refData.categoryLabel(tx.category).toLowerCase()} total across ${sameMonthSameTypeSameCat.length} ${sameMonthSameTypeSameCat.length == 1 ? 'entry' : 'entries'} this month.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.teal,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copySummary(BuildContext context, Transaction tx) async {
    final refData = context.read<ReferenceDataProvider>();
    final typeLabel = tx.type == TransactionType.expense ? 'Expense' : 'Income';
    final notePart = (tx.note != null && tx.note!.trim().isNotEmpty)
        ? ' | Note: ${tx.note!.trim()}'
        : '';
    final summary =
        '$typeLabel: ${tx.title} | ₹${tx.amount.toStringAsFixed(2)} | ${refData.categoryLabel(tx.category)} | ${refData.paymentMethodLabel(tx.paymentMethod)} | ${_formatDate(tx.date)}$notePart';
    await Clipboard.setData(ClipboardData(text: summary));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaction summary copied.'),
          backgroundColor: Colors.teal,
        ),
      );
    }
  }

  Future<void> _repeatTransaction(BuildContext context, Transaction tx) async {
    final messenger = ScaffoldMessenger.of(context);
    final duplicated = Transaction(
      title: tx.title,
      amount: tx.amount,
      date: DateTime.now(),
      type: tx.type,
      category: tx.category,
      paymentMethod: tx.paymentMethod,
      note: tx.note,
    );
    final error =
        await context.read<TransactionProvider>().addTransaction(duplicated);
    messenger.showSnackBar(
      SnackBar(
        content: Text(error ?? 'Repeated "${tx.title}" for today.'),
        backgroundColor: error != null ? Colors.redAccent : Colors.teal,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Transaction tx) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Delete Transaction?',
          style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Remove "${tx.title}" permanently?',
          style: const TextStyle(color: Colors.teal),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.teal),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      final error =
          await context.read<TransactionProvider>().deleteTransaction(tx.id);
      if (error != null) {
        messenger.showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
        );
        return;
      }
      if (context.mounted) Navigator.pop(context);
    }
  }

  InputDecoration _buildEditFieldDecoration(String label, {String? prefix}) {
    return InputDecoration(
      labelText: label,
      prefixText: prefix,
      prefixStyle: const TextStyle(color: Colors.teal),
      labelStyle: const TextStyle(color: Colors.teal),
      floatingLabelStyle: const TextStyle(
        color: Colors.teal,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: Colors.teal.withValues(alpha: 0.08),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
      errorStyle: const TextStyle(color: Colors.redAccent),
    );
  }

  Future<void> _showEditDialog(BuildContext context, Transaction tx) async {
    final refData = context.read<ReferenceDataProvider>();
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: tx.title);
    final amountController = TextEditingController(
      text: tx.amount.toStringAsFixed(2),
    );
    final noteController = TextEditingController(text: tx.note ?? '');
    var selectedType = tx.type;
    final initialCategories = refData.categoriesFor(tx.type);
    var selectedCategory = initialCategories.contains(tx.category)
        ? tx.category
        : initialCategories.first;
    final availablePaymentMethods = refData.paymentMethods;
    var selectedPaymentMethod =
        availablePaymentMethods.contains(tx.paymentMethod)
            ? tx.paymentMethod
            : availablePaymentMethods.first;
    var selectedDate = tx.date;

    const tealTextStyle = TextStyle(
      color: Colors.teal,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final dialogMenuColor = Theme.of(ctx).dialogTheme.backgroundColor ??
            Theme.of(ctx).colorScheme.surface;

        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final availableCategories = refData.categoriesFor(selectedType);

            return AlertDialog(
              title: const Text(
                'Edit Transaction',
                style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        style: tealTextStyle,
                        cursorColor: Colors.teal,
                        decoration: _buildEditFieldDecoration('Title'),
                        validator: (val) =>
                            (val == null || val.trim().isEmpty)
                                ? 'Enter a title'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: amountController,
                        style: tealTextStyle,
                        cursorColor: Colors.teal,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _buildEditFieldDecoration(
                          'Amount',
                          prefix: '₹ ',
                        ),
                        validator: (val) {
                          final parsed = double.tryParse(val?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter an amount greater than 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<TransactionType>(
                        initialValue: selectedType,
                        style: tealTextStyle,
                        iconEnabledColor: Colors.teal,
                        dropdownColor: dialogMenuColor,
                        decoration: _buildEditFieldDecoration('Type'),
                        items: TransactionType.values
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(
                                  type == TransactionType.expense
                                      ? 'Expense'
                                      : 'Income',
                                  style: tealTextStyle,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedType = val;
                              // Reset category if it doesn't fit the new type
                              final nextCategories =
                                  refData.categoriesFor(val);
                              if (!nextCategories.contains(selectedCategory)) {
                                selectedCategory = nextCategories.first;
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<TransactionCategory>(
                        // Key makes the list rebuild when the type changes
                        key: ValueKey(
                          '${selectedType.name}-${selectedCategory.name}',
                        ),
                        initialValue: selectedCategory,
                        style: tealTextStyle,
                        iconEnabledColor: Colors.teal,
                        dropdownColor: dialogMenuColor,
                        decoration: _buildEditFieldDecoration(
                          selectedType == TransactionType.expense
                              ? 'Expense Category'
                              : 'Income Category',
                        ),
                        items: availableCategories
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(
                                  refData.categoryLabel(cat),
                                  style: tealTextStyle,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedCategory = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<PaymentMethod>(
                        initialValue: selectedPaymentMethod,
                        style: tealTextStyle,
                        iconEnabledColor: Colors.teal,
                        dropdownColor: dialogMenuColor,
                        decoration: _buildEditFieldDecoration('Payment Method'),
                        items: availablePaymentMethods
                            .map(
                              (method) => DropdownMenuItem(
                                value: method,
                                child: Text(
                                  refData.paymentMethodLabel(method),
                                  style: tealTextStyle,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedPaymentMethod = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: noteController,
                        style: tealTextStyle,
                        cursorColor: Colors.teal,
                        maxLines: 2,
                        decoration: _buildEditFieldDecoration('Note (Optional)'),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Date',
                          style: TextStyle(color: Colors.teal),
                        ),
                        subtitle: Text(
                          _formatDate(selectedDate),
                          style: tealTextStyle,
                        ),
                        trailing: const Icon(
                          Icons.calendar_today_outlined,
                          color: Colors.teal,
                        ),
                        onTap: () async {
                          final isDarkSurface = ThemeData.estimateBrightnessForColor(
                                  AppColors.surface) ==
                              Brightness.dark;
                          final onCalendarSurface =
                              isDarkSurface ? Colors.white : Colors.black87;

                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                            builder: (pickerContext, child) {
                              final baseScheme =
                                  Theme.of(pickerContext).colorScheme;
                              return Theme(
                                data: Theme.of(pickerContext).copyWith(
                                  colorScheme: baseScheme.copyWith(
                                    primary: Colors.teal,
                                    onPrimary: Colors.white,
                                    surface: AppColors.surface,
                                    surfaceContainerHigh: AppColors.surface,
                                    onSurface: onCalendarSurface,
                                    onSurfaceVariant:
                                        onCalendarSurface.withValues(alpha: 0.7),
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.teal,
                                    ),
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setDialogState(() => selectedDate = picked);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.teal),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;

                    final parsedAmount = double.parse(
                      amountController.text.trim(),
                    );
                    final trimmedTitle = titleController.text.trim();
                    final trimmedNote = noteController.text.trim();

                    final updated = Transaction(
                      id: tx.id,
                      title: trimmedTitle,
                      amount: parsedAmount,
                      date: selectedDate,
                      type: selectedType,
                      category: refData
                              .categoriesFor(selectedType)
                              .contains(selectedCategory)
                          ? selectedCategory
                          : refData.categoriesFor(selectedType).first,
                      paymentMethod: selectedPaymentMethod,
                      note: trimmedNote.isEmpty ? null : trimmedNote,
                    );

                    final provider = context.read<TransactionProvider>();
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(ctx);
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      final error = await provider.editTransaction(updated);
                      if (error != null) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(error),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      titleController.dispose();
      amountController.dispose();
      noteController.dispose();
    });
  }

  static String _monthLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  static String _formatDate(DateTime date) {
    return '${date.day} ${_monthLabel(date)}';
  }

  static IconData _categoryIcon(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food:
        return Icons.restaurant_rounded;
      case TransactionCategory.transport:
        return Icons.directions_car_rounded;
      case TransactionCategory.entertainment:
        return Icons.movie_rounded;
      case TransactionCategory.health:
        return Icons.favorite_border_rounded;
      case TransactionCategory.education:
        return Icons.school_rounded;
      case TransactionCategory.shopping:
        return Icons.shopping_bag_rounded;
      case TransactionCategory.salary:
        return Icons.payments_rounded;
      case TransactionCategory.freelance:
        return Icons.laptop_mac_rounded;
      case TransactionCategory.business:
        return Icons.storefront_rounded;
      case TransactionCategory.investment:
        return Icons.trending_up_rounded;
      case TransactionCategory.gift:
        return Icons.card_giftcard_rounded;
      case TransactionCategory.bonus:
        return Icons.star_border_rounded;
      case TransactionCategory.others:
        return Icons.receipt_long_rounded;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(color: Colors.teal),
        ),
        Text(
          value,
          style: AppTextStyles.bodyMain.copyWith(
            color: Colors.teal,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}