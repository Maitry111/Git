import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/reference_data_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';
import '../utils/category_icons.dart';
import '../widgets/add_transaction_dialog.dart';
import '../widgets/category_card.dart';
import '../widgets/chart_bar.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 198, 241, 239),
      body: SafeArea(
        child: Consumer2<TransactionProvider, ReferenceDataProvider>(
          builder: (context, provider, refData, child) {
            final categoryTotals = _calculateCategoryTotals(provider);
            final hasExpenses = categoryTotals.isNotEmpty;
            final totalExpenses = provider.totalExpense;

            final sortedEntries = categoryTotals.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));
            final maxCategoryAmount = sortedEntries.isNotEmpty
                ? sortedEntries.first.value
                : 0.0;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Statistics', style: AppTextStyles.heading),
                const SizedBox(height: 24),
                Container(
                  height: 260,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: !hasExpenses
                      ? _buildEmptyState(context)
                      : PieChart(
                          PieChartData(
                            sections: _getSections(sortedEntries),
                            centerSpaceRadius: 56,
                            sectionsSpace: 4,
                          ),
                        ),
                ),
                if (hasExpenses) ...[
                  const SizedBox(height: 28),
                  Text('Top Spending Bars', style: AppTextStyles.subHeading),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: sortedEntries.take(6).map((entry) {
                        final pctOfMax = maxCategoryAmount > 0
                            ? entry.value / maxCategoryAmount
                            : 0.0;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: ChartBar(
                              label: refData.categoryLabel(entry.key),
                              spendingAmount: entry.value,
                              spendingPctOfMax: pctOfMax,
                              barColor: CategoryUtils.getColor(entry.key),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('Category Breakdown', style: AppTextStyles.subHeading),
                  const SizedBox(height: 12),
                  ...sortedEntries.map((entry) {
                    final percentage = totalExpenses > 0
                        ? entry.value / totalExpenses
                        : 0.0;
                    return CategoryCard(
                      category: entry.key,
                      amount: entry.value,
                      percentage: percentage,
                    );
                  }),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Add expenses to see stats',
            style: TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: AppColors.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => const AddTransactionDialog(),
              );
            },
            icon: const Icon(Icons.add, color: Colors.white, size: 18),
            label: const Text(
              'Add Expense',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _getSections(
    List<MapEntry<TransactionCategory, double>> sortedEntries,
  ) {
    return sortedEntries.map((entry) {
      return PieChartSectionData(
        color: CategoryUtils.getColor(entry.key),
        value: entry.value,
        title: '',
        radius: 30,
      );
    }).toList();
  }

  Map<TransactionCategory, double> _calculateCategoryTotals(
    TransactionProvider provider,
  ) {
    final Map<TransactionCategory, double> totals = {};
    for (final tx in provider.transactions) {
      if (tx.type == TransactionType.expense && tx.amount > 0) {
        totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount;
      }
    }
    return totals;
  }
}