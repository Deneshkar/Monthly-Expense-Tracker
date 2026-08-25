import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/constants.dart';

class CategoryPieChart extends StatefulWidget {
  final Map<String, double> categoryTotals;
  final String currencySymbol;

  const CategoryPieChart({super.key, required this.categoryTotals, this.currencySymbol = 'Rs. '});

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.categoryTotals.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'No data available for charts.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
          ),
        ),
      );
    }

    // Create colors dynamically or statically for categories
    final List<Color> colors = [
      AppColors.primary,
      AppColors.accent,
      Colors.teal,
      Colors.orange,
      Colors.purple,
      Colors.cyan,
      Colors.brown,
      Colors.grey,
    ];

    double totalSum = widget.categoryTotals.values.fold(0, (sum, item) => sum + item);

    List<PieChartSectionData> sections = [];
    List<Widget> legendItems = [];
    int colorIndex = 0;

    widget.categoryTotals.forEach((category, total) {
      if (total > 0) {
        final color = colors[colorIndex % colors.length];
        final percentage = (total / totalSum) * 100;
        final isTouched = colorIndex == touchedIndex;
        final radius = isTouched ? 90.0 : 80.0;

        sections.add(
          PieChartSectionData(
            color: color,
            value: total,
            showTitle: false, // Removed in-slice text
            radius: radius,
            borderSide: BorderSide(
              color: Theme.of(context).scaffoldBackgroundColor, // match background for gap
              width: 2,
            ),
          ),
        );

        legendItems.add(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$category: ${widget.currencySymbol}${total.toInt()} (${percentage.toStringAsFixed(1)}%)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isTouched ? FontWeight.bold : FontWeight.normal,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          )
        );

        colorIndex++;
      }
    });

    // 2-column legend
    List<Widget> legendRows = [];
    for (int i = 0; i < legendItems.length; i += 2) {
      legendRows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            children: [
              Expanded(child: legendItems[i]),
              if (i + 1 < legendItems.length)
                Expanded(child: legendItems[i + 1])
              else
                const Spacer(),
            ],
          ),
        )
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 280,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Total amount in the center of the doughnut
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.currencySymbol}${(totalSum / 1000).toStringAsFixed(1)}k',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          touchedIndex = -1;
                          return;
                        }
                        touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                      });
                    },
                  ),
                  sections: sections,
                  sectionsSpace: 0, // Using borderSide for gap instead
                  centerSpaceRadius: 65,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Column(
          children: legendRows,
        ),
      ],
    );
  }
}
