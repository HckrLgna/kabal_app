import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kabal/models/category_total.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class ExpensePieChartCard extends StatelessWidget {
  const ExpensePieChartCard({required this.pieData, super.key});

  final List<CategoryTotal> pieData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            height: 112,
            child: PieChart(
              PieChartData(
                startDegreeOffset: -90,
                centerSpaceRadius: 34,
                sectionsSpace: 3,
                pieTouchData: PieTouchData(enabled: false),
                sections: [
                  for (var i = 0; i < pieData.length; i++)
                    PieChartSectionData(
                      value: pieData[i].value,
                      color: AppColors.palette[i % AppColors.palette.length],
                      radius: 50,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DISTRIBUCIÓN DE EGRESOS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < pieData.length && i < 5; i++) ...[
                  _LegendRow(
                    label: pieData[i].name,
                    value: formatCopCompact(pieData[i].value),
                    color: AppColors.palette[i % AppColors.palette.length],
                  ),
                  if (i != 4 && i != pieData.length - 1)
                    const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.foreground),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: color,
            fontFamily: 'JetBrains Mono',
          ),
        ),
      ],
    );
  }
}
