import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/reference_data_provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/budget_bar.dart';
import '../widgets/transaction_list.dart';
import '../widgets/add_transaction_dialog.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';
import 'tips_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    final pages = [
      _buildDashboardTab(context, user?.name ?? 'User'),
      const StatsScreen(),
      TipsScreen(monthlyBudget: user?.monthlyBudget),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: pages[_currentIndex],
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () => _showAddTransaction(context),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_rounded),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_rounded),
            label: 'Tips',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab(BuildContext context, String userName) {
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([
            context.read<TransactionProvider>().loadTransactions(),
            context.read<ReferenceDataProvider>().loadReferenceData(),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, $userName!', style: AppTextStyles.bodySmall),
                    Text('Dashboard', style: AppTextStyles.heading),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                  child: CircleAvatar(
                    backgroundColor: AppColors.surface,
                    child: Icon(Icons.person_outline, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const SummaryCard(),
            const SizedBox(height: 20),
            const BudgetBar(),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Transactions', style: AppTextStyles.subHeading),
                TextButton(
                  onPressed: () => setState(() => _currentIndex = 1),
                  child: const Text('See Stats'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const TransactionList(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddTransaction(BuildContext context) {
    final baseTheme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Theme(
          data: baseTheme.copyWith(
            brightness: Brightness.light,
            colorScheme: baseTheme.colorScheme.copyWith(
              brightness: Brightness.light,
              primary: AppColors.primary,
              surface: const Color.fromARGB(255, 255, 255, 255),
              onSurface: AppColors.primary,
            ),
            textTheme: baseTheme.textTheme.apply(
              bodyColor: AppColors.primary,
              displayColor: AppColors.primary,
            ),
            inputDecorationTheme: InputDecorationTheme(
              labelStyle: TextStyle(color: AppColors.primary),
              hintStyle: TextStyle(
                color: AppColors.primary.withValues(alpha: 0.6),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          child: DefaultTextStyle(
            style: TextStyle(color: AppColors.primary),
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: const AddTransactionDialog(),
            ),
          ),
        );
      },
    );
  }
}