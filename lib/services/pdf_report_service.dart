import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/expense.dart';

class PdfReportService {
  static Future<void> generateAndPrintReport(
    List<Expense> expenses,
    String periodLabel,
    String currencySymbol,
  ) async {
    final pdf = pw.Document();

    // Calculate totals
    double totalSpent = 0;
    Map<String, double> categoryTotals = {};

    for (var exp in expenses) {
      totalSpent += exp.amount;
      categoryTotals[exp.category] = (categoryTotals[exp.category] ?? 0) + exp.amount;
    }

    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol.contains('Rs.') ? 'Rs. ' : '\$ ',
      decimalDigits: 2,
    );
    
    final dateFormat = DateFormat.yMMMd();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('SpendWise Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo)),
                  pw.Text('Period: $periodLabel', style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary Info
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Spending:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  pw.Text(currencyFormat.format(totalSpent), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.red700)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Category Breakdown Table
            pw.Text('Spending by Category', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            if (categoryTotals.isEmpty)
              pw.Text('No expenses in this period.', style: const pw.TextStyle(color: PdfColors.grey))
            else
              pw.TableHelper.fromTextArray(
                context: context,
                headers: ['Category', 'Amount'],
                data: categoryTotals.entries.map((e) => [e.key, currencyFormat.format(e.value)]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo400),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            pw.SizedBox(height: 30),

            // Transaction List
            pw.Text('Transactions', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            if (expenses.isEmpty)
              pw.Text('No transactions found.', style: const pw.TextStyle(color: PdfColors.grey))
            else
              pw.TableHelper.fromTextArray(
                context: context,
                headers: ['Date', 'Description', 'Category', 'Amount'],
                data: expenses.map((e) => [
                  dateFormat.format(e.date),
                  e.description,
                  e.category,
                  currencyFormat.format(e.amount),
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo400),
                cellAlignment: pw.Alignment.centerLeft,
              ),
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 20),
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(color: PdfColors.grey),
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'SpendWise_Report_${periodLabel.replaceAll(' ', '_')}.pdf',
    );
  }
}
