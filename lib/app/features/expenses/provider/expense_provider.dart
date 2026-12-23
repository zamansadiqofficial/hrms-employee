// ignore_for_file: use_null_aware_elements

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../auth/provider/auth_provider.dart';

class ExpenseCategory {
  final String id;
  final String name;
  ExpenseCategory({required this.id, required this.name});
  factory ExpenseCategory.fromJson(Map<String, dynamic> json) =>
      ExpenseCategory(id: json['id'] as String, name: json['name'] as String);
}

class ExpenseItem {
  final String id;
  final double amount;
  final String currency;
  final String status; // pending, approved, rejected, reimbursed
  final String? category;
  final String? receiptUrl;
  final String createdAt;

  ExpenseItem({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    this.category,
    this.receiptUrl,
    required this.createdAt,
  });

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
    id: json['id'] as String,
    amount: (json['amount'] as num).toDouble(),
    currency: json['currency'] as String? ?? 'USD',
    status: json['status'] as String,
    category: json['category'] as String?,
    receiptUrl: json['receipt_url'] as String?,
    createdAt: json['created_at'] as String,
  );
}

class ExpensesState {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final List<ExpenseItem> expenses;
  final List<ExpenseCategory> categories;

  const ExpensesState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.expenses = const [],
    this.categories = const [],
  });

  // "pending" from the backend maps to "Review" in this design.
  List<ExpenseItem> get review =>
      expenses.where((e) => e.status == 'pending').toList();
  List<ExpenseItem> get approved => expenses
      .where((e) => e.status == 'approved' || e.status == 'reimbursed')
      .toList();
  List<ExpenseItem> get rejected =>
      expenses.where((e) => e.status == 'rejected').toList();

  double get totalAmount => expenses.fold(0, (sum, e) => sum + e.amount);
  double get reviewAmount => review.fold(0, (sum, e) => sum + e.amount);
  double get approvedAmount => approved.fold(0, (sum, e) => sum + e.amount);

  ExpensesState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    List<ExpenseItem>? expenses,
    List<ExpenseCategory>? categories,
  }) {
    return ExpensesState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      expenses: expenses ?? this.expenses,
      categories: categories ?? this.categories,
    );
  }
}

class ExpensesNotifier extends StateNotifier<ExpensesState> {
  ExpensesNotifier(this._ref) : super(const ExpensesState());
  final Ref _ref;

  Future<void> fetchAll() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final expensesResponse = await dio.get('/expenses');
      final categoriesResponse = await dio.get('/expenses/categories');
      state = state.copyWith(
        isLoading: false,
        expenses: (expensesResponse.data['expenses'] as List)
            .map((j) => ExpenseItem.fromJson(j as Map<String, dynamic>))
            .toList(),
        categories: (categoriesResponse.data['categories'] as List)
            .map((j) => ExpenseCategory.fromJson(j as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractError(e));
    }
  }

  /// Returns null on success, or an error message.
  Future<String?> submitExpense({
    required double amount,
    String? categoryId,
    String? description,
    List<int>? receiptBytes,
    String? receiptExt,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post(
        '/expenses',
        data: {
          'amount': amount,
          if (categoryId != null) 'categoryId': categoryId,
          if (description != null && description.isNotEmpty)
            'description': description,
          if (receiptBytes != null) 'receiptBase64': base64Encode(receiptBytes),
          if (receiptExt != null) 'receiptExt': receiptExt,
        },
      );
      await fetchAll();
      state = state.copyWith(isSubmitting: false);
      return null;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(isSubmitting: false, errorMessage: msg);
      return msg;
    }
  }

  String _extractError(DioException e) {
    if (e.response?.data is Map && e.response?.data['error'] != null) {
      return e.response!.data['error'] as String;
    }
    return 'Could not reach the server';
  }
}

final expensesProvider = StateNotifierProvider<ExpensesNotifier, ExpensesState>(
  (ref) {
    return ExpensesNotifier(ref);
  },
);

final selectedExpenseTabProvider = StateProvider<int>((ref) => 0);
