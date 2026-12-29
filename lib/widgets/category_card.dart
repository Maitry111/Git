import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/reference_data_provider.dart';
import '../utils/category_icons.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class CategoryCard extends StatelessWidget {
  final TransactionCategory category;
  final double amount;
  final double percentage;
  final VoidCallback? onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.amount,
    this.percentage = 0.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = CategoryUtils.getColor(category);
    final categoryLabel =
        context.watch<ReferenceDataProvider>().categoryLabel(category);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                CategoryUtils.getIcon(category),
                color: categoryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(categoryLabel, style: AppTextStyles.bodyMain),
                  const SizedBox(height: 4),
                  Text(
                    '${(percentage * 100).toStringAsFixed(1)}% of total',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: AppTextStyles.subHeading,
            ),
          ],
        ),
      ),
    );
  }
}