import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class BalanceEvolutionChart extends StatelessWidget {
  const BalanceEvolutionChart({
    required this.month,
    required this.transactions,
    super.key,
  });

  final DateTime month;
  final List<TransactionEntry> transactions;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final now = DateTime.now();
    final isCurrentMonth = now.year == month.year && now.month == month.month;
    final lastTransactionDay = transactions.fold<int>(
      0,
      (latest, transaction) => math.max(latest, transaction.date.day),
    );
    final visibleDays = isCurrentMonth
        ? math.max(now.day, lastTransactionDay)
        : daysInMonth;
    final dailyTotals = List<double>.filled(visibleDays, 0);

    for (final transaction in transactions) {
      if (transaction.date.year != month.year ||
          transaction.date.month != month.month ||
          transaction.date.day > visibleDays) {
        continue;
      }
      final amount = transaction.type == TransactionType.income
          ? transaction.amount
          : -transaction.amount;
      dailyTotals[transaction.date.day - 1] += amount;
    }

    var balance = 0.0;
    final spots = <FlSpot>[const FlSpot(0, 0)];
    for (var index = 0; index < dailyTotals.length; index++) {
      balance += dailyTotals[index];
      spots.add(FlSpot(index + 1, balance));
    }

    final values = spots.map((spot) => spot.y);
    final minimum = math.min(0, values.reduce(math.min));
    final maximum = math.max(0, values.reduce(math.max));
    final range = maximum - minimum;
    final verticalPadding = range == 0 ? 1.0 : range * 0.12;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.circle, color: AppColors.accent, size: 9),
            SizedBox(width: 8),
            Text(
              'Evolución del saldo',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFFE4EEE4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          height: 118,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: visibleDays.toDouble(),
              minY: minimum - verticalPadding,
              maxY: maximum + verticalPadding,
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: range == 0 ? 1 : range / 3,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: const Color(0xFF54715D),
                  strokeWidth: 1,
                  dashArray: [4, 5],
                ),
              ),
              titlesData: const FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineTouchData: const LineTouchData(enabled: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppColors.accent,
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (spot, barData) =>
                        spot.x == barData.spots.last.x,
                    getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                      radius: 3.5,
                      color: AppColors.accent,
                      strokeWidth: 2,
                      strokeColor: AppColors.forest,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.accent.withValues(alpha: 0.28),
                        AppColors.accent.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final day in _labelDays(visibleDays))
                Text(
                  '${day.toString().padLeft(2, '0')} ${_monthAbbreviation(month.month)}',
                  style: AppTypography.mono(
                    fontSize: 9,
                    color: const Color(0xFFDBE9DC),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<int> _labelDays(int count) => {
    1,
    (count / 3).ceil().clamp(1, count),
    (count * 2 / 3).ceil().clamp(1, count),
    count,
  }.toList();

  String _monthAbbreviation(int month) {
    const abbreviations = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return abbreviations[month - 1];
  }
}
