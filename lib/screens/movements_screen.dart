import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/month_navigation.dart';
import 'package:kabal/widgets/transaction_tile.dart';

class MovementsScreen extends StatelessWidget {
  const MovementsScreen({
    required this.currentMonth,
    required this.visibleTransactions,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onFilterChanged,
    required this.filter,
    required this.onOpenIncome,
    required this.onOpenExpense,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final DateTime currentMonth;
  final List<TransactionEntry> visibleTransactions;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<TransactionFilter> onFilterChanged;
  final TransactionFilter filter;
  final VoidCallback onOpenIncome;
  final VoidCallback onOpenExpense;
  final ValueChanged<TransactionEntry> onEdit;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        MonthNavigation(
          month: currentMonth,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 12),
        _FilterPills(active: filter, onChanged: onFilterChanged),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                label: 'Ingreso',
                icon: Icons.trending_up_rounded,
                background: AppColors.income.withOpacity(0.1),
                foreground: AppColors.income,
                onTap: onOpenIncome,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAction(
                label: 'Egreso',
                icon: Icons.trending_down_rounded,
                background: AppColors.expense.withOpacity(0.1),
                foreground: AppColors.expense,
                onTap: onOpenExpense,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: visibleTransactions.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 56),
                  child: Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 30,
                        color: AppColors.mutedForeground,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Sin movimientos',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < visibleTransactions.length; i++)
                      TransactionTile(
                        transaction: visibleTransactions[i],
                        isLast: i == visibleTransactions.length - 1,
                        onEdit: () => onEdit(visibleTransactions[i]),
                        onDelete: onDelete,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: foreground.withOpacity(0.24)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPills extends StatelessWidget {
  const _FilterPills({required this.active, required this.onChanged});

  final TransactionFilter active;
  final ValueChanged<TransactionFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      (TransactionFilter.all, 'Todos'),
      (TransactionFilter.income, 'Ingresos'),
      (TransactionFilter.expense, 'Egresos'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in items) ...[
            ChoiceChip(
              label: Text(item.$2),
              selected: active == item.$1,
              onSelected: (_) => onChanged(item.$1),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
