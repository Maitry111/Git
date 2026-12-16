import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../utils/category_icons.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';
import '../widgets/edit_transaction_dialog.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final String transactionId;

  const TransactionDetailsScreen({
    super.key,
    required this.transactionId,
  });

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final month = months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    return '$month $day, ${date.year}';
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  Future<void> _openEditDialog(
    BuildContext context,
    Transaction transaction,
  ) async {
    await showDialog<Transaction>(
      context: context,
      builder: (_) => EditTransactionDialog(transaction: transaction),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Transaction transaction,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Transaction', style: AppTextStyles.subHeading),
        content: Text(
          'Remove "${transaction.title}" from your transactions?',
          style: AppTextStyles.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      context.read<TransactionProvider>().deleteTransaction(transaction.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final tx = provider.transactions
            .where((item) => item.id == transactionId)
            .firstOrNull;

        if (tx == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.textMain,
              title: const Text('Transaction Details'),
            ),
            body: const Center(
              child: Text('Transaction not found.', style: AppTextStyles.bodySmall),
            ),
          );
        }

        final isIncome = tx.type == TransactionType.income;
        final amountColor = isIncome ? AppColors.income : AppColors.expense;
        final sign = isIncome ? '+' : '-';
        final categoryColor = CategoryUtils.getColor(tx.category);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textMain,
            title: const Text('Transaction Details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit),
                onPressed: () => _openEditDialog(context, tx),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline, color: AppColors.expense),
                onPressed: () => _confirmDelete(context, tx),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            CategoryUtils.getIcon(tx.category),
                            color: categoryColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '$sign\$${tx.amount.toStringAsFixed(2)}',
                          style: AppTextStyles.amountLarge.copyWith(color: amountColor),
                        ),
                        const SizedBox(height: 6),
                        Text(tx.title, style: AppTextStyles.subHeading),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          label: 'Type',
                          value: _capitalize(tx.type.name),
                          valueColor: amountColor,
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          label: 'Category',
                          value: _capitalize(tx.category.name),
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          label: 'Date',
                          value: _formatDate(tx.date),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Text(
          value,
          style: AppTextStyles.bodyMain.copyWith(
            color: valueColor ?? AppColors.textMain,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}