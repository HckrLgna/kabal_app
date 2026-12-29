import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class EnvelopeOverviewCard extends StatelessWidget {
  const EnvelopeOverviewCard({
    required this.envelopes,
    this.onViewPlan,
    super.key,
  });

  final List<EnvelopeSummary> envelopes;
  final VoidCallback? onViewPlan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mis sobres',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Tu presupuesto, categoría por categoría.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (onViewPlan != null)
                TextButton.icon(
                  onPressed: onViewPlan,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: const Text('Ver sobres'),
                ),
            ],
          ),
          if (envelopes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Aún no hay sobres asignados. Usa una plantilla al registrar un ingreso.',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
            )
          else
            for (var index = 0; index < envelopes.length; index++) ...[
              _EnvelopeRow(summary: envelopes[index]),
              if (index < envelopes.length - 1)
                const Divider(height: 22, color: AppColors.border),
            ],
        ],
      ),
    );
  }
}

class _EnvelopeRow extends StatelessWidget {
  const _EnvelopeRow({required this.summary});

  final EnvelopeSummary summary;

  @override
  Widget build(BuildContext context) {
    final category = summary.category;
    final accent = Color(category.colorValue);
    final progress = summary.assigned > 0
        ? (summary.spent / summary.assigned).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: accent.withValues(alpha: 0.14),
              child: Text(category.emoji, style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                category.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              formatBs(summary.available),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: summary.available < 0
                    ? AppColors.expense
                    : AppColors.foreground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Asignado ${formatBs(summary.assigned)} '
          '(${summary.percentageOfIncome.toStringAsFixed(1)}% de ingresos)'
          '${summary.carried == 0 ? '' : ' · Arrastre ${formatBs(summary.carried)}'}'
          ' · Gastado ${formatBs(summary.spent)}',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.mutedForeground,
          ),
        ),
        if (summary.assigned > 0) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: progress,
              backgroundColor: AppColors.muted,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ],
      ],
    );
  }
}
