class FinancialTips {
  static const List<String> tips = [
    "Follow the 50/30/20 rule: 50% for needs, 30% for wants, and 20% for savings.",
    "Track every penny for 30 days to identify hidden spending leaks.",
    "Before buying something non-essential, wait 24 hours. The urge often passes.",
    "Unsubscribe from marketing emails that tempt you to spend on 'sales'.",
    "Cook at home! Meal prepping can save you hundreds every month.",
    "Check your bank statements for forgotten subscriptions you no longer use.",
    "Aim to have an emergency fund covering at least 3-6 months of expenses.",
    "Invest in quality items that last longer rather than cheap items that need frequent replacement.",
    "Always shop with a list to avoid impulsive purchases at the grocery store.",
  ];

  static String get randomTip => (tips..shuffle()).first;
}