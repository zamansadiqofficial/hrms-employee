import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart' as pdf;
import '../provider/payslip_provider.dart';

final _payslipSavingProvider = StateProvider.autoDispose.family<bool, String>(
  (ref, payslipId) => false,
);

class PayrollDetailScreen extends ConsumerStatefulWidget {
  const PayrollDetailScreen({super.key, required this.record});
  final PayrollRecord record;

  @override
  ConsumerState<PayrollDetailScreen> createState() =>
      _PayrollDetailScreenState();
}

class _PayrollDetailScreenState extends ConsumerState<PayrollDetailScreen> {
  Color get _purple => const Color(0xFF6C5DD3);

  Future<void> _saveAsPdf() async {
    final savingProvider = _payslipSavingProvider(
      '${widget.record.periodYear}-${widget.record.periodMonth}',
    );
    ref.read(savingProvider.notifier).state = true;
    final r = widget.record;

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (context) => pw.Padding(
          padding: const pw.EdgeInsets.all(32),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Payroll and Tax',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Pay Period: ${r.monthLabel}',
                style: pw.TextStyle(color: pdf.PdfColors.grey700),
              ),
              pw.SizedBox(height: 24),
              pw.Text(
                'Total Working Hour',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'This Pay Period: ${r.totalHours.toStringAsFixed(0)}:00 Hrs',
                  ),
                  pw.Text(
                    'Overtime: ${r.overtimePay.toStringAsFixed(0)}:00 Hrs',
                  ),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Divider(),
              pw.SizedBox(height: 12),
              pw.Text(
                'Payroll Details',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              _pdfRow('Basic Salary', '\$${r.grossPay.toStringAsFixed(2)}'),
              _pdfRow('Tax', '-\$${r.tax.toStringAsFixed(2)}'),
              _pdfRow(
                'Reimbursement',
                '+\$${r.reimbursement.toStringAsFixed(2)}',
              ),
              _pdfRow('Bonus', '+\$${r.bonus.toStringAsFixed(2)}'),
              _pdfRow('Overtime', '\$${r.overtimePay.toStringAsFixed(2)}'),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Total Salary',
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    '\$${r.netPay.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}/payslip_${r.periodYear}_${r.periodMonth}.pdf',
      );
      await file.writeAsBytes(await doc.save());

      if (!mounted) return;
      ref.read(savingProvider.notifier).state = false;
      _showSavedSheet();
    } catch (e) {
      if (mounted) {
        ref.read(savingProvider.notifier).state = false;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save PDF: $e')));
      }
    }
  }

  pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [pw.Text(label), pw.Text(value)],
      ),
    );
  }

  Future<void> _showSavedSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _purple,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.download, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 20),
            Text(
              'Payroll Saved!',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Your payroll has been successfully saved. You can check it on your device storage.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _purple),
                onPressed: () {
                  Navigator.of(context).pop(); // close sheet
                },
                child: const Text('Close Message'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              fontSize: bold ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              fontSize: bold ? 16 : 14,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final saving = ref.watch(
      _payslipSavingProvider('${r.periodYear}-${r.periodMonth}'),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Payroll and Tax')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        children: [
          Text(
            'Total Working Hour',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Paid Period ${r.monthLabel}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Overtime',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${r.overtimePay.toStringAsFixed(0)}:00 Hrs',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'This Pay Period',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${r.totalHours.toStringAsFixed(0)}:00 Hrs',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Payroll Details',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Details about payroll',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _row(
                  context,
                  'Basic Salary',
                  '\$${r.grossPay.toStringAsFixed(2)}',
                ),
                _row(
                  context,
                  'Tax',
                  '-\$${r.tax.toStringAsFixed(2)}',
                  valueColor: Colors.red,
                ),
                _row(
                  context,
                  'Reimbursement',
                  '+\$${r.reimbursement.toStringAsFixed(2)}',
                  valueColor: Colors.green,
                ),
                _row(
                  context,
                  'Bonus',
                  '+\$${r.bonus.toStringAsFixed(2)}',
                  valueColor: Colors.green,
                ),
                _row(
                  context,
                  'Overtime',
                  '\$${r.overtimePay.toStringAsFixed(2)}',
                ),
                const Divider(height: 24),
                _row(
                  context,
                  'Total Salary',
                  '\$${r.netPay.toStringAsFixed(2)}',
                  bold: true,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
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
            onPressed: saving ? null : _saveAsPdf,
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Save As PDF', style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }
}
