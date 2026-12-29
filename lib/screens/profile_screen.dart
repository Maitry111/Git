import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/color_constants.dart';

/// Picks readable colors depending on whether the surface is dark or light.
class _Palette {
  final Color text, sub, track, outline, good, warn, bad;

  _Palette._({
    required this.text,
    required this.sub,
    required this.track,
    required this.outline,
    required this.good,
    required this.warn,
    required this.bad,
  });

  factory _Palette.fromSurface(Color surface) {
    final dark =
        ThemeData.estimateBrightnessForColor(surface) == Brightness.dark;
    if (dark) {
      return _Palette._(
        text: Colors.white,
        sub: Colors.white70,
        track: const Color(0x40FFFFFF),
        outline: Colors.white54,
        good: Colors.greenAccent,
        warn: Colors.orangeAccent,
        bad: Colors.redAccent,
      );
    }
    return _Palette._(
      text: Colors.black87,
      sub: Colors.black54,
      track: const Color(0x26000000),
      outline: Colors.black45,
      good: Colors.green.shade700,
      warn: Colors.orange.shade800,
      bad: Colors.red.shade700,
    );
  }

  Color forFraction(double f) => f > 0.5 ? good : (f > 0.2 ? warn : bad);
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final txProvider = context.watch<TransactionProvider>();
    final user = auth.currentUser;
    final p = _Palette.fromSurface(AppColors.surface);

    final displayName = user?.name ?? 'User';
    final displayEmail = user?.email ?? 'Not signed in';
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final budget = user?.monthlyBudget;

    final now = DateTime.now();
    final spentThisMonth = txProvider.transactions
        .where((t) =>
            t.type == TransactionType.expense &&
            t.date.year == now.year &&
            t.date.month == now.month)
        .fold(0.0, (sum, t) => sum + t.amount);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 0, 86, 90),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('User Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile',
            onPressed: () => _showEditProfileDialog(context, auth),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Header (compact row) ----------
              Container(
                padding: const EdgeInsets.all(14),
                decoration: _cardDecoration(),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.text,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            displayEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.sub, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${txProvider.transactions.length} transactions',
                            style: TextStyle(color: p.sub, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ---------- Budget card ----------
              _buildBudgetCard(context, auth, fmt, budget, spentThisMonth, p),
              const SizedBox(height: 12),

              // ---------- Stat tiles ----------
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Income',
                      value: fmt.format(txProvider.totalIncome),
                      color: p.good,
                      palette: p,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatTile(
                      label: 'Expenses',
                      value: fmt.format(txProvider.totalExpense),
                      color: p.bad,
                      palette: p,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatTile(
                      label: 'Balance',
                      value: fmt.format(txProvider.totalBalance),
                      color: p.text,
                      palette: p,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ---------- Logout ----------
              SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await context.read<AuthProvider>().logout();
                    if (context.mounted) {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  },
                  icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
    );
  }

  Widget _buildBudgetCard(
    BuildContext context,
    AuthProvider auth,
    NumberFormat fmt,
    double? budget,
    double spent,
    _Palette p,
  ) {
    final hasBudget = budget != null && budget > 0;
    final remaining =
        hasBudget ? (budget - spent).clamp(0.0, double.infinity) : 0.0;
    final fraction = hasBudget ? (remaining / budget).clamp(0.0, 1.0) : 0.0;
    final barColor = p.forFraction(fraction);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.savings_outlined, color: AppColors.primary, size: 20),
              const SizedBox(width: 6),
              Text(
                'Monthly Budget',
                style: TextStyle(
                  color: p.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _showEditProfileDialog(context, auth),
                child: Text(hasBudget ? 'Change' : 'Set'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasBudget ? fmt.format(budget) : 'Not set',
                  style: TextStyle(
                    color: p.text,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (hasBudget) ...[
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: p.outline, width: 1.2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 12,
                        backgroundColor: p.track,
                        valueColor: AlwaysStoppedAnimation(barColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Spent: ${fmt.format(spent)}',
                        style: TextStyle(
                          color: p.sub,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${fmt.format(remaining)} left',
                        style: TextStyle(
                          color: barColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildDialogFieldDecoration(String label, {String? error}) {
    return InputDecoration(
      labelText: label,
      errorText: error,
      labelStyle: const TextStyle(color: Colors.teal),
      floatingLabelStyle: const TextStyle(
        color: Colors.teal,
        fontWeight: FontWeight.w600,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.teal.withValues(alpha: 0.45)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
    );
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    AuthProvider auth,
  ) async {
    final user = auth.currentUser;
    if (user == null) return;

    final nameController = TextEditingController(text: user.name);
    final budgetController = TextEditingController(
      text: user.monthlyBudget != null
          ? user.monthlyBudget!.toStringAsFixed(0)
          : '',
    );

    const tealFieldTextStyle = TextStyle(
      color: Colors.teal,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    );

    String? nameError;
    String? budgetError;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(
            'Edit Profile',
            style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: tealFieldTextStyle,
                cursorColor: Colors.teal,
                decoration: _buildDialogFieldDecoration('Name', error: nameError),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: budgetController,
                style: tealFieldTextStyle,
                cursorColor: Colors.teal,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _buildDialogFieldDecoration(
                  'Monthly Budget',
                  error: budgetError,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.teal),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final trimmedName = nameController.text.trim();
                final parsedBudget =
                    double.tryParse(budgetController.text.trim());

                final nameBad = trimmedName.isEmpty;
                final budgetBad = parsedBudget == null ||
                    parsedBudget.isNaN ||
                    parsedBudget.isInfinite ||
                    parsedBudget <= 0;

                if (nameBad || budgetBad) {
                  setDialogState(() {
                    nameError = nameBad ? 'Enter your name' : null;
                    budgetError =
                        budgetBad ? 'Enter a budget greater than 0' : null;
                  });
                  return;
                }

                final error = await auth.updateProfile(
                  name: trimmedName,
                  monthlyBudget: parsedBudget,
                );
                if (!ctx.mounted) return;
                if (error != null) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(error),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    budgetController.dispose();
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final _Palette palette;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: palette.sub,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}