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
    double availableBalance,
    double outstandingLent,
    double outstandingBorrowed,
  ) async {
    final pdf = pw.Document();

    // Calculate totals
    double totalIncome = 0;
    double totalExpense = 0;

    Map<String, double> expenseCategoryTotals = {};

    for (var act in activities) {
      if (act.type == ActivityType.income) {
        totalIncome += act.amount;
      } else if (act.type == ActivityType.expense) {
        totalExpense += act.amount;
        expenseCategoryTotals[act.title] = (expenseCategoryTotals[act.title] ?? 0) + act.amount;
      }
    }

    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol.contains('Rs.') ? 'Rs. ' : '\$ ',
      decimalDigits: 2,
    );
    
    final dateFormat = DateFormat.yMMMd();

    // Custom Colors - Modernized
    final primaryColor = PdfColor.fromHex('#1E293B'); // Deep Navy
    final primaryLight = PdfColor.fromHex('#F1F5F9'); // Slate 100
    final primaryCard = PdfColor.fromHex('#F8FAFC'); // Slate 50
    final incomeColor = PdfColor.fromHex('#10B981'); // Emerald 500
    final expenseColor = PdfColor.fromHex('#EF4444'); // Red 500
    final lentColor = PdfColor.fromHex('#F59E0B'); // Amber 500
    final borrowedColor = PdfColor.fromHex('#3B82F6'); // Blue 500
    final bgLight = PdfColor.fromHex('#E2E8F0'); // Slate 200 (for dividers)
    final textDark = PdfColor.fromHex('#0F172A'); // Slate 900
    final textMuted = PdfColor.fromHex('#64748B'); // Slate 500

    // Helper for Modern Summary Card
    pw.Widget buildSummaryCard(String title, double amount, PdfColor color) {
      return pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: primaryCard,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          child: pw.Row(
            children: [
              pw.Container(
                width: 3,
                height: 32,
                margin: const pw.EdgeInsets.only(right: 12),
                decoration: pw.BoxDecoration(
                  color: color,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
                ),
              ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      title.toUpperCase(),
                      style: pw.TextStyle(color: textMuted, fontSize: 8, fontWeight: pw.FontWeight.bold, letterSpacing: 1),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      currencyFormat.format(amount),
                      style: pw.TextStyle(color: textDark, fontSize: 16, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final expenseRows = expenseCategoryTotals.entries.map((e) {
      final percentage = totalExpense > 0 ? (e.value / totalExpense) * 100 : 0;
      return [
        e.key,
        currencyFormat.format(e.value),
        '${percentage.toStringAsFixed(1)}%',
      ];
    }).toList();

    pw.Widget buildFooter(pw.Context context) {
      return pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(top: 24),
        padding: const pw.EdgeInsets.only(top: 12),
        decoration: pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: bgLight, width: 1)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('SpendWise - Monthly Financial Report', style: pw.TextStyle(color: textMuted, fontSize: 9)),
            pw.Text('Generated on ${dateFormat.format(DateTime.now())}', style: pw.TextStyle(color: textMuted, fontSize: 9)),
            pw.Text('Page ${context.pageNumber} of ${context.pagesCount}', style: pw.TextStyle(color: textMuted, fontSize: 9)),
          ],
        ),
      );
    }

    // Page 1: Executive Summary & Breakdown
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border(bottom: pw.BorderSide(color: bgLight, width: 1)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        children: [
                          pw.Container(
                            width: 24,
                            height: 24,
                            decoration: pw.BoxDecoration(color: primaryColor, shape: pw.BoxShape.circle),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Text('SpendWise', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: primaryColor)),
                        ],
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text('Financial Overview Report', style: pw.TextStyle(fontSize: 12, color: textMuted)),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: pw.BoxDecoration(
                      color: primaryLight,
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(20)),
                      border: pw.Border.all(color: bgLight, width: 1),
                    ),
                    child: pw.Text(
                      periodLabel,
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: textDark),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            // Summary Section
            pw.Text('Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: textDark)),
            pw.SizedBox(height: 12),
            pw.Row(
              children: [
                buildSummaryCard('TOTAL INCOME', totalIncome, incomeColor),
                pw.SizedBox(width: 12),
                buildSummaryCard('TOTAL EXPENSE', totalExpense, expenseColor),
                pw.SizedBox(width: 12),
                buildSummaryCard('AVAILABLE BALANCE', availableBalance, availableBalance >= 0 ? incomeColor : expenseColor),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Row(
              children: [
                buildSummaryCard('TOTAL LENT', outstandingLent, lentColor),
                pw.SizedBox(width: 12),
                buildSummaryCard('TOTAL BORROWED', outstandingBorrowed, borrowedColor),
                pw.Expanded(child: pw.SizedBox()), // Spacer for 3-column alignment
              ],
            ),
            pw.SizedBox(height: 32),

            // Category Breakdown Table
            pw.Text('Expense Breakdown', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: textDark)),
            pw.SizedBox(height: 12),
            if (expenseCategoryTotals.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(color: primaryCard, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8))),
                child: pw.Center(child: pw.Text('No expenses in this period.', style: pw.TextStyle(color: textMuted))),
              )
            else
              pw.TableHelper.fromTextArray(
                context: context,
                headers: ['Category', 'Amount', '% of Total'],
                data: expenseRows,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: textDark, fontSize: 10),
                headerDecoration: pw.BoxDecoration(color: primaryLight),
                cellStyle: pw.TextStyle(color: textDark, fontSize: 10),
                cellPadding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                rowDecoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: primaryLight, width: 1)),
                ),
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight,
                  2: pw.Alignment.centerRight,
                },
                border: null,
              ),
          ];
        },
        footer: buildFooter,
      ),
    );

    // Page 2: Transactions Ledger
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('All Transactions', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: textDark)),
                pw.SizedBox(height: 12),
              ],
            ),
            
            if (activities.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(color: primaryCard, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8))),
                child: pw.Center(child: pw.Text('No transactions found.', style: pw.TextStyle(color: textMuted))),
              )
            else
              pw.Table(
                border: null,
                columnWidths: {
                  0: const pw.FlexColumnWidth(2),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(4),
                  3: const pw.FlexColumnWidth(2.5),
                },
                children: [
                  // Header (Repeating)
                  pw.TableRow(
                    repeat: true,
                    decoration: pw.BoxDecoration(
                      color: primaryLight,
                      border: pw.Border(bottom: pw.BorderSide(color: bgLight, width: 1)),
                    ),
                    children: ['Date', 'Type', 'Description', 'Amount'].map((h) => 
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        child: pw.Text(
                          h, 
                          style: pw.TextStyle(color: textDark, fontWeight: pw.FontWeight.bold, fontSize: 10),
                          textAlign: h == 'Amount' ? pw.TextAlign.right : pw.TextAlign.left,
                        ),
                      )
                    ).toList(),
                  ),
                  // Rows
                  ...activities.map((a) {
                    String typeStr = '';
                    PdfColor badgeColor = primaryColor;
                    PdfColor badgeBg = primaryLight;
                    PdfColor amtColor = textDark;
                    String prefix = '';
                    
                    if (a.type == ActivityType.income) { 
                      typeStr = 'Income'; 
                      badgeColor = incomeColor; 
                      badgeBg = PdfColor.fromHex('#D1FAE5');
                      amtColor = incomeColor; 
                      prefix = '+'; 
                    } else if (a.type == ActivityType.expense) { 
                      typeStr = 'Expense'; 
                      badgeColor = expenseColor; 
                      badgeBg = PdfColor.fromHex('#FEE2E2');
                      amtColor = textDark; 
                      prefix = '-'; 
                    } else if (a.type == ActivityType.lent) { 
                      typeStr = 'Lent'; 
                      badgeColor = lentColor; 
                      badgeBg = PdfColor.fromHex('#FEF3C7');
                      amtColor = textDark; 
                      prefix = '-'; 
                    } else if (a.type == ActivityType.borrowed) { 
                      typeStr = 'Borrowed'; 
                      badgeColor = borrowedColor; 
                      badgeBg = PdfColor.fromHex('#DBEAFE');
                      amtColor = textDark; 
                      prefix = '+'; 
                    } else if (a.type == ActivityType.repayment) { 
                      typeStr = 'Repayment'; 
                      badgeColor = primaryColor; 
                      badgeBg = PdfColor.fromHex('#E0E7FF');
                      amtColor = textDark; 
                      prefix = a.title.startsWith('Repaid to') ? '-' : '+';
                    }

                    return pw.TableRow(
                      decoration: pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide(color: primaryLight, width: 1)),
                      ),
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          child: pw.Text(dateFormat.format(a.date), style: pw.TextStyle(color: textMuted, fontSize: 10)),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          alignment: pw.Alignment.centerLeft,
                          child: pw.Container(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: pw.BoxDecoration(
                              color: badgeBg,
                              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
                            ),
                            child: pw.Text(typeStr, style: pw.TextStyle(color: badgeColor, fontSize: 9, fontWeight: pw.FontWeight.bold)),
                          ),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          child: pw.Text(a.title, style: pw.TextStyle(color: textDark, fontSize: 10)),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text('$prefix${currencyFormat.format(a.amount)}', style: pw.TextStyle(color: amtColor, fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        ),
                      ]
                    );
                  }),
                ]
              ),
          ];
        },
        footer: buildFooter,
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'SpendWise_Report_${periodLabel.replaceAll(' ', '_')}.pdf',
    );
  }
}
