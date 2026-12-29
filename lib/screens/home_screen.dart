import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/category_total.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/category_qr_repository.dart';
import 'package:kabal/repositories/planning_repository.dart';
import 'package:kabal/repositories/transaction_repository.dart';
import 'package:kabal/screens/home_dashboard_screen.dart';
import 'package:kabal/screens/movements_screen.dart';
import 'package:kabal/screens/plan_screen.dart';
import 'package:kabal/screens/qr_gallery_screen.dart';
import 'package:kabal/services/envelope_calculator.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/home_bottom_navigation.dart';
import 'package:kabal/widgets/home_header.dart';
import 'package:kabal/widgets/category_qr_manager_dialog.dart';
import 'package:kabal/widgets/transaction_form_sheet.dart';

class KabalApp extends StatefulWidget {
  const KabalApp({
    required this.transactionRepository,
    required this.planningRepository,
    required this.categoryQrRepository,
    super.key,
  });

  final TransactionRepository transactionRepository;
  final PlanningRepository planningRepository;
  final CategoryQrRepository categoryQrRepository;

  @override
  State<KabalApp> createState() => _KabalAppState();
}

class _KabalAppState extends State<KabalApp> {
  late final TransactionRepository _transactionRepository =
      widget.transactionRepository;
  late final PlanningRepository _planningRepository = widget.planningRepository;
  late final CategoryQrRepository _categoryQrRepository =
      widget.categoryQrRepository;
  final List<TransactionEntry> _transactions = [];
  List<Category> _categories = [];
  List<CategoryQr> _categoryQrs = [];
  List<BudgetTemplate> _templates = [];
  DateTime _currentMonth = DateTime.now();
  TransactionFilter _filter = TransactionFilter.all;
  HomeDestination _activeDestination = HomeDestination.dashboard;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final transactions = await _transactionRepository.getAll();
      final categories = await _planningRepository.getCategories();
      final templates = await _planningRepository.getTemplates();
      final categoryQrs = await _categoryQrRepository.getAll();
      if (!mounted) return;
      setState(() {
        _transactions
          ..clear()
          ..addAll(transactions);
        _categories = categories;
        _templates = templates;
        _categoryQrs = categoryQrs;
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

  List<EnvelopeSummary> get _envelopes => calculateEnvelopeSummaries(
    categories: _categories,
    transactions: _transactions,
    month: _currentMonth,
  );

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
          categories: _categories,
          templates: _templates,
          onManageCategories: () {
            if (!mounted) return;
            setState(() => _activeDestination = HomeDestination.plan);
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
          final saved = await _transactionRepository.update(result);
          if (!mounted) return;
          setState(() {
            final index = _transactions.indexWhere(
              (entry) => entry.id == saved.id,
            );
            if (index == -1) {
              _transactions.add(saved);
            } else {
              _transactions[index] = saved;
            }
          });
        }
      } on Exception catch (error) {
        if (!mounted) return;
        _showMessage('No se pudo guardar el movimiento: $error');
      }
    }
  }

  Future<void> _saveCategory(Category category) async {
    final saved = await _planningRepository.saveCategory(category);
    if (!mounted) return;
    setState(() {
      final index = _categories.indexWhere((item) => item.id == saved.id);
      final updatedCategories = [..._categories];
      if (index == -1) {
        updatedCategories.add(saved);
      } else {
        updatedCategories[index] = saved;
      }
      _categories = updatedCategories;
      for (var index = 0; index < _transactions.length; index++) {
        final transaction = _transactions[index];
        if (transaction.categoryId == saved.id) {
          _transactions[index] = transaction.copyWith(category: saved.name);
        }
      }
    });
  }

  Future<bool> _deleteCategory(String categoryId) async {
    final deleted = await _planningRepository.deleteCategory(categoryId);
    if (!mounted) return deleted;
    setState(() {
      final index = _categories.indexWhere((item) => item.id == categoryId);
      if (index == -1) return;
      if (deleted) {
        _categories = [..._categories]..removeAt(index);
      } else {
        _categories[index] = _categories[index].copyWith(isArchived: true);
      }
    });
    return deleted;
  }

  Future<void> _saveTemplate(BudgetTemplate template) async {
    final saved = await _planningRepository.saveTemplate(template);
    if (!mounted) return;
    setState(() {
      final index = _templates.indexWhere((item) => item.id == saved.id);
      final updatedTemplates = [..._templates];
      if (index == -1) {
        updatedTemplates.add(saved);
      } else {
        updatedTemplates[index] = saved;
      }
      _templates = updatedTemplates;
    });
  }

  Future<void> _manageCategoryQrs(Category category) async {
    await showDialog<void>(
      context: context,
      builder: (_) => CategoryQrManagerDialog(
        category: category,
        qrs: _categoryQrs
            .where((qr) => qr.categoryId == category.id)
            .toList(growable: false),
        onSave: _saveCategoryQr,
        onDelete: _deleteCategoryQr,
      ),
    );
  }

  Future<void> _chooseCategoryForNewQr() async {
    final categories = _categories
        .where((category) => !category.isArchived)
        .toList(growable: false);
    if (categories.isEmpty) {
      _showMessage('Primero crea una categoría para guardar el QR.');
      setState(() => _activeDestination = HomeDestination.plan);
      return;
    }

    final category = await showDialog<Category>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Selecciona una categoría'),
        children: [
          for (final item in categories)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(item),
              child: Row(
                children: [
                  Text(item.emoji),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item.name)),
                ],
              ),
            ),
        ],
      ),
    );
    if (category == null || !mounted) return;
    await _manageCategoryQrs(category);
  }

  Future<CategoryQrSaveResult> _saveCategoryQr(CategoryQr qr) async {
    final result = await _categoryQrRepository.save(qr);
    if (!mounted) return result;
    setState(() {
      final index = _categoryQrs.indexWhere((item) => item.id == result.qr.id);
      final updatedQrs = [..._categoryQrs];
      if (index == -1) {
        updatedQrs.add(result.qr);
      } else {
        updatedQrs[index] = result.qr;
      }
      _categoryQrs = updatedQrs;
    });
    return result;
  }

  Future<bool> _deleteCategoryQr(String id) async {
    final imageRemoved = await _categoryQrRepository.delete(id);
    if (!mounted) return imageRemoved;
    setState(() {
      _categoryQrs = _categoryQrs.where((qr) => qr.id != id).toList();
    });
    return imageRemoved;
  }

  Future<void> _deleteTemplate(String templateId) async {
    await _planningRepository.deleteTemplate(templateId);
    if (!mounted) return;
    setState(() {
      _templates = _templates.where((item) => item.id != templateId).toList();
    });
  }

  Future<void> _deleteTransaction(String id) async {
    final index = _transactions.indexWhere((tx) => tx.id == id);
    if (index == -1) return;
    final removed = _transactions.removeAt(index);
    setState(() {});

    try {
      await _transactionRepository.delete(id);
      if (!mounted) return;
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
                            const Text('No se pudieron cargar los datos.'),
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
                              onPressed: _loadData,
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
                          envelopes: _envelopes,
                          qrs: _categoryQrs,
                          categories: _categories,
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
                          onGoPlan: () => setState(
                            () => _activeDestination = HomeDestination.plan,
                          ),
                          onGoQrGallery: () => setState(
                            () =>
                                _activeDestination = HomeDestination.qrGallery,
                          ),
                        ),
                        MovementsScreen(
                          currentMonth: _currentMonth,
                          visibleTransactions: _visibleTransactions,
                          categories: _categories,
                          onPreviousMonth: () => _changeMonth(-1),
                          onNextMonth: () => _changeMonth(1),
                          onFilterChanged: (value) =>
                              setState(() => _filter = value),
                          filter: _filter,
                          onEdit: (transaction) => _openTransactionForm(
                            transaction.type,
                            transaction: transaction,
                          ),
                          onDelete: _deleteTransaction,
                        ),
                        QrGalleryScreen(
                          qrs: _categoryQrs,
                          categories: _categories,
                          onAddQr: _chooseCategoryForNewQr,
                        ),
                        PlanScreen(
                          categories: _categories,
                          qrs: _categoryQrs,
                          templates: _templates,
                          envelopes: _envelopes,
                          currentMonth: _currentMonth,
                          onPreviousMonth: () => _changeMonth(-1),
                          onNextMonth: () => _changeMonth(1),
                          onSaveCategory: _saveCategory,
                          onDeleteCategory: _deleteCategory,
                          onManageQrs: _manageCategoryQrs,
                          onSaveTemplate: _saveTemplate,
                          onDeleteTemplate: _deleteTemplate,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        selectedDestination: _activeDestination,
        onAddTransaction: () => _openTransactionForm(TransactionType.expense),
        onDestinationSelected: (destination) {
          setState(() => _activeDestination = destination);
        },
      ),
    );
  }
}
