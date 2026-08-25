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

    // ── Calculations ──────────────────────────────────────────────
    double totalIncome = 0;
    double totalExpense = 0;
    double totalBorrowedReceived = 0;
    double totalLentGiven = 0;
    double totalRepaymentIn = 0;
    double totalRepaymentOut = 0;

    Map<String, double> expenseCategoryTotals = {};

    for (var act in activities) {
      switch (act.type) {
        case ActivityType.income:
          totalIncome += act.amount;
          break;
        case ActivityType.expense:
          totalExpense += act.amount;
          expenseCategoryTotals[act.title] =
              (expenseCategoryTotals[act.title] ?? 0) + act.amount;
          break;
        case ActivityType.borrowed:
          totalBorrowedReceived += act.amount;
          break;
        case ActivityType.lent:
          totalLentGiven += act.amount;
          break;
        case ActivityType.repayment:
          if (act.title.startsWith('Repaid to')) {
            totalRepaymentOut += act.amount;
          } else {
            totalRepaymentIn += act.amount;
          }
          break;
      }
    }

    final totalInflow = totalIncome + totalBorrowedReceived + totalRepaymentIn;
    final totalOutflow = totalExpense + totalLentGiven + totalRepaymentOut;

    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol.contains('Rs.') ? 'Rs. ' : '\$ ',
      decimalDigits: 2,
    );
    final dateFormat = DateFormat.yMMMd();
    final dayFormat = DateFormat('EEEE, MMM d, yyyy');

    // ── Color Palette ─────────────────────────────────────────────
    final primaryDark = PdfColor.fromHex('#1E293B');
    final slate50 = PdfColor.fromHex('#F8FAFC');
    final slate100 = PdfColor.fromHex('#F1F5F9');
    final slate200 = PdfColor.fromHex('#E2E8F0');
    final slate400 = PdfColor.fromHex('#94A3B8');
    final slate500 = PdfColor.fromHex('#64748B');
    final slate900 = PdfColor.fromHex('#0F172A');

    final incomeGreen = PdfColor.fromHex('#10B981');
    final incomeGreenLight = PdfColor.fromHex('#D1FAE5');
    final expenseRed = PdfColor.fromHex('#EF4444');
    final expenseRedLight = PdfColor.fromHex('#FEE2E2');
    final lentAmber = PdfColor.fromHex('#F59E0B');
    final lentAmberLight = PdfColor.fromHex('#FEF3C7');
    final borrowedBlue = PdfColor.fromHex('#3B82F6');
    final borrowedBlueLight = PdfColor.fromHex('#DBEAFE');
    final repayIndigo = PdfColor.fromHex('#6366F1');
    final repayIndigoLight = PdfColor.fromHex('#E0E7FF');


    // ── Helper: Colored accent card ───────────────────────────────
    pw.Widget summaryCard(String label, String value, PdfColor accent,
        {bool compact = false}) {
      return pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            border: pw.Border.all(color: slate200, width: 0.5),
          ),
          child: pw.Row(
            children: [
              pw.Container(
                width: 3,
                height: compact ? 28 : 36,
                decoration: pw.BoxDecoration(
                  color: accent,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text(
                      label,
                      style: pw.TextStyle(
                        color: slate500,
                        fontSize: 7,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      value,
                      style: pw.TextStyle(
                        color: slate900,
                        fontSize: compact ? 12 : 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ── Helper: Horizontal bar ────────────────────────────────────
    pw.Widget barRow(String label, String amount, String pct, double ratio,
        PdfColor barColor) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 5),
        child: pw.Row(
          children: [
            pw.SizedBox(
              width: 80,
              child: pw.Text(label,
                  style: pw.TextStyle(
                      color: slate900, fontSize: 9, fontWeight: pw.FontWeight.bold),
                  maxLines: 1),
            ),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: pw.Container(
                height: 12,
                decoration: pw.BoxDecoration(
                  color: slate100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Align(
                  alignment: pw.Alignment.centerLeft,
                  child: pw.Container(
                    width: (ratio * 1000).clamp(4, 1000).toDouble(),
                    height: 12,
                    decoration: pw.BoxDecoration(
                      color: barColor,
                      borderRadius:
                          const pw.BorderRadius.all(pw.Radius.circular(6)),
                    ),
                  ),
                ),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.SizedBox(
              width: 55,
              child: pw.Text(amount,
                  style: pw.TextStyle(
                      color: slate900, fontSize: 9, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.right),
            ),
            pw.SizedBox(width: 6),
            pw.SizedBox(
              width: 32,
              child: pw.Text(pct,
                  style: pw.TextStyle(color: slate500, fontSize: 8),
                  textAlign: pw.TextAlign.right),
            ),
          ],
        ),
      );
    }

    // ── Helper: Transaction type badge ────────────────────────────
    pw.Widget typeBadge(String label, PdfColor bg, PdfColor fg) {
      return pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: pw.BoxDecoration(
          color: bg,
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        ),
        child: pw.Text(label,
            style: pw.TextStyle(
                color: fg, fontSize: 8, fontWeight: pw.FontWeight.bold)),
      );
    }

    // ── Expense row color helper ──────────────────────────────────
    PdfColor getExpenseBarColor(int index) {
      const colors = [
        '#F97316', // orange
        '#3B82F6', // blue
        '#8B5CF6', // violet
        '#EC4899', // pink
        '#14B8A6', // teal
        '#EF4444', // red
        '#22C55E', // green
        '#6366F1', // indigo
      ];
      return PdfColor.fromHex(colors[index % colors.length]);
    }

    // ── Footer ────────────────────────────────────────────────────
    pw.Widget buildFooter(pw.Context context) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(top: 20),
        padding: const pw.EdgeInsets.only(top: 10),
        decoration: pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: slate200, width: 0.5)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('SpendWise',
                style: pw.TextStyle(
                    color: slate400, fontSize: 8, fontWeight: pw.FontWeight.bold)),
            pw.Text('Generated ${dateFormat.format(DateTime.now())}',
                style: pw.TextStyle(color: slate400, fontSize: 8)),
            pw.Text('${context.pageNumber} / ${context.pagesCount}',
                style: pw.TextStyle(color: slate400, fontSize: 8)),
          ],
        ),
      );
    }

    // ── Page 1: Executive Dashboard ───────────────────────────────
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 28),
        build: (pw.Context context) {
          final sortedCategories = expenseCategoryTotals.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final topCategories = sortedCategories.take(6).toList();
          final maxCatAmount =
              topCategories.isNotEmpty ? topCategories.first.value : 1.0;

          return [
            // ── Header ──
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 16),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                    bottom: pw.BorderSide(color: slate200, width: 1)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        children: [
                          pw.Container(
                            width: 28,
                            height: 28,
                            decoration: pw.BoxDecoration(
                              color: primaryDark,
                              shape: pw.BoxShape.circle,
                            ),
                            child: pw.Center(
                              child: pw.Text('S',
                                  style: pw.TextStyle(
                                      color: PdfColors.white,
                                      fontSize: 14,
                                      fontWeight: pw.FontWeight.bold)),
                            ),
                          ),
                          pw.SizedBox(width: 10),
                          pw.Text('SpendWise',
                              style: pw.TextStyle(
                                  fontSize: 20,
                                  fontWeight: pw.FontWeight.bold,
                                  color: primaryDark)),
                        ],
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text('Financial Report',
                          style: pw.TextStyle(
                              fontSize: 11, color: slate500)),
                    ],
                  ),
                  pw.Container(
                    padding:
                        const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: pw.BoxDecoration(
                      color: slate100,
                      borderRadius:
                          const pw.BorderRadius.all(pw.Radius.circular(16)),
                    ),
                    child: pw.Text(periodLabel,
                        style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: slate900)),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // ── Net Cashflow Hero Card ──
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: primaryDark,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('AVAILABLE BALANCE',
                      style: pw.TextStyle(
                          color: PdfColor.fromHex('#94A3B8'),
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 1.2)),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    '${availableBalance >= 0 ? '+' : ''}${currencyFormat.format(availableBalance)}',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('INFLOW',
                                style: pw.TextStyle(
                                    color: PdfColor.fromHex('#94A3B8'),
                                    fontSize: 7,
                                    fontWeight: pw.FontWeight.bold,
                                    letterSpacing: 0.8)),
                            pw.SizedBox(height: 2),
                            pw.Text(currencyFormat.format(totalInflow),
                                style: pw.TextStyle(
                                    color: incomeGreen,
                                    fontSize: 13,
                                    fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                      ),
                      pw.Container(
                        width: 1,
                        height: 28,
                        color: PdfColor.fromHex('#334155'),
                      ),
                      pw.SizedBox(width: 16),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('OUTFLOW',
                                style: pw.TextStyle(
                                    color: PdfColor.fromHex('#94A3B8'),
                                    fontSize: 7,
                                    fontWeight: pw.FontWeight.bold,
                                    letterSpacing: 0.8)),
                            pw.SizedBox(height: 2),
                            pw.Text(currencyFormat.format(totalOutflow),
                                style: pw.TextStyle(
                                    color: expenseRed,
                                    fontSize: 13,
                                    fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // ── Summary Cards ──
            pw.Row(
              children: [
                summaryCard('INCOME', currencyFormat.format(totalIncome), incomeGreen),
                pw.SizedBox(width: 8),
                summaryCard('EXPENSES', currencyFormat.format(totalExpense), expenseRed),
                pw.SizedBox(width: 8),
                summaryCard('BALANCE', currencyFormat.format(availableBalance),
                    availableBalance >= 0 ? incomeGreen : expenseRed),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Row(
              children: [
                summaryCard('LENT', currencyFormat.format(outstandingLent), lentAmber, compact: true),
                pw.SizedBox(width: 8),
                summaryCard('BORROWED', currencyFormat.format(outstandingBorrowed), borrowedBlue, compact: true),
                pw.SizedBox(width: 8),
                pw.Expanded(child: pw.SizedBox()),
              ],
            ),
            pw.SizedBox(height: 22),

            // ── Spending Insights ──
            pw.Text('Spending Insights',
                style: pw.TextStyle(
                    fontSize: 13, fontWeight: pw.FontWeight.bold, color: slate900)),
            pw.SizedBox(height: 4),
            pw.Text('Top categories by amount',
                style: pw.TextStyle(fontSize: 9, color: slate500)),
            pw.SizedBox(height: 10),
            if (topCategories.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: slate50,
                  borderRadius:
                      const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Center(
                    child: pw.Text('No expenses in this period.',
                        style: pw.TextStyle(color: slate500, fontSize: 10))),
              )
            else
              ...List.generate(topCategories.length, (i) {
                final e = topCategories[i];
                final ratio = maxCatAmount > 0 ? e.value / maxCatAmount : 0.0;
                final pct = totalExpense > 0
                    ? (e.value / totalExpense * 100).toStringAsFixed(1)
                    : '0.0';
                return barRow(
                  e.key,
                  currencyFormat.format(e.value),
                  '$pct%',
                  ratio,
                  getExpenseBarColor(i),
                );
              }),
          ];
        },
        footer: buildFooter,
      ),
    );

    // ── Page 2: Transaction Ledger ────────────────────────────────
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 28),
        build: (pw.Context context) {
          // Group transactions by date
          final Map<String, List<ActivityItem>> grouped = {};
          for (var a in activities) {
            final key = dayFormat.format(a.date);
            grouped.putIfAbsent(key, () => []).add(a);
          }
          final sortedDates = grouped.keys.toList();

          // Period totals for bottom summary
          double periodInflow = 0;
          double periodOutflow = 0;
          for (var a in activities) {
            switch (a.type) {
              case ActivityType.income:
              case ActivityType.borrowed:
              case ActivityType.repayment:
                if (a.type == ActivityType.repayment &&
                    a.title.startsWith('Repaid to')) {
                  periodOutflow += a.amount;
                } else {
                  periodInflow += a.amount;
                }
                break;
              case ActivityType.expense:
              case ActivityType.lent:
                periodOutflow += a.amount;
                break;
            }
          }

          return [
            pw.Text('Transaction History',
                style: pw.TextStyle(
                    fontSize: 16, fontWeight: pw.FontWeight.bold, color: slate900)),
            pw.SizedBox(height: 4),
            pw.Text('${activities.length} transactions in $periodLabel',
                style: pw.TextStyle(fontSize: 9, color: slate500)),
            pw.SizedBox(height: 16),

            if (activities.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: slate50,
                  borderRadius:
                      const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Center(
                    child: pw.Text('No transactions found.',
                        style: pw.TextStyle(color: slate500, fontSize: 11))),
              )
            else
              // Header Row
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                decoration: pw.BoxDecoration(
                  color: slate100,
                  borderRadius:
                      const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                        width: 70,
                        child: pw.Text('DATE',
                            style: pw.TextStyle(
                                color: slate500,
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.5))),
                    pw.SizedBox(
                        width: 55,
                        child: pw.Text('TYPE',
                            style: pw.TextStyle(
                                color: slate500,
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.5))),
                    pw.Expanded(
                        child: pw.Text('DESCRIPTION',
                            style: pw.TextStyle(
                                color: slate500,
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.5))),
                    pw.SizedBox(
                        width: 75,
                        child: pw.Text('AMOUNT',
                            style: pw.TextStyle(
                                color: slate500,
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.5),
                            textAlign: pw.TextAlign.right)),
                  ],
                ),
              ),

            // Date Groups
            ...sortedDates.map((dateStr) {
              final items = grouped[dateStr]!;
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 10),
                  pw.Text(dateStr,
                      style: pw.TextStyle(
                          color: slate900,
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  ...items.map((a) {
                    String typeStr = '';
                    PdfColor badgeBg = slate100;
                    PdfColor badgeFg = slate500;
                    PdfColor amtColor = slate900;
                    String prefix = '';

                    switch (a.type) {
                      case ActivityType.income:
                        typeStr = 'Income';
                        badgeBg = incomeGreenLight;
                        badgeFg = incomeGreen;
                        amtColor = incomeGreen;
                        prefix = '+';
                        break;
                      case ActivityType.expense:
                        typeStr = 'Expense';
                        badgeBg = expenseRedLight;
                        badgeFg = expenseRed;
                        amtColor = slate900;
                        prefix = '-';
                        break;
                      case ActivityType.lent:
                        typeStr = 'Lent';
                        badgeBg = lentAmberLight;
                        badgeFg = lentAmber;
                        amtColor = slate900;
                        prefix = '-';
                        break;
                      case ActivityType.borrowed:
                        typeStr = 'Borrowed';
                        badgeBg = borrowedBlueLight;
                        badgeFg = borrowedBlue;
                        amtColor = slate900;
                        prefix = '+';
                        break;
                      case ActivityType.repayment:
                        typeStr = 'Repayment';
                        badgeBg = repayIndigoLight;
                        badgeFg = repayIndigo;
                        amtColor = slate900;
                        prefix =
                            a.title.startsWith('Repaid to') ? '-' : '+';
                        break;
                    }

                    return pw.Container(
                      padding:
                          const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                            bottom: pw.BorderSide(color: slate200, width: 0.3)),
                      ),
                      child: pw.Row(
                        children: [
                          pw.SizedBox(
                            width: 70,
                            child: pw.Text(dateFormat.format(a.date),
                                style: pw.TextStyle(
                                    color: slate500, fontSize: 9)),
                          ),
                          pw.SizedBox(
                            width: 55,
                            child: typeBadge(typeStr, badgeBg, badgeFg),
                          ),
                          pw.Expanded(
                            child: pw.Text(a.title,
                                style: pw.TextStyle(
                                    color: slate900,
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.normal),
                                maxLines: 1),
                          ),
                          pw.SizedBox(
                            width: 75,
                            child: pw.Text(
                                '$prefix${currencyFormat.format(a.amount)}',
                                style: pw.TextStyle(
                                    color: amtColor,
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold),
                                textAlign: pw.TextAlign.right),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            }),

            // ── Bottom Summary ──
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: primaryDark,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      children: [
                        pw.Text('TRANSACTIONS',
                            style: pw.TextStyle(
                                color: PdfColor.fromHex('#94A3B8'),
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.8)),
                        pw.SizedBox(height: 3),
                        pw.Text('${activities.length}',
                            style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                  pw.Container(
                      width: 1,
                      height: 28,
                      color: PdfColor.fromHex('#334155')),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Column(
                      children: [
                        pw.Text('INFLOW',
                            style: pw.TextStyle(
                                color: PdfColor.fromHex('#94A3B8'),
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.8)),
                        pw.SizedBox(height: 3),
                        pw.Text(currencyFormat.format(periodInflow),
                            style: pw.TextStyle(
                                color: incomeGreen,
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                  pw.Container(
                      width: 1,
                      height: 28,
                      color: PdfColor.fromHex('#334155')),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Column(
                      children: [
                        pw.Text('OUTFLOW',
                            style: pw.TextStyle(
                                color: PdfColor.fromHex('#94A3B8'),
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.8)),
                        pw.SizedBox(height: 3),
                        pw.Text(currencyFormat.format(periodOutflow),
                            style: pw.TextStyle(
                                color: expenseRed,
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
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
