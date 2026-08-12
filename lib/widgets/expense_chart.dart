import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/constants.dart';

class CategoryPieChart extends StatelessWidget {
  final Map<String, double> categoryTotals;

  const CategoryPieChart({super.key, required this.categoryTotals});

  @override
  Widget build(BuildContext context) {
    if (categoryTotals.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'No data available for charts.',
            style: TextStyle(color: Colors.grey),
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

    List<PieChartSectionData> sections = [];
    int colorIndex = 0;

    categoryTotals.forEach((category, total) {
      if (total > 0) {
        sections.add(
          PieChartSectionData(
            color: colors[colorIndex % colors.length],
            value: total,
            title: '${category}\n${(total / 1000).toStringAsFixed(1)}k', // Simplistic label
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
        colorIndex++;
      }
    });

    return SizedBox(
      height: 250,
      child: PieChart(
        PieChartData(
          sections: sections,
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }
}
