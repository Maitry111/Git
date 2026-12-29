import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/color_constants.dart';

class BudgetBar extends StatelessWidget {
  const BudgetBar({super.key});

  @override
  Widget build(BuildContext context) {
    final baseBudget = context.watch<AuthProvider>().currentUser?.monthlyBudget;
    final transactions = context.watch<TransactionProvider>().transactions;

    if (baseBudget == null || baseBudget <= 0) return const SizedBox.shrink();

    // Readable colors for both dark and light surfaces.
    final dark = ThemeData.estimateBrightnessForColor(AppColors.surface) ==
        Brightness.dark;
    final textColor = dark ? Colors.white : Colors.black87;
    final subColor = dark ? Colors.white70 : Colors.black54;
    final trackColor =
        dark ? const Color(0x40FFFFFF) : const Color(0x26000000);
    final outlineColor = dark ? Colors.white54 : Colors.black45;
    final good = dark ? Colors.greenAccent : Colors.green.shade700;
    final warn = dark ? Colors.orangeAccent : Colors.orange.shade800;
    final bad = dark ? Colors.redAccent : Colors.red.shade700;

    // Only this month's transactions count, so the bar resets every month.
    final now = DateTime.now();
    final thisMonth = transactions.where(
      (t) => t.date.year == now.year && t.date.month == now.month,
    );

    final spent = thisMonth
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final income = thisMonth
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);

    // Income increases the available budget.
    final available = baseBudget + income;

    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final remaining = (available - spent).clamp(0.0, double.infinity);
    final fraction = (remaining / available).clamp(0.0, 1.0);
    final percentLeft = (fraction * 100).round();
    final color = fraction > 0.5 ? good : (fraction > 0.2 ? warn : bad);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Budget left this month',
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '$percentLeft%',
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: outlineColor, width: 1.2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: fraction),
                duration: const Duration(milliseconds: 400),
                builder: (context, value, child) => LinearProgressIndicator(
                  value: value,
                  minHeight: 14,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${fmt.format(remaining)} left of ${fmt.format(available)}',
            style: TextStyle(
              color: subColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (income > 0) ...[
            const SizedBox(height: 2),
            Text(
              'Budget ${fmt.format(baseBudget)} + Income ${fmt.format(income)}',
              style: TextStyle(color: subColor, fontSize: 12),
            ),
          ],
          if (spent > available) ...[
            const SizedBox(height: 2),
            Text(
              'Over budget by ${fmt.format(spent - available)}',
              style: TextStyle(
                color: bad,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}