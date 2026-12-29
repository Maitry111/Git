import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class TipsScreen extends StatelessWidget {
  final double? monthlyBudget;
  final DateTime? referenceDate;

  const TipsScreen({
    super.key,
    this.monthlyBudget,
    this.referenceDate,
  });

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final now = referenceDate ?? DateTime.now();

    final tips = DynamicTipsEngine.generateTips(
      txProvider.transactions,
      monthlyBudget: monthlyBudget,
      referenceDate: now,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Financial Tips', style: AppTextStyles.heading),
              const SizedBox(height: 10),
              Text(
                'Insights tailored to your actual spending habits.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 30),
              Expanded(
                child: ListView.builder(
                  itemCount: tips.length,
                  itemBuilder: (context, index) {
                    final tip = tips[index];
                    return Container(
                      key: ValueKey('${tip.title}_$index'),
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lightbulb,
                            color: Colors.amber,
                            size: 30,
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        tip.title,
                                        style: AppTextStyles.bodyMain.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (tip.badge != null) ...[
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          tip.badge!,
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tip.message,
                                  style: AppTextStyles.bodyMain.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExpenseTip {
  final String title;
  final String message;
  final String? badge;

  const ExpenseTip({
    required this.title,
    required this.message,
    this.badge,
  });
}

class DynamicTipsEngine {
  static List<ExpenseTip> generateTips(
    List<Transaction> transactions, {
    double? monthlyBudget,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();

    final monthlyExpenses = transactions
        .where(
          (tx) =>
              tx.type == TransactionType.expense &&
              tx.date.year == now.year &&
              tx.date.month == now.month &&
              tx.amount > 0,
        )
        .toList();

    final monthlyIncome = transactions
        .where(
          (tx) =>
              tx.type == TransactionType.income &&
              tx.date.year == now.year &&
              tx.date.month == now.month &&
              tx.amount > 0,
        )
        .fold(0.0, (sum, tx) => sum + tx.amount);

    if (monthlyExpenses.isEmpty) {
      return const [
        ExpenseTip(
          title: 'Start Tracking',
          message:
              'Log your expenses for this month to unlock personalized insights on your top categories and habits.',
          badge: 'Getting Started',
        ),
        ExpenseTip(
          title: 'Log Your Income Too',
          message:
              'Recording both income and expenses lets us track your savings rate automatically.',
        ),
      ];
    }

    final tips = <ExpenseTip>[];
    final totalsByCategory = <TransactionCategory, double>{};
    double totalSpend = 0;
    double weekendSpend = 0;
    double discretionarySpend = 0;
    Transaction? largestExpense;

    for (final tx in monthlyExpenses) {
      totalsByCategory[tx.category] =
          (totalsByCategory[tx.category] ?? 0) + tx.amount;
      totalSpend += tx.amount;

      if (tx.date.weekday == DateTime.saturday ||
          tx.date.weekday == DateTime.sunday) {
        weekendSpend += tx.amount;
      }

      if (tx.category == TransactionCategory.entertainment ||
          tx.category == TransactionCategory.shopping ||
          tx.category == TransactionCategory.food) {
        discretionarySpend += tx.amount;
      }

      if (largestExpense == null || tx.amount > largestExpense.amount) {
        largestExpense = tx;
      }
    }

    // 1. Top expense category tip (25%+ of monthly spend)
    final sortedCategories = totalsByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topCategory = sortedCategories.first;
    final topSharePct = (topCategory.value / totalSpend) * 100;
    final topLabel = _categoryLabel(topCategory.key);

    if (topSharePct >= 25) {
      tips.add(
        ExpenseTip(
          title: 'High $topLabel Share',
          message:
              '$topLabel accounts for ${topSharePct.toStringAsFixed(0)}% of this month\'s spend (${topCategory.value.toStringAsFixed(0)}). Capping weekly $topLabel spend can free up cash quickly.',
          badge: '${topSharePct.toStringAsFixed(0)}% of spend',
        ),
      );
    }

    // 2. Income vs Expense savings rate (or explicit monthlyBudget)
    final effectiveCap =
        (monthlyBudget != null && monthlyBudget > 0) ? monthlyBudget : monthlyIncome;

    if (effectiveCap > 0) {
      final usedPct = (totalSpend / effectiveCap) * 100;
      final isIncomeCap = monthlyBudget == null || monthlyBudget <= 0;
      final capLabel = isIncomeCap ? 'income' : 'budget';

      if (usedPct >= 100) {
        tips.add(
          ExpenseTip(
            title: isIncomeCap ? 'Spending Exceeds Income' : 'Budget Exceeded',
            message:
                'You have spent ${totalSpend.toStringAsFixed(0)} against ${effectiveCap.toStringAsFixed(0)} in $capLabel (${usedPct.toStringAsFixed(0)}%). Pause non-essential purchases.',
            badge: 'Alert',
          ),
        );
      } else if (usedPct >= 75) {
        tips.add(
          ExpenseTip(
            title: 'High $capLabel Usage',
            message:
                'You have used ${usedPct.toStringAsFixed(0)}% of this month\'s $capLabel (${totalSpend.toStringAsFixed(0)} of ${effectiveCap.toStringAsFixed(0)}). Keep remaining spend to essentials.',
            badge: '${usedPct.toStringAsFixed(0)}% used',
          ),
        );
      } else if (isIncomeCap && usedPct <= 60) {
        final savedPct = 100 - usedPct;
        tips.add(
          ExpenseTip(
            title: 'Strong Savings Rate',
            message:
                'You are saving ${savedPct.toStringAsFixed(0)}% of your monthly income so far (${(effectiveCap - totalSpend).toStringAsFixed(0)} remaining).',
            badge: '${savedPct.toStringAsFixed(0)}% saved',
          ),
        );
      }
    }

    // 3. Weekend spending pattern (35%+ on Sat/Sun)
    final weekendPct = (weekendSpend / totalSpend) * 100;
    if (weekendPct >= 35) {
      tips.add(
        ExpenseTip(
          title: 'Weekend Spike Detected',
          message:
              '${weekendPct.toStringAsFixed(0)}% of your monthly expenses happen on Saturdays and Sundays (${weekendSpend.toStringAsFixed(0)}). Planning weekend outings ahead helps curb impulse buys.',
          badge: 'Pattern',
        ),
      );
    }

    // 4. Lifestyle / discretionary spend (Food + Shopping + Entertainment >= 50%)
    final discretionaryPct = (discretionarySpend / totalSpend) * 100;
    if (discretionaryPct >= 50) {
      tips.add(
        ExpenseTip(
          title: 'Lifestyle Spend Watch',
          message:
              'Food, shopping, and entertainment make up ${discretionaryPct.toStringAsFixed(0)}% of your expenses. Setting a weekly pocket limit for these three keeps savings on track.',
          badge: 'Lifestyle',
        ),
      );
    }

    // 5. Single largest transaction callout (if >= 35% of total spend)
    if (largestExpense != null && monthlyExpenses.length >= 2) {
      final singlePct = (largestExpense.amount / totalSpend) * 100;
      if (singlePct >= 35) {
        tips.add(
          ExpenseTip(
            title: 'Big Purchase Impact',
            message:
                '"${largestExpense.title}" (${largestExpense.amount.toStringAsFixed(0)}) makes up ${singlePct.toStringAsFixed(0)}% of your monthly spend. Space out large buys to keep cash flow steady.',
            badge: _categoryLabel(largestExpense.category),
          ),
        );
      }
    }

    // 6. Fallback tip if fewer than 2 tips triggered
    if (tips.length < 2) {
      tips.add(
        ExpenseTip(
          title: 'Balanced Spending',
          message:
              'Your ${monthlyExpenses.length} expenses this month (${totalSpend.toStringAsFixed(0)} total) are well spread across categories. Keep logging daily to spot trends early.',
          badge: 'On Track',
        ),
      );
    }

    return tips;
  }

  static String _categoryLabel(TransactionCategory category) {
    final name = category.name;
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }
}