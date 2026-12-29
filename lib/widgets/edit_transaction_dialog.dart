import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/reference_data_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/category_icons.dart';
import '../utils/color_constants.dart';
import '../utils/text_styles.dart';

class EditTransactionDialog extends StatefulWidget {
  final Transaction transaction;

  const EditTransactionDialog({
    super.key,
    required this.transaction,
  });

  @override
  State<EditTransactionDialog> createState() => _EditTransactionDialogState();
}

class _EditTransactionDialogState extends State<EditTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late TransactionType _selectedType;
  late TransactionCategory _selectedCategory;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.transaction.title);
    _amountController = TextEditingController(
      text: widget.transaction.amount.toString(),
    );
    _selectedType = widget.transaction.type;
    _selectedCategory = widget.transaction.category;
    _selectedDate = widget.transaction.date;

    final validCategories =
        context.read<ReferenceDataProvider>().categoriesFor(_selectedType);
    // Safety: if the saved category doesn't belong to this type, fix it.
    if (!validCategories.contains(_selectedCategory)) {
      _selectedCategory = validCategories.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _onTypeChanged(TransactionType type) {
    final validCategories =
        context.read<ReferenceDataProvider>().categoriesFor(type);
    setState(() {
      _selectedType = type;
      // Reset category if it doesn't belong to the newly selected type.
      if (!validCategories.contains(_selectedCategory)) {
        _selectedCategory = validCategories.first;
      }
    });
  }

  void _saveChanges() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final updatedTx = Transaction(
      id: widget.transaction.id,
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      date: _selectedDate,
      type: _selectedType,
      category: _selectedCategory,
      paymentMethod: widget.transaction.paymentMethod,
      note: widget.transaction.note,
    );

    context.read<TransactionProvider>().editTransaction(updatedTx);
    Navigator.of(context).pop(updatedTx);
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final refData = context.watch<ReferenceDataProvider>();
    final categories = refData.categoriesFor(_selectedType);
    final selectedValue = categories.contains(_selectedCategory)
        ? _selectedCategory
        : categories.first;
    final isExpense = _selectedType == TransactionType.expense;

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Edit Transaction', style: AppTextStyles.subHeading),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: TransactionType.values.map((type) {
                  final isSelected = _selectedType == type;
                  final activeColor = type == TransactionType.income
                      ? AppColors.income
                      : AppColors.expense;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(
                          type.name[0].toUpperCase() + type.name.substring(1),
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.textMain
                                : AppColors.textSecondary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: activeColor.withValues(alpha: 0.25),
                        backgroundColor: AppColors.background,
                        onSelected: (_) => _onTypeChanged(type),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                style: AppTextStyles.bodyMain,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  labelStyle: AppTextStyles.bodySmall,
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Enter a title'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                style: AppTextStyles.bodyMain,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  labelStyle: AppTextStyles.bodySmall,
                ),
                validator: (val) {
                  final parsed = double.tryParse((val ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TransactionCategory>(
                // Key includes the type so the list rebuilds when type changes.
                key: ValueKey('${_selectedType.name}-${selectedValue.name}'),
                initialValue: selectedValue,
                dropdownColor: AppColors.surface,
                style: AppTextStyles.bodyMain,
                decoration: InputDecoration(
                  labelText: isExpense ? 'Expense Category' : 'Income Category',
                  labelStyle: AppTextStyles.bodySmall,
                ),
                items: categories.map((cat) {
                  final label = refData.categoryLabel(cat);
                  return DropdownMenuItem<TransactionCategory>(
                    value: cat,
                    child: Row(
                      children: [
                        Icon(
                          CategoryUtils.getIcon(cat),
                          color: CategoryUtils.getColor(cat),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(label),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (cat) {
                  if (cat != null) {
                    setState(() => _selectedCategory = cat);
                  }
                },
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Date: ${_formatDate(_selectedDate)}',
                    style: AppTextStyles.bodySmall,
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text('Change'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: _saveChanges,
          child: const Text(
            'Save',
            style: TextStyle(color: AppColors.textMain),
          ),
        ),
      ],
    );
  }
}