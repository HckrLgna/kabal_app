import 'package:flutter/material.dart';
import 'package:kabal/models/category_total.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    required this.currentMonth,
    required this.insights,
    required this.totalIncome,
    required this.totalExpense,
    required this.netFlow,
    required this.savingsRate,
    required this.monthTransactions,
    required this.pieData,
    super.key,
  });

  final DateTime currentMonth;
  final List<String> insights;
  final double totalIncome;
  final double totalExpense;
  final double netFlow;
  final double savingsRate;
  final List<TransactionEntry> monthTransactions;
  final List<CategoryTotal> pieData;

  @override
  Widget build(BuildContext context) {
    final summaryRows = [
      ('Total ingresos', formatCop(totalIncome), AppColors.income),
      ('Total egresos', formatCop(totalExpense), AppColors.expense),
      (
        'Flujo neto',
        '${netFlow >= 0 ? '+' : ''}${formatCop(netFlow)}',
        netFlow >= 0 ? AppColors.income : AppColors.expense,
      ),
      (
        'Tasa de ahorro',
        totalIncome > 0 ? '${savingsRate.toStringAsFixed(1)}%' : '—',
        savingsRate >= 20 ? AppColors.income : AppColors.expense,
      ),
      ('Movimientos', '${monthTransactions.length}', AppColors.primary),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 14,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Insights Kabal',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: AppColors.mutedForeground,
                  ),
                ),
                Text(
                  monthLabel(currentMonth),
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (insights.isEmpty)
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(28),
            child: const Column(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 28,
                  color: AppColors.mutedForeground,
                ),
                SizedBox(height: 8),
                Text(
                  'Agrega movimientos para generar insights personalizados.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < insights.length; i++) ...[
                _InsightCard(index: i + 1, text: insights[i]),
                if (i != insights.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        const SizedBox(height: 12),
        _SummaryCard(rows: summaryRows),
        if (pieData.isNotEmpty) ...[
          const SizedBox(height: 12),
          _CategoryBreakdownCard(pieData: pieData, totalExpense: totalExpense),
        ],
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    final accent = switch (index) {
      1 => AppColors.income,
      2 => AppColors.expense,
      _ => AppColors.primary,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              '$index',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.rows});

  final List<(String, String, Color)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'RESUMEN DEL MES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.mutedForeground,
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      rows[i].$1,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: rows[i].$3,
                      fontFamily: 'JetBrains Mono',
                    ),
                  ),
                ],
              ),
            ),
            if (i != rows.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({
    required this.pieData,
    required this.totalExpense,
  });

  final List<CategoryTotal> pieData;
  final double totalExpense;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'POR CATEGORÍA',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.mutedForeground,
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (var i = 0; i < pieData.length; i++) ...[
                  _CategoryRow(
                    label: pieData[i].name,
                    value: pieData[i].value,
                    totalExpense: totalExpense,
                    color: AppColors.palette[i % AppColors.palette.length],
                  ),
                  if (i != pieData.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.label,
    required this.value,
    required this.totalExpense,
    required this.color,
  });

  final String label;
  final double value;
  final double totalExpense;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percent = totalExpense > 0 ? value / totalExpense : 0;

    return Column(
      children: [
        Row(
          children: [
            Text(
              categoryEmoji[label] ?? '💸',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              formatCopCompact(value),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
                fontFamily: 'JetBrains Mono',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 6,
            value: percent.toDouble(),
            backgroundColor: AppColors.muted,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
