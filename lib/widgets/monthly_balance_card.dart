import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/balance_evolution_chart.dart';

class MonthlyBalanceCard extends StatelessWidget {
  const MonthlyBalanceCard({
    required this.month,
    required this.transactions,
    required this.netFlow,
    required this.savingsRate,
    required this.totalIncome,
    required this.totalExpense,
    required this.incomeCount,
    required this.expenseCount,
    required this.onOpenIncome,
    required this.onOpenExpense,
    super.key,
  });

  final DateTime month;
  final List<TransactionEntry> transactions;
  final double netFlow;
  final double savingsRate;
  final double totalIncome;
  final double totalExpense;
  final int incomeCount;
  final int expenseCount;
  final VoidCallback onOpenIncome;
  final VoidCallback onOpenExpense;

  @override
  Widget build(BuildContext context) {
    final positive = netFlow > 0;
    final balanced = netFlow == 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.forest, Color(0xFF355A40)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A203B2C),
            blurRadius: 18,
            offset: Offset(0, 8),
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
                color: Colors.white.withValues(alpha: 0.04),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColors.accent,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Balance del mes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE4EEE4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${positive ? '+' : ''}${formatBsCompact(netFlow)}',
                style: AppTypography.mono(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      balanced
                          ? 'Balance equilibrado'
                          : positive
                          ? 'Balance positivo'
                          : 'Balance negativo',
                      style: const TextStyle(
                        color: AppColors.selectedForeground,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      netFlow > 0
                          ? 'Ahorro ${savingsRate.toStringAsFixed(0)}%'
                          : 'Ingresos menos egresos',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFE1EDDE),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.only(top: 14),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFF58725E))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _BalanceStat(
                        title: 'Ingresos',
                        value: totalIncome,
                        count: incomeCount,
                        icon: Icons.arrow_downward_rounded,
                        color: AppColors.accent,
                        onTap: onOpenIncome,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BalanceStat(
                        title: 'Egresos',
                        value: totalExpense,
                        count: expenseCount,
                        icon: Icons.arrow_upward_rounded,
                        color: const Color(0xFFFFD2C2),
                        onTap: onOpenExpense,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              BalanceEvolutionChart(month: month, transactions: transactions),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  const _BalanceStat({
    required this.title,
    required this.value,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final double value;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: color),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFE1EDDE),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatBsCompact(value),
                  style: AppTypography.mono(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$count movimientos',
                style: const TextStyle(fontSize: 10, color: Color(0xFFE1EDDE)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
