import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/sqlite_transaction_repository.dart';
import 'package:kabal/repositories/transaction_repository.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/transaction_form_sheet.dart';
import 'package:kabal/widgets/transaction_tile.dart';

class KabalApp extends StatefulWidget {
  const KabalApp({super.key, this.transactionRepository});

  final TransactionRepository? transactionRepository;

  @override
  State<KabalApp> createState() => _KabalAppState();
}

class _KabalAppState extends State<KabalApp> {
  late final TransactionRepository _transactionRepository =
      widget.transactionRepository ?? SqliteTransactionRepository();
  final List<TransactionEntry> _transactions = [];
  final List<String> _customCategories = [];
  DateTime _currentMonth = DateTime.now();
  TransactionFilter _filter = TransactionFilter.all;
  int _activeScreen = 0;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final transactions = await _transactionRepository.getAll();
      if (!mounted) return;
      setState(() {
        _transactions
          ..clear()
          ..addAll(transactions);
        _isLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _isLoading = false;
      });
    }
  }

  List<TransactionEntry> get _monthTransactions {
    final items = _transactions.where((tx) {
      return tx.date.year == _currentMonth.year &&
          tx.date.month == _currentMonth.month;
    }).toList();

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  double get _income => _monthTransactions
      .where((tx) => tx.type == TransactionType.income)
      .fold(0, (sum, tx) => sum + tx.amount);

  double get _expense => _monthTransactions
      .where((tx) => tx.type == TransactionType.expense)
      .fold(0, (sum, tx) => sum + tx.amount);

  double get _netFlow => _income - _expense;

  double get _savingsRate => _income > 0 ? (_netFlow / _income) * 100 : 0;

  List<_PieSlice> get _pieData {
    final byCategory = <String, double>{};

    for (final tx in _monthTransactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amount;
    }

    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return entries
        .map((e) => _PieSlice(name: e.key, value: e.value))
        .toList(growable: false);
  }

  List<String> get _insights =>
      buildInsights(_monthTransactions, _income, _expense);

  List<TransactionEntry> get _visibleTransactions {
    switch (_filter) {
      case TransactionFilter.all:
        return _monthTransactions;
      case TransactionFilter.income:
        return _monthTransactions
            .where((t) => t.type == TransactionType.income)
            .toList();
      case TransactionFilter.expense:
        return _monthTransactions
            .where((t) => t.type == TransactionType.expense)
            .toList();
    }
  }

  Future<void> _changeMonth(int delta) async {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + delta,
        1,
      );
    });
  }

  Future<void> _openTransactionForm(
    TransactionType type, {
    TransactionEntry? transaction,
  }) async {
    final result = await showModalBottomSheet<TransactionEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return TransactionFormSheet(
          initialType: type,
          initialDate: transaction?.date ?? DateTime.now(),
          transaction: transaction,
          customCategories: List<String>.from(_customCategories),
          onAddCustomCategory: (value) {
            if (_customCategories.contains(value)) return;
            setState(() {
              _customCategories.add(value);
            });
          },
        );
      },
    );

    if (result != null) {
      try {
        if (transaction == null) {
          final saved = await _transactionRepository.create(result);
          if (!mounted) return;
          setState(() => _transactions.add(saved));
        } else {
          final updateResult = await _transactionRepository.update(result);
          if (!mounted) return;
          setState(() {
            final index = _transactions.indexWhere(
              (entry) => entry.id == updateResult.entry.id,
            );
            if (index == -1) {
              _transactions.add(updateResult.entry);
            } else {
              _transactions[index] = updateResult.entry;
            }
          });
          if (!updateResult.previousQrRemoved) {
            _showMessage(
              'Movimiento actualizado, pero no se pudo borrar el QR anterior.',
            );
          }
        }
      } on Exception catch (error) {
        if (!mounted) return;
        _showMessage('No se pudo guardar el movimiento: $error');
      }
    }
  }

  Future<void> _deleteTransaction(String id) async {
    final index = _transactions.indexWhere((tx) => tx.id == id);
    if (index == -1) return;
    final removed = _transactions.removeAt(index);
    setState(() {});

    try {
      final qrRemoved = await _transactionRepository.delete(id);
      if (!mounted) return;
      if (!qrRemoved) {
        _showMessage(
          'Movimiento eliminado, pero no se pudo borrar su imagen QR.',
        );
      }
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _transactions.add(removed);
      });
      _showMessage('No se pudo eliminar el movimiento: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            SizedBox(height: topPadding),
            _buildHeader(context),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'No se pudieron cargar los movimientos.',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _loadError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.mutedForeground,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadTransactions,
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : IndexedStack(
                      index: _activeScreen,
                      children: [
                        _HomeScreen(
                          currentMonth: _currentMonth,
                          monthTransactions: _monthTransactions,
                          totalIncome: _income,
                          totalExpense: _expense,
                          netFlow: _netFlow,
                          savingsRate: _savingsRate,
                          pieData: _pieData,
                          onPreviousMonth: () => _changeMonth(-1),
                          onNextMonth: () => _changeMonth(1),
                          onOpenIncome: () =>
                              _openTransactionForm(TransactionType.income),
                          onOpenExpense: () =>
                              _openTransactionForm(TransactionType.expense),
                          onGoMovements: () =>
                              setState(() => _activeScreen = 1),
                        ),
                        _MovementsScreen(
                          currentMonth: _currentMonth,
                          visibleTransactions: _visibleTransactions,
                          onPreviousMonth: () => _changeMonth(-1),
                          onNextMonth: () => _changeMonth(1),
                          onFilterChanged: (value) =>
                              setState(() => _filter = value),
                          filter: _filter,
                          onOpenIncome: () =>
                              _openTransactionForm(TransactionType.income),
                          onOpenExpense: () =>
                              _openTransactionForm(TransactionType.expense),
                          onEdit: (transaction) => _openTransactionForm(
                            transaction.type,
                            transaction: transaction,
                          ),
                          onDelete: _deleteTransaction,
                        ),
                        _InsightsScreen(
                          currentMonth: _currentMonth,
                          insights: _insights,
                          totalIncome: _income,
                          totalExpense: _expense,
                          netFlow: _netFlow,
                          savingsRate: _savingsRate,
                          monthTransactions: _monthTransactions,
                          pieData: _pieData,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.flash_on_rounded,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KABAL',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Kabal casero',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
          const Spacer(),
          _HeaderAction(
            icon: Icons.add_rounded,
            onTap: () => _openTransactionForm(TransactionType.expense),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      (0, 'Inicio', Icons.account_balance_wallet_outlined),
      (1, 'Movimientos', Icons.view_list_outlined),
      (2, 'Insights', Icons.auto_awesome_outlined),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final selected = _activeScreen == item.$1;
              return GestureDetector(
                onTap: () => setState(() => _activeScreen = item.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (selected)
                              Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: Color(0x26FFFFFF),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            Icon(
                              item.$3,
                              size: 18,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.mutedForeground,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.primary
                              : AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({
    required this.currentMonth,
    required this.monthTransactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.netFlow,
    required this.savingsRate,
    required this.pieData,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onOpenIncome,
    required this.onOpenExpense,
    required this.onGoMovements,
  });

  final DateTime currentMonth;
  final List<TransactionEntry> monthTransactions;
  final double totalIncome;
  final double totalExpense;
  final double netFlow;
  final double savingsRate;
  final List<_PieSlice> pieData;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onOpenIncome;
  final VoidCallback onOpenExpense;
  final VoidCallback onGoMovements;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        _MonthNav(
          month: currentMonth,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 16),
        _HeroCard(netFlow: netFlow, savingsRate: savingsRate),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Ingresos',
                value: formatCopCompact(totalIncome),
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
                value: formatCopCompact(totalExpense),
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
        if (pieData.isNotEmpty) _PieChartCard(pieData: pieData),
        if (pieData.isNotEmpty) const SizedBox(height: 12),
        _RecentTransactionsCard(
          monthTransactions: monthTransactions,
          onGoMovements: onGoMovements,
        ),
      ],
    );
  }
}

class _MovementsScreen extends StatelessWidget {
  const _MovementsScreen({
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
        _MonthNav(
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
                        color: Color(0x4DFFFFFF),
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

class _InsightsScreen extends StatelessWidget {
  const _InsightsScreen({
    required this.currentMonth,
    required this.insights,
    required this.totalIncome,
    required this.totalExpense,
    required this.netFlow,
    required this.savingsRate,
    required this.monthTransactions,
    required this.pieData,
  });

  final DateTime currentMonth;
  final List<String> insights;
  final double totalIncome;
  final double totalExpense;
  final double netFlow;
  final double savingsRate;
  final List<TransactionEntry> monthTransactions;
  final List<_PieSlice> pieData;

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
                  color: Color(0x4DFFFFFF),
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

class _MonthNav extends StatelessWidget {
  const _MonthNav({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final monoStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w800,
      fontFamily: 'JetBrains Mono',
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _HeaderAction(icon: Icons.chevron_left_rounded, onTap: onPrevious),
        Text(monthLabel(month), style: monoStyle),
        _HeaderAction(icon: Icons.chevron_right_rounded, onTap: onNext),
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
    final accent = positive ? AppColors.income : AppColors.expense;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent.withOpacity(0.18)),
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
                color: accent.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FLUJO NETO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: AppColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${positive ? '+' : ''}${formatCopCompact(netFlow)}',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: accent,
                  fontFamily: 'JetBrains Mono',
                ),
              ),
              const SizedBox(height: 10),
              Text(
                netFlow > 0
                    ? 'Tasa de ahorro ${savingsRate.toStringAsFixed(0)}%'
                    : 'Sin ingresos suficientes o flujo negativo',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedForeground,
                ),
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

class _PieChartCard extends StatelessWidget {
  const _PieChartCard({required this.pieData});

  final List<_PieSlice> pieData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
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
                      color: AppColors.palette[i % AppColors.palette.length],
                      radius: 50,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DISTRIBUCIÓN DE EGRESOS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < pieData.length && i < 5; i++) ...[
                  _LegendRow(
                    label: pieData[i].name,
                    value: formatCopCompact(pieData[i].value),
                    color: AppColors.palette[i % AppColors.palette.length],
                  ),
                  if (i != 4 && i != pieData.length - 1)
                    const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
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
                '${transaction.type == TransactionType.income ? '+' : '−'}${formatCopCompact(transaction.amount)}',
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
                color: Color(0xD9F0F0FA),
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

  final List<_PieSlice> pieData;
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
            style: const TextStyle(fontSize: 12, color: Color(0xCCF0F0FA)),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: color,
            fontFamily: 'JetBrains Mono',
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

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 18, color: AppColors.mutedForeground),
      ),
    );
  }
}

class _PieSlice {
  const _PieSlice({required this.name, required this.value});

  final String name;
  final double value;
}
