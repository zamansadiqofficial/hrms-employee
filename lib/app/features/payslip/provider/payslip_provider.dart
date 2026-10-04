import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class PayrollRecord {
   final String id;
  final int periodMonth;
  final int periodYear;
  final double grossPay;    // basic salary
  final double netPay;
  final double reimbursement;
  final double bonus;
  final double overtimePay;
  final double tax;
  final String status;
  final double totalHours;

  PayrollRecord({
   required this.id,
    required this.periodMonth,
    required this.periodYear,
    required this.grossPay,
    required this.netPay,
    required this.reimbursement,
    required this.bonus,
    required this.overtimePay,
    required this.tax,
    required this.status,
    required this.totalHours,
  });

  factory PayrollRecord.fromJson(Map<String, dynamic> json) => PayrollRecord(
        id: json['id'] as String,
        periodMonth: json['period_month'] as int,
        periodYear: json['period_year'] as int,
        grossPay: (json['gross_pay'] as num).toDouble(),
        netPay: (json['net_pay'] as num).toDouble(),
        reimbursement: (json['reimbursement'] as num?)?.toDouble() ?? 0,
        bonus: (json['bonus'] as num?)?.toDouble() ?? 0,
        overtimePay: (json['overtime_pay'] as num?)?.toDouble() ?? 0,
        tax: (json['tax'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String,
        totalHours: (json['total_hours'] as num?)?.toDouble() ?? 0,
      );

 static const _monthNames = [
    '', 'January','February','March','April','May','June','July','August','September','October','November','December',
  ];
  String get monthLabel => '${_monthNames[periodMonth]} $periodYear';
  String get shortMonthLabel => '${_monthNames[periodMonth].substring(0, 3)} $periodYear';

  /// Derived breakdown — our schema only stores gross_pay/net_pay, not an
  /// itemized payslip. Tax is inferred as the gap between gross and net;
  /// reimbursement/bonus/overtime pay default to 0 until those become real
  /// tracked fields (a real payroll system would store these explicitly).
  // double get tax => (grossPay - netPay).clamp(0, double.infinity);
  // double get reimbursement => 0;
  // double get bonus => 0;
  // double get overtimePay => 0;
}

class PayrollState {
  final bool isLoading;
  final String? errorMessage;
  final List<PayrollRecord> records;

  const PayrollState({this.isLoading = false, this.errorMessage, this.records = const []});

  PayrollState copyWith({bool? isLoading, String? errorMessage, List<PayrollRecord>? records}) {
    return PayrollState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      records: records ?? this.records,
    );
  }
}

class PayrollNotifier extends StateNotifier<PayrollState> {
  PayrollNotifier(this._ref) : super(const PayrollState());
  final Ref _ref;

  Future<void> fetchPayroll() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/payroll');
      final list = (response.data['payroll'] as List)
          .map((j) => PayrollRecord.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(isLoading: false, records: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null
          ? e.response!.data['error'] as String
          : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }
}

final payrollProvider = StateNotifierProvider<PayrollNotifier, PayrollState>((ref) {
  return PayrollNotifier(ref);
});