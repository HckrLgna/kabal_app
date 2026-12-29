import 'package:flutter/material.dart';
import 'package:kabal/models/category_total.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/envelope_overview_card.dart';
import 'package:kabal/widgets/expense_pie_chart_card.dart';
import 'package:kabal/widgets/insights_overview_card.dart';
import 'package:kabal/widgets/month_navigation.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({
    required this.currentMonth,
    required this.monthTransactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.netFlow,
    required this.savingsRate,
    required this.pieData,
    required this.envelopes,
    required this.insights,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onOpenIncome,
    required this.onOpenExpense,
    required this.onGoMovements,
    required this.onGoPlan,
    super.key,
  });

  final DateTime currentMonth;
  final List<TransactionEntry> monthTransactions;
  final double totalIncome;
  final double totalExpense;
  final double netFlow;
  final double savingsRate;
  final List<CategoryTotal> pieData;
  final List<EnvelopeSummary> envelopes;
  final List<String> insights;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onOpenIncome;
  final VoidCallback onOpenExpense;
  final VoidCallback onGoMovements;
  final VoidCallback onGoPlan;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        _HeroCard(netFlow: netFlow, savingsRate: savingsRate),
        const SizedBox(height: 16),
        MonthNavigation(
          month: currentMonth,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Ingresos',
                value: formatBsCompact(totalIncome),
                valueColor: AppColors.income,
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.income,
                count: monthTransactions
                    .where((t) => t.type == TransactionType.income)
                    .length,
                onTap: onOpenIncome,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Egresos',
                value: formatBsCompact(totalExpense),
                valueColor: AppColors.expense,
                icon: Icons.trending_down_rounded,
                iconColor: AppColors.expense,
                count: monthTransactions
                    .where((t) => t.type == TransactionType.expense)
                    .length,
                onTap: onOpenExpense,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        EnvelopeOverviewCard(envelopes: envelopes, onViewPlan: onGoPlan),
        const SizedBox(height: 12),
        if (pieData.isNotEmpty) ExpensePieChartCard(pieData: pieData),
        if (pieData.isNotEmpty) const SizedBox(height: 12),
        InsightsOverviewCard(month: currentMonth, insights: insights),
        const SizedBox(height: 12),
        _RecentTransactionsCard(
          monthTransactions: monthTransactions,
          onGoMovements: onGoMovements,
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.netFlow, required this.savingsRate});

  final double netFlow;
  final double savingsRate;

  @override
  Widget build(BuildContext context) {
    final positive = netFlow >= 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF050505), Color(0xFF1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -14,
            right: -14,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FLUJO NETO DEL MES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${positive ? '+' : ''}${formatBsCompact(netFlow)}',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: Colors.white,
                  fontFamily: 'JetBrains Mono',
                ),
              ),
              const SizedBox(height: 10),
              Text(
                netFlow > 0
                    ? 'Tasa de ahorro ${savingsRate.toStringAsFixed(0)}%'
                    : 'Sin ingresos suficientes o flujo negativo',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.valueColor,
    required this.icon,
    required this.iconColor,
    required this.count,
    required this.onTap,
  });

  final String title;
  final String value;
  final Color valueColor;
  final IconData icon;
  final Color iconColor;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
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
                Icon(icon, size: 14, color: iconColor),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: valueColor,
                fontFamily: 'JetBrains Mono',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$count movimientos',
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  const _RecentTransactionsCard({
    required this.monthTransactions,
    required this.onGoMovements,
  });

  final List<TransactionEntry> monthTransactions;
  final VoidCallback onGoMovements;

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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'RECIENTES',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onGoMovements,
                  child: const Text(
                    'Ver todos',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          if (monthTransactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Text(
                'Sin movimientos',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedForeground,
                ),
              ),
            )
          else
            for (var i = 0; i < monthTransactions.take(4).length; i++)
              _TransactionCompactRow(
                transaction: monthTransactions[i],
                showDivider: i < monthTransactions.take(4).length - 1,
              ),
        ],
      ),
    );
  }
}

class _TransactionCompactRow extends StatelessWidget {
  const _TransactionCompactRow({
    required this.transaction,
    required this.showDivider,
  });

  final TransactionEntry transaction;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final accent = transaction.type == TransactionType.income
        ? AppColors.income
        : AppColors.expense;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  categoryEmoji[transaction.category] ??
                      (transaction.type == TransactionType.income
                          ? '💰'
                          : '💸'),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.description.isEmpty
                          ? transaction.category
                          : transaction.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dayLabel(transaction.date)} · ${transaction.category}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.mutedForeground,
                        fontFamily: 'JetBrains Mono',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${transaction.type == TransactionType.income ? '+' : '−'}${formatBsCompact(transaction.amount)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  fontFamily: 'JetBrains Mono',
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}
