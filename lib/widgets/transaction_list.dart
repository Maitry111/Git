import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import 'transaction_item.dart';
import '../utils/text_styles.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final transactions = provider.transactions;

    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.white12),
            const SizedBox(height: 16),
            Text('No transactions yet', style: AppTextStyles.bodySmall),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(), // Let the main screen scroll
      shrinkWrap: true,
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        return TransactionItem(
          transaction: transactions[index],
          onDelete: () => provider.deleteTransaction(transactions[index].id),
        );
      },
    );
  }
}