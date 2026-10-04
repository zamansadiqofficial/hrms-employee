import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/payslip_provider.dart';
import 'payslip_detail.dart';


class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(payrollProvider.notifier).fetchPayroll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(payrollProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payroll and Tax')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.records.isEmpty
              ? Center(child: Text(state.errorMessage ?? 'No payroll records yet.'))
              : RefreshIndicator(
                  onRefresh: () => ref.read(payrollProvider.notifier).fetchPayroll(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: state.records.length,
                    itemBuilder: (context, index) {
                      final r = state.records[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => PayrollDetailScreen(record: r)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.monthLabel, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _StatBlock(label: 'Total Hours', value: '${r.totalHours.toStringAsFixed(0)}:00 hrs'),
                                    ),
                                    Expanded(
                                      child: _StatBlock(label: 'Received', value: '\$${r.netPay.toStringAsFixed(0)}'),
                                    ),
                                    Expanded(
                                      child: _StatBlock(label: 'Paid On', value: '30 ${r.shortMonthLabel}'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            )),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      ],
    );
  }
}