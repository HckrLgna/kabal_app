import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class MonthCalendarOverview extends StatelessWidget {
  const MonthCalendarOverview({
    required this.month,
    required this.transactions,
    super.key,
  });

  final DateTime month;
  final List<TransactionEntry> transactions;

  static const _weekdays = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sá', 'Do'];

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final leadingDays = DateTime(month.year, month.month, 1).weekday - 1;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.muted,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final weekday in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      weekday,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leadingDays + days,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              if (index < leadingDays) return const SizedBox.shrink();
              final day = index - leadingDays + 1;
              final dayTransactions = transactions.where(
                (transaction) =>
                    transaction.date.year == month.year &&
                    transaction.date.month == month.month &&
                    transaction.date.day == day,
              );
              final hasIncome = dayTransactions.any(
                (transaction) => transaction.type == TransactionType.income,
              );
              final hasExpense = dayTransactions.any(
                (transaction) => transaction.type == TransactionType.expense,
              );

              return Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (hasIncome) _DayMarker(color: AppColors.income),
                        if (hasIncome && hasExpense) const SizedBox(width: 3),
                        if (hasExpense) _DayMarker(color: AppColors.expense),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _CalendarLegend(color: AppColors.income, label: 'Ingreso'),
              _CalendarLegend(color: AppColors.expense, label: 'Egreso'),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Calendario de consulta · Próximamente podrás filtrar por día.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

class _DayMarker extends StatelessWidget {
  const _DayMarker({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 5,
    height: 5,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _DayMarker(color: color),
      const SizedBox(width: 5),
      Text(
        label,
        style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground),
      ),
    ],
  );
}
