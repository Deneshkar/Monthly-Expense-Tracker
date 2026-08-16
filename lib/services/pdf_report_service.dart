import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/activity_item.dart';

class PdfReportService {
  static Future<void> generateAndPrintReport(
    List<ActivityItem> activities,
    String periodLabel,
    String currencySymbol,
  ) async {
    final pdf = pw.Document();

    // Calculate totals
    double totalIncome = 0;
    double totalExpense = 0;
    double totalLent = 0;
    double totalBorrowed = 0;

    Map<String, double> expenseCategoryTotals = {};

    for (var act in activities) {
      if (act.type == ActivityType.income) {
        totalIncome += act.amount;
      } else if (act.type == ActivityType.expense) {
        totalExpense += act.amount;
        expenseCategoryTotals[act.title] = (expenseCategoryTotals[act.title] ?? 0) + act.amount;
      } else if (act.type == ActivityType.lent) {
        totalLent += act.amount;
      } else if (act.type == ActivityType.borrowed) {
        totalBorrowed += act.amount;
      }
    }

    final netBalance = totalIncome - totalExpense;

    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol.contains('Rs.') ? 'Rs. ' : '\$ ',
      decimalDigits: 2,
    );
    
    final dateFormat = DateFormat.yMMMd();

    // Custom Colors
    final primaryColor = PdfColor.fromHex('#4F46E5'); // Indigo 600
    final incomeColor = PdfColor.fromHex('#10B981'); // Emerald 500
    final expenseColor = PdfColor.fromHex('#EF4444'); // Red 500
    final lentColor = PdfColor.fromHex('#F59E0B'); // Amber 500
    final borrowedColor = PdfColor.fromHex('#3B82F6'); // Blue 500
    final bgLight = PdfColor.fromHex('#F3F4F6'); // Gray 100
    final textDark = PdfColor.fromHex('#1F2937'); // Gray 800
    final textMuted = PdfColor.fromHex('#6B7280'); // Gray 500

    // Helper for Summary Card
    pw.Widget buildSummaryCard(String title, double amount, PdfColor color) {
      return pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            border: pw.Border.all(color: color, width: 1),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(title, style: pw.TextStyle(color: textMuted, fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text(currencyFormat.format(amount), style: pw.TextStyle(color: color, fontSize: 14, fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ),
      );
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: primaryColor,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('SpendWise Report', style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                      pw.SizedBox(height: 4),
                      pw.Text('Comprehensive Financial Overview', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey200)),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromHex('#6366F1'),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(20)),
                    ),
                    child: pw.Text(periodLabel, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            // Summary Section
            pw.Text('Summary', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: textDark)),
            pw.SizedBox(height: 12),
            pw.Row(
              children: [
                buildSummaryCard('TOTAL INCOME', totalIncome, incomeColor),
                pw.SizedBox(width: 12),
                buildSummaryCard('TOTAL EXPENSE', totalExpense, expenseColor),
                pw.SizedBox(width: 12),
                buildSummaryCard('NET BALANCE', netBalance, netBalance >= 0 ? incomeColor : expenseColor),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Row(
              children: [
                buildSummaryCard('TOTAL LENT', totalLent, lentColor),
                pw.SizedBox(width: 12),
                buildSummaryCard('TOTAL BORROWED', totalBorrowed, borrowedColor),
                pw.Expanded(child: pw.SizedBox()), // Spacer
              ],
            ),
            pw.SizedBox(height: 28),

            // Category Breakdown Table
            pw.Text('Expense Breakdown', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: textDark)),
            pw.SizedBox(height: 12),
            if (expenseCategoryTotals.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(color: bgLight, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8))),
                child: pw.Center(child: pw.Text('No expenses in this period.', style: pw.TextStyle(color: textMuted))),
              )
            else
              pw.TableHelper.fromTextArray(
                context: context,
                headers: ['Category', 'Amount'],
                data: expenseCategoryTotals.entries.map((e) => [e.key, currencyFormat.format(e.value)]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: pw.BoxDecoration(color: primaryColor),
                cellStyle: pw.TextStyle(color: textDark, fontSize: 11),
                cellPadding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                rowDecoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: bgLight, width: 1)),
                ),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            pw.SizedBox(height: 32),

            // Transaction List
            pw.Text('All Transactions', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: textDark)),
            pw.SizedBox(height: 12),
            if (activities.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(color: bgLight, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8))),
                child: pw.Center(child: pw.Text('No transactions found.', style: pw.TextStyle(color: textMuted))),
              )
            else
              pw.Table(
                border: pw.TableBorder(horizontalInside: pw.BorderSide(color: bgLight, width: 1)),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(4),
                  3: const pw.FlexColumnWidth(2),
                },
                children: [
                  // Header
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: primaryColor),
                    children: ['Date', 'Type', 'Description', 'Amount'].map((h) => 
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        child: pw.Text(h, style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
                      )
                    ).toList(),
                  ),
                  // Rows
                  ...activities.map((a) {
                    String typeStr = '';
                    PdfColor amtColor = textDark;
                    String prefix = '';
                    
                    if (a.type == ActivityType.income) { typeStr = 'Income'; amtColor = incomeColor; prefix = '+'; }
                    else if (a.type == ActivityType.expense) { typeStr = 'Expense'; amtColor = expenseColor; prefix = '-'; }
                    else if (a.type == ActivityType.lent) { typeStr = 'Lent'; amtColor = lentColor; prefix = '-'; }
                    else if (a.type == ActivityType.borrowed) { typeStr = 'Borrowed'; amtColor = borrowedColor; prefix = '+'; }
                    else if (a.type == ActivityType.repayment) { 
                      typeStr = 'Repayment'; 
                      amtColor = primaryColor;
                    }

                    return pw.TableRow(
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          child: pw.Text(dateFormat.format(a.date), style: pw.TextStyle(color: textMuted, fontSize: 10)),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          child: pw.Text(typeStr, style: pw.TextStyle(color: textDark, fontSize: 11)),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          child: pw.Text(a.title, style: pw.TextStyle(color: textDark, fontSize: 11)),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          child: pw.Text('$prefix${currencyFormat.format(a.amount)}', style: pw.TextStyle(color: amtColor, fontSize: 11, fontWeight: pw.FontWeight.bold)),
                        ),
                      ]
                    );
                  }),
                ]
              ),
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 20),
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(color: textMuted, fontSize: 10),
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
