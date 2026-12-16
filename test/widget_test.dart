import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_managing_app/main.dart';
import 'package:expense_managing_app/providers/transaction_provider.dart';

void main() {
  testWidgets('ExpenseManagerApp loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => TransactionProvider(),
        child: const ExpenseManagerApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Adjust this assertion to match text or a widget on your HomeScreen
    expect(find.byType(ExpenseManagerApp), findsOneWidget);
  });
}