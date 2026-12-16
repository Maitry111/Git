import 'package:material_ui/material_ui.dart';
import '../utils/expense_tips.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              Text('Grow your wealth with smart habits.', style: AppTextStyles.bodySmall),
              const SizedBox(height: 30),
              
              Expanded(
                child: ListView.builder(
                  itemCount: FinancialTips.tips.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lightbulb, color: Colors.amber, size: 30),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              FinancialTips.tips[index],
                              style: AppTextStyles.bodyMain.copyWith(height: 1.5),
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