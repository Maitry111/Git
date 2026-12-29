import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import 'transaction_item.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final transactions = provider.transactions;

    if (!provider.isLoaded && provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (provider.lastError != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.redAccent.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.lastError!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.redAccent,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => provider.loadTransactions(),
                  child: Text(
                    'Retry',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        if (transactions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: Colors.white12,
                  ),
                  const SizedBox(height: 16),
                  Text('No transactions yet', style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            physics:
                const NeverScrollableScrollPhysics(), // Let the main screen scroll
            shrinkWrap: true,
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              return TransactionItem(
                transaction: transactions[index],
                onDelete: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final error = await provider
                      .deleteTransaction(transactions[index].id);
                  if (error != null) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(error),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                },
              );
            },
          ),
      ],
    );
  }
}