class ExpenseItem {
  final String category;
  final double amount;
  final DateTime date;
  final bool isRecurring;

  const ExpenseItem({
    required this.category,
    required this.amount,
    required this.date,
    this.isRecurring = false,
  });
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
    List<ExpenseItem> expenses, {
    double? monthlyBudget,
  }) {
    if (expenses.isEmpty) {
      return const [
        ExpenseTip(
          title: 'Start Tracking',
          message:
              'Log your daily expenses to unlock personalized insights on your top spending categories and habits.',
          badge: 'Getting Started',
        ),
        ExpenseTip(
          title: 'Set a Monthly Target',
          message:
              'Assigning a monthly spending cap helps spot category creep before the month ends.',
        ),
      ];
    }

    final tips = <ExpenseTip>[];
    final totalsByCategory = <String, double>{};
    double totalSpend = 0;
    double recurringSpend = 0;
    double weekendSpend = 0;

    for (final item in expenses) {
      final normalizedCategory = item.category.trim().toLowerCase();
      totalsByCategory[normalizedCategory] =
          (totalsByCategory[normalizedCategory] ?? 0) + item.amount;
      totalSpend += item.amount;

      if (item.isRecurring) {
        recurringSpend += item.amount;
      }
      if (item.date.weekday == DateTime.saturday ||
          item.date.weekday == DateTime.sunday) {
        weekendSpend += item.amount;
      }
    }

    // 1. Dominant category share tip
    final sortedCategories = totalsByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedCategories.isNotEmpty && totalSpend > 0) {
      final top = sortedCategories.first;
      final sharePercent = (top.value / totalSpend) * 100;
      if (sharePercent >= 30) {
        final label = _titleCase(top.key);
        tips.add(
          ExpenseTip(
            title: 'High $label Share',
            message:
                '$label accounts for ${sharePercent.toStringAsFixed(0)}% of your tracked spending (${top.value.toStringAsFixed(0)}). Capping weekly $label spend could free up cash fast.',
            badge: '${sharePercent.toStringAsFixed(0)}% of spend',
          ),
        );
      }
    }

    // 2. Weekend spending pattern tip
    if (totalSpend > 0 && (weekendSpend / totalSpend) >= 0.40) {
      final weekendPct = (weekendSpend / totalSpend) * 100;
      tips.add(
        ExpenseTip(
          title: 'Weekend Spike Detected',
          message:
              '${weekendPct.toStringAsFixed(0)}% of your expenses happen on Saturdays and Sundays. Planning weekend meals or outings ahead can curb impulse buys.',
          badge: 'Pattern',
        ),
      );
    }

    // 3. Fixed / recurring commitments tip
    if (totalSpend > 0 && (recurringSpend / totalSpend) >= 0.50) {
      final fixedPct = (recurringSpend / totalSpend) * 100;
      tips.add(
        ExpenseTip(
          title: 'Heavy Fixed Commitments',
          message:
              'Recurring expenses make up ${fixedPct.toStringAsFixed(0)}% of your total. Review subscriptions and bills once a quarter to trim unused renewals.',
          badge: 'Fixed Costs',
        ),
      );
    }

    // 4. Optional budget pacing tip
    if (monthlyBudget != null && monthlyBudget > 0) {
      final usedPct = (totalSpend / monthlyBudget) * 100;
      if (usedPct >= 80) {
        tips.add(
          ExpenseTip(
            title: 'Approaching Budget Limit',
            message:
                'You have used ${usedPct.toStringAsFixed(0)}% of your ${monthlyBudget.toStringAsFixed(0)} budget. Shift remaining purchases to essentials only.',
            badge: 'Alert',
          ),
        );
      }
    }

    // 5. Fallback general habit tip if few rules triggered
    if (tips.length < 2) {
      tips.add(
        const ExpenseTip(
          title: '24-Hour Rule for Extras',
          message:
              'Wait 24 hours before buying non-essential items above your usual daily average to reduce impulse spending.',
          badge: 'Habit',
        ),
      );
    }

    return tips;
  }

  static String _titleCase(String value) {
    if (value.isEmpty) return value;
    return value
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}