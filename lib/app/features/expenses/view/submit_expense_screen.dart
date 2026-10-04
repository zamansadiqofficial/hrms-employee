// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/expense_provider.dart';
import '../provider/submit_expense_provider.dart';
import '../widgets/category_bottomsheet.dart';
import '../widgets/confirmation_bottomsheet.dart';

class SubmitExpenseScreen extends ConsumerStatefulWidget {
  const SubmitExpenseScreen({super.key});

  @override
  ConsumerState<SubmitExpenseScreen> createState() =>
      _SubmitExpenseScreenState();
}

class _SubmitExpenseScreenState extends ConsumerState<SubmitExpenseScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  Color get _purple => const Color(0xFF6C5DD3);

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final categories = ref.read(expensesProvider).categories;
    final formState = ref.read(submitExpenseFormProvider);

    final selected = await showCategoryPickerSheet(
      context,
      categories: categories,
      currentSelection: formState.selectedCategory,
    );

    if (selected != null) {
      ref.read(submitExpenseFormProvider.notifier).setCategory(selected);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      ref.read(submitExpenseFormProvider.notifier).setDate(picked);
    }
  }

  Future<void> _handleSubmitTap() async {
    final notifier = ref.read(submitExpenseFormProvider.notifier);
    final formState = ref.read(submitExpenseFormProvider);

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      notifier.setError('Enter a valid amount');
      return;
    }
    notifier.clearError();

    final confirmed = await showConfirmSubmitSheet(context);
    if (confirmed != true || !mounted) return;

    final error = await ref
        .read(expensesProvider.notifier)
        .submitExpense(
          amount: amount,
          categoryId: formState.selectedCategory?.id,
          description: _descriptionController.text.trim(),
          receiptBytes: formState.receiptBytes,
          receiptExt: formState.receiptExt,
        );

    if (!mounted) return;

    if (error != null) {
      notifier.setError(error);
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Expense submitted for approval')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expensesProvider);
    final formState = ref.watch(submitExpenseFormProvider);
    final formNotifier = ref.read(submitExpenseFormProvider.notifier);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Submit Expense'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        children: [
          // ---- Purple banner ----
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _purple,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ensure All Document Well Prepared',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '1000+ Expenses already approved',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Fill Claim Information',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Information about claim details',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          // ---- Receipt upload ----
          GestureDetector(
            onTap: formState.isUploadingLocally
                ? null
                : () => formNotifier.pickReceipt(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
              ),
              child: formState.isUploadingLocally
                  ? Column(
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: formState.uploadProgress,
                                color: _purple,
                                strokeWidth: 4,
                              ),
                              Text(
                                '${(formState.uploadProgress * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text('Uploading File...'),
                      ],
                    )
                  : formState.receiptBytes != null
                  ? Column(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formState.receiptFileName ?? 'Receipt attached',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextButton(
                          onPressed: () => formNotifier.pickReceipt(),
                          child: const Text('Change file'),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 32,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap to attach a receipt (optional)',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // ---- Category ----
          const _FieldLabel('Expense Category'),
          _PickerField(
            icon: Icons.category_outlined,
            purple: _purple,
            value: formState.selectedCategory?.name,
            placeholder: 'Select Category',
            onTap: _pickCategory,
          ),
          const SizedBox(height: 16),

          // ---- Date ----
          const _FieldLabel('Transaction Date'),
          _PickerField(
            icon: Icons.calendar_today_outlined,
            purple: _purple,
            value: formState.transactionDate?.toString().substring(0, 10),
            placeholder: 'Enter Transaction Date',
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),

          // ---- Amount ----
          const _FieldLabel('Expense Amount (\$USD)'),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: 'Enter Amount',
              prefixIcon: Icon(Icons.attach_money, color: _purple),
            ),
          ),
          const SizedBox(height: 16),

          // ---- Description ----
          const _FieldLabel('Expense Description'),
          TextField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Enter Expense Description',
            ),
          ),

          if (formState.errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              formState.errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (state.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              state.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      bottomNavigationBar: Container(
        color: Theme.of(context).colorScheme.onPrimary,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: state.isSubmitting ? null : _handleSubmitTap,
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Submit Expense',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.purple,
    this.value,
    required this.placeholder,
    required this.onTap,
  });
  final IconData icon;
  final Color purple;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: purple, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value ?? placeholder,
                style: TextStyle(
                  color: value != null
                      ? null
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: Theme.of(context).colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
