import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/category_total.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/envelope_overview_card.dart';
import 'package:kabal/widgets/expense_pie_chart_card.dart';
import 'package:kabal/widgets/home_greeting_banner.dart';
import 'package:kabal/widgets/month_navigation.dart';
import 'package:kabal/widgets/monthly_balance_card.dart';
import 'package:kabal/widgets/qr_expiration_overview_card.dart';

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
    required this.qrs,
    required this.categories,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onOpenIncome,
    required this.onOpenExpense,
    required this.onGoMovements,
    required this.onGoPlan,
    required this.onGoQrGallery,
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
  final List<CategoryQr> qrs;
  final List<Category> categories;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onOpenIncome;
  final VoidCallback onOpenExpense;
  final VoidCallback onGoMovements;
  final VoidCallback onGoPlan;
  final VoidCallback onGoQrGallery;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        const HomeGreetingBanner(),
        const SizedBox(height: 14),
        const Text(
          'Tus cuentas, a la cabal.',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Así van tus cuentas, tus sobres y tus QRs este mes.',
          style: TextStyle(color: AppColors.mutedForeground),
        ),
        const SizedBox(height: 16),
        MonthNavigation(
          month: currentMonth,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 14),
        MonthlyBalanceCard(
          month: currentMonth,
          transactions: monthTransactions,
          netFlow: netFlow,
          savingsRate: savingsRate,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          incomeCount: monthTransactions
              .where((t) => t.type == TransactionType.income)
              .length,
          expenseCount: monthTransactions
              .where((t) => t.type == TransactionType.expense)
              .length,
          onOpenIncome: onOpenIncome,
          onOpenExpense: onOpenExpense,
        ),
        const SizedBox(height: 14),
        EnvelopeOverviewCard(envelopes: envelopes, onViewPlan: onGoPlan),
        const SizedBox(height: 14),
        QrExpirationOverviewCard(
          qrs: qrs,
          categories: categories,
          onViewGallery: onGoQrGallery,
        ),
        const SizedBox(height: 14),
        ExpensePieChartCard(pieData: pieData),
        const SizedBox(height: 14),
        _RecentTransactionsCard(
          monthTransactions: monthTransactions,
          onGoMovements: onGoMovements,
        ),
      ],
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
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Movimientos recientes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                GestureDetector(
                  onTap: onGoMovements,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Ver todos'),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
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
                  color: accent.withValues(alpha: 0.12),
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
                      style: AppTypography.mono(
                        fontSize: 10,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${transaction.type == TransactionType.income ? '+' : '−'}${formatBsCompact(transaction.amount)}',
                style: AppTypography.mono(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: accent,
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
