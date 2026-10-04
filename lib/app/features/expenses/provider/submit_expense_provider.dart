
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';

import '../provider/expense_provider.dart';

class SubmitExpenseFormState {
  final ExpenseCategory? selectedCategory;
  final DateTime? transactionDate;
  final List<int>? receiptBytes;
  final String? receiptExt;
  final String? receiptFileName;
  final bool isUploadingLocally;
  final double uploadProgress;
  final String? errorText;

  const SubmitExpenseFormState({
    this.selectedCategory,
    this.transactionDate,
    this.receiptBytes,
    this.receiptExt,
    this.receiptFileName,
    this.isUploadingLocally = false,
    this.uploadProgress = 0,
    this.errorText,
  });

  SubmitExpenseFormState copyWith({
    ExpenseCategory? selectedCategory,
    DateTime? transactionDate,
    List<int>? receiptBytes,
    String? receiptExt,
    String? receiptFileName,
    bool? isUploadingLocally,
    double? uploadProgress,
    String? errorText,
    bool clearError = false,
  }) {
    return SubmitExpenseFormState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      transactionDate: transactionDate ?? this.transactionDate,
      receiptBytes: receiptBytes ?? this.receiptBytes,
      receiptExt: receiptExt ?? this.receiptExt,
      receiptFileName: receiptFileName ?? this.receiptFileName,
      isUploadingLocally: isUploadingLocally ?? this.isUploadingLocally,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      errorText: clearError ? null : (errorText ?? this.errorText),
    );
  }
}

class SubmitExpenseFormNotifier extends StateNotifier<SubmitExpenseFormState> {
  SubmitExpenseFormNotifier() : super(const SubmitExpenseFormState());

  void setCategory(ExpenseCategory category) {
    state = state.copyWith(selectedCategory: category, clearError: true);
  }

  void setDate(DateTime date) {
    state = state.copyWith(transactionDate: date, clearError: true);
  }

  void setError(String? error) {
    state = state.copyWith(errorText: error);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> pickReceipt() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;

    state = state.copyWith(
      isUploadingLocally: true,
      uploadProgress: 0,
      receiptFileName: picked.name,
      clearError: true,
    );

    final bytes = await picked.readAsBytes();

    for (var i = 1; i <= 5; i++) {
      await Future.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;
      state = state.copyWith(uploadProgress: i / 5);
    }

    if (!mounted) return;
    state = state.copyWith(
      receiptBytes: bytes,
      receiptExt: picked.path.split('.').last.toLowerCase(),
      isUploadingLocally: false,
    );
  }
}

final submitExpenseFormProvider = StateNotifierProvider.autoDispose<
    SubmitExpenseFormNotifier, SubmitExpenseFormState>(
  (ref) => SubmitExpenseFormNotifier(),
);