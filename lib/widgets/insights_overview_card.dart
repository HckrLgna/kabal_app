import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class InsightsOverviewCard extends StatelessWidget {
  const InsightsOverviewCard({
    required this.month,
    required this.insights,
    super.key,
  });

  final DateTime month;
  final List<String> insights;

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
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Insights del mes',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                monthLabel(month),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (insights.isEmpty)
            const Text(
              'Agrega movimientos para generar insights personalizados.',
              style: TextStyle(color: AppColors.mutedForeground),
            )
          else
            for (var index = 0; index < insights.length; index++) ...[
              if (index > 0) const Divider(height: 18, color: AppColors.border),
              Text(
                insights[index],
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ],
        ],
      ),
    );
  }
}
