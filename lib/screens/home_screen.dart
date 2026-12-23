import 'package:flutter/material.dart';
import 'package:kabal/models/category_total.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/transaction_repository.dart';
import 'package:kabal/screens/home_dashboard_screen.dart';
import 'package:kabal/screens/insights_screen.dart';
import 'package:kabal/screens/movements_screen.dart';
import 'package:kabal/screens/qr_gallery_screen.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/home_bottom_navigation.dart';
import 'package:kabal/widgets/home_header.dart';
import 'package:kabal/widgets/transaction_form_sheet.dart';

class KabalApp extends StatefulWidget {
  const KabalApp({required this.transactionRepository, super.key});

  final TransactionRepository transactionRepository;

  @override
  State<KabalApp> createState() => _KabalAppState();
}

class _KabalAppState extends State<KabalApp> {
  late final TransactionRepository _transactionRepository =
      widget.transactionRepository;
  final List<TransactionEntry> _transactions = [];
  final List<String> _customCategories = [];
  DateTime _currentMonth = DateTime.now();
  TransactionFilter _filter = TransactionFilter.all;
  HomeDestination _activeDestination = HomeDestination.dashboard;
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

  List<CategoryTotal> get _pieData {
    final byCategory = <String, double>{};

    for (final tx in _monthTransactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amount;
    }

    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return entries
        .map((e) => CategoryTotal(name: e.key, value: e.value))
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
            HomeHeader(
              onNotificationsTap: () => _showMessage(
                'Próximamente recibirás avisos cuando tus QRs estén por vencer.',
              ),
            ),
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
                      index: _activeDestination.index,
                      children: [
                        HomeDashboardScreen(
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
                          onGoMovements: () => setState(
                            () =>
                                _activeDestination = HomeDestination.movements,
                          ),
                        ),
                        MovementsScreen(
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
                        QrGalleryScreen(transactions: _transactions),
                        InsightsScreen(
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
      bottomNavigationBar: HomeBottomNavigation(
        selectedDestination: _activeDestination,
        onDestinationSelected: (destination) {
          setState(() => _activeDestination = destination);
        },
        onAddTransaction: () => _openTransactionForm(TransactionType.expense),
      ),
    );
  }
}
