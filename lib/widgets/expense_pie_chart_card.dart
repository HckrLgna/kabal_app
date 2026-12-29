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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gastos por categoría',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          if (pieData.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Los gastos por categoría aparecerán cuando registres un egreso.',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final chart = SizedBox(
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
                            color:
                                AppColors.palette[i % AppColors.palette.length],
                            radius: 50,
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                );
                final legend = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < pieData.length && i < 5; i++) ...[
                      _LegendRow(
                        label: pieData[i].name,
                        value: formatBsCompact(pieData[i].value),
                        color: AppColors.palette[i % AppColors.palette.length],
                      ),
                      if (i != 4 && i != pieData.length - 1)
                        const SizedBox(height: 8),
                    ],
                  ],
                );

                if (constraints.maxWidth < 420) {
                  return Column(
                    children: [
                      chart,
                      const SizedBox(height: 14),
                      SizedBox(width: double.infinity, child: legend),
                    ],
                  );
                }

                return Row(
                  children: [
                    chart,
                    const SizedBox(width: 14),
                    Expanded(child: legend),
                  ],
                );
              },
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
          style: AppTypography.mono(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
