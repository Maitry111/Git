import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/reference_data_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class AddTransactionDialog extends StatefulWidget {
  const AddTransactionDialog({super.key});

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TransactionType _selectedType = TransactionType.expense;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.upi;

  late TransactionCategory _selectedCategory;

  @override
  void initState() {
    super.initState();
    final refData = context.read<ReferenceDataProvider>();
    _selectedCategory = refData.categoriesFor(_selectedType).first;
    final methods = refData.paymentMethods;
    if (!methods.contains(_selectedPaymentMethod)) {
      _selectedPaymentMethod = methods.first;
    }
  }

  void _onTypeChanged(TransactionType newType) {
    if (_selectedType == newType) return;
    final validList = context.read<ReferenceDataProvider>().categoriesFor(newType);
    setState(() {
      _selectedType = newType;
      if (!validList.contains(_selectedCategory)) {
        _selectedCategory = validList.first;
      }
    });
  }

  Future<void> _submitData() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final enteredTitle = _titleController.text.trim();
    final enteredAmount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (enteredTitle.isEmpty || enteredAmount <= 0) return;

    final trimmedNote = _noteController.text.trim();
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    final error = await provider.addTransaction(
      Transaction(
        title: enteredTitle,
        amount: enteredAmount,
        date: _selectedDate,
        type: _selectedType,
        category: _selectedCategory,
        paymentMethod: _selectedPaymentMethod,
        note: trimmedNote.isEmpty ? null : trimmedNote,
      ),
    );
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
      );
    }
  }

  OutlineInputBorder _tealBorder({double width = 1.2}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.primary, width: width),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final refData = context.watch<ReferenceDataProvider>();
    final categories = refData.categoriesFor(_selectedType);
    final dropdownValue = categories.contains(_selectedCategory)
        ? _selectedCategory
        : categories.first;
    final paymentMethods = refData.paymentMethods;
    final paymentValue = paymentMethods.contains(_selectedPaymentMethod)
        ? _selectedPaymentMethod
        : paymentMethods.first;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Transaction',
                style: AppTextStyles.subHeading.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),

              // Type Toggle (Income / Expense)
              Row(
                children: [
                  _buildTypeButton(
                    TransactionType.expense,
                    'Expense',
                    AppColors.expense,
                  ),
                  const SizedBox(width: 10),
                  _buildTypeButton(
                    TransactionType.income,
                    'Income',
                    AppColors.income,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                cursorColor: AppColors.primary,
                style: TextStyle(color: AppColors.primary),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Title',
                  labelStyle: TextStyle(color: AppColors.primary),
                  enabledBorder: _tealBorder(),
                  focusedBorder: _tealBorder(width: 2),
                  border: _tealBorder(),
                ),
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _amountController,
                textInputAction: TextInputAction.next,
                cursorColor: AppColors.primary,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                style: TextStyle(color: AppColors.primary),
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter an amount greater than 0';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Amount',
                  labelStyle: TextStyle(color: AppColors.primary),
                  prefixText: '₹ ',
                  prefixStyle: TextStyle(color: AppColors.primary),
                  enabledBorder: _tealBorder(),
                  focusedBorder: _tealBorder(width: 2),
                  border: _tealBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Category Selector (Expense vs Income specific)
              DropdownButtonFormField<TransactionCategory>(
                key: ValueKey(_selectedType),
                initialValue: dropdownValue,
                style: TextStyle(color: AppColors.primary),
                iconEnabledColor: AppColors.primary,
                decoration: InputDecoration(
                  labelText: _selectedType == TransactionType.expense
                      ? 'Expense Category'
                      : 'Income Category',
                  labelStyle: TextStyle(color: AppColors.primary),
                  enabledBorder: _tealBorder(),
                  focusedBorder: _tealBorder(width: 2),
                  border: _tealBorder(),
                ),
                dropdownColor: const Color.fromARGB(255, 255, 255, 255),
                items: categories.map((cat) {
                  return DropdownMenuItem<TransactionCategory>(
                    value: cat,
                    child: Text(
                      refData.categoryLabel(cat),
                      style: TextStyle(color: AppColors.primary),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 20),

              // Payment Method Selector
              DropdownButtonFormField<PaymentMethod>(
                initialValue: paymentValue,
                style: TextStyle(color: AppColors.primary),
                iconEnabledColor: AppColors.primary,
                decoration: InputDecoration(
                  labelText: 'Payment Method',
                  labelStyle: TextStyle(color: AppColors.primary),
                  enabledBorder: _tealBorder(),
                  focusedBorder: _tealBorder(width: 2),
                  border: _tealBorder(),
                ),
                dropdownColor: const Color.fromARGB(255, 255, 255, 255),
                items: paymentMethods.map((method) {
                  return DropdownMenuItem<PaymentMethod>(
                    value: method,
                    child: Text(
                      refData.paymentMethodLabel(method),
                      style: TextStyle(color: AppColors.primary),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedPaymentMethod = val);
                  }
                },
              ),
              const SizedBox(height: 15),

              // Optional Note
              TextFormField(
                controller: _noteController,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitData(),
                maxLines: 2,
                cursorColor: AppColors.primary,
                style: TextStyle(color: AppColors.primary),
                decoration: InputDecoration(
                  labelText: 'Note (Optional)',
                  hintText: 'Add a short note or receipt detail',
                  labelStyle: TextStyle(color: AppColors.primary),
                  hintStyle: TextStyle(
                    color: AppColors.primary.withValues(alpha: 0.55),
                  ),
                  enabledBorder: _tealBorder(),
                  focusedBorder: _tealBorder(width: 2),
                  border: _tealBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Date Picker
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Date: ${DateFormat.yMd().format(_selectedDate)}',
                    style: AppTextStyles.bodyMain.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    child: Text(
                      'Select Date',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Transaction',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton(TransactionType type, String label, Color color) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTypeChanged(type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : AppColors.primary,
              width: 1.2,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}