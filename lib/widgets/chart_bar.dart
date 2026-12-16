import 'package:material_ui/material_ui.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class ChartBar extends StatelessWidget {
  final String label;
  final double spendingAmount;
  final double spendingPctOfMax;
  final Color? barColor;

  const ChartBar({
    super.key,
    required this.label,
    required this.spendingAmount,
    required this.spendingPctOfMax,
    this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final clampedPct = spendingPctOfMax.isNaN
        ? 0.0
        : spendingPctOfMax.clamp(0.0, 1.0);
    final activeColor = barColor ?? AppColors.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 20,
          child: FittedBox(
            child: Text(
              '\$${spendingAmount.toStringAsFixed(0)}',
              style: AppTextStyles.bodySmall,
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 90,
          width: 14,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(
                    color: AppColors.textSecondary.withValues(alpha: 0.35),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              FractionallySizedBox(
                heightFactor: clampedPct,
                child: Container(
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}