import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key});

  static const Color _brightIncomeColor = Color(0xFF00E676);
  static const Color _brightExpenseColor = Color(0xFFFF1744);

  // Formats an amount like ₹1234.50 or -₹200.00
  static String _money(double amount) {
    final sign = amount < 0 ? '-' : '';
    return '$sign₹${amount.abs().toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<AuthProvider>().currentUser?.monthlyBudget ?? 0;

    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        // Balance = budget + income - expenses
        final balance = budget + provider.totalIncome - provider.totalExpense;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.cardGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Total Balance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _money(balance),
                style: AppTextStyles.amountLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.26),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatRow(
                      Icons.arrow_downward_rounded,
                      'Income',
                      provider.totalIncome,
                      _brightIncomeColor,
                    ),
                    Container(width: 1, height: 38, color: Colors.white24),
                    _buildStatRow(
                      Icons.arrow_upward_rounded,
                      'Expenses',
                      provider.totalExpense,
                      _brightExpenseColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(
    IconData icon,
    String label,
    double amount,
    Color accentColor,
  ) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: accentColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: accentColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _money(amount),
          style: TextStyle(
            color: accentColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}