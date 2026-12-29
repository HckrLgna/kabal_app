import 'package:flutter/material.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/month_calendar_overview.dart';
import 'package:kabal/widgets/month_navigation.dart';
import 'package:kabal/widgets/transaction_tile.dart';

enum _MovementsView { calendar, list }

class MovementsScreen extends StatefulWidget {
  const MovementsScreen({
    required this.currentMonth,
    required this.visibleTransactions,
    required this.categories,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onFilterChanged,
    required this.filter,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final DateTime currentMonth;
  final List<TransactionEntry> visibleTransactions;
  final List<Category> categories;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<TransactionFilter> onFilterChanged;
  final TransactionFilter filter;
  final ValueChanged<TransactionEntry> onEdit;
  final ValueChanged<String> onDelete;

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen> {
  _MovementsView _view = _MovementsView.calendar;
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories
        .where((category) => !category.isArchived)
        .toList(growable: false);
    final categoryFilterIsValid = categories.any(
      (category) => category.id == _selectedCategoryId,
    );
    final selectedCategoryId = categoryFilterIsValid
        ? _selectedCategoryId
        : null;
    final filteredTransactions = widget.visibleTransactions
        .where(
          (transaction) =>
              selectedCategoryId == null ||
              transaction.categoryId == selectedCategoryId ||
              (transaction.categoryId == null &&
                  categories.any(
                    (category) =>
                        category.id == selectedCategoryId &&
                        category.name == transaction.category,
                  )),
        )
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: [
        const Text(
          'Movimientos',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Consulta y organiza tus ingresos y egresos.',
          style: TextStyle(color: AppColors.mutedForeground),
        ),
        const SizedBox(height: 16),
        MonthNavigation(
          month: widget.currentMonth,
          onPrevious: widget.onPreviousMonth,
          onNext: widget.onNextMonth,
        ),
        const SizedBox(height: 12),
        _ViewSelector(
          selected: _view,
          onSelected: (view) => setState(() => _view = view),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final filters = [
              _TypeFilter(
                selected: widget.filter,
                onChanged: widget.onFilterChanged,
              ),
              _CategoryFilter(
                categories: categories,
                selectedId: selectedCategoryId,
                onChanged: (id) => setState(() => _selectedCategoryId = id),
              ),
              const _BankFilterPlaceholder(),
            ];

            if (constraints.maxWidth >= 560) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var index = 0; index < filters.length; index++) ...[
                    if (index > 0) const SizedBox(width: 8),
                    Expanded(child: filters[index]),
                  ],
                ],
              );
            }
            return Column(
              children: [
                for (final filter in filters) ...[
                  filter,
                  const SizedBox(height: 8),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        if (_view == _MovementsView.calendar) ...[
          MonthCalendarOverview(
            month: widget.currentMonth,
            transactions: filteredTransactions,
          ),
          const SizedBox(height: 16),
        ],
        _TransactionList(
          transactions: filteredTransactions,
          onEdit: widget.onEdit,
          onDelete: widget.onDelete,
        ),
      ],
    );
  }
}

class _ViewSelector extends StatelessWidget {
  const _ViewSelector({required this.selected, required this.onSelected});

  final _MovementsView selected;
  final ValueChanged<_MovementsView> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<_MovementsView>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: _MovementsView.calendar,
          icon: Icon(Icons.calendar_month_outlined),
          label: Text('Calendario'),
        ),
        ButtonSegment(
          value: _MovementsView.list,
          icon: Icon(Icons.view_list_rounded),
          label: Text('Lista'),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onSelected(selection.first),
    );
  }
}

class _TypeFilter extends StatelessWidget {
  const _TypeFilter({required this.selected, required this.onChanged});

  final TransactionFilter selected;
  final ValueChanged<TransactionFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TransactionFilter>(
      initialValue: selected,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Tipo'),
      items: const [
        DropdownMenuItem(
          value: TransactionFilter.all,
          child: Text('Todos los tipos', overflow: TextOverflow.ellipsis),
        ),
        DropdownMenuItem(
          value: TransactionFilter.income,
          child: Text('Ingresos'),
        ),
        DropdownMenuItem(
          value: TransactionFilter.expense,
          child: Text('Egresos'),
        ),
      ],
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      initialValue: selectedId,
      hint: const Text('Todas las categorías'),
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Categoría'),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('Todas las categorías', overflow: TextOverflow.ellipsis),
        ),
        for (final category in categories)
          DropdownMenuItem<String?>(
            value: category.id,
            child: Text(
              '${category.emoji} ${category.name}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

class _BankFilterPlaceholder extends StatelessWidget {
  const _BankFilterPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const InputDecorator(
      decoration: InputDecoration(
        labelText: 'Banco',
        enabled: false,
        suffixIcon: Icon(Icons.lock_outline_rounded, size: 18),
      ),
      child: Text(
        'Próximamente',
        style: TextStyle(color: AppColors.mutedForeground),
      ),
    );
  }
}

class _TransactionList extends StatelessWidget {
  const _TransactionList({
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
  });

  final List<TransactionEntry> transactions;
  final ValueChanged<TransactionEntry> onEdit;
  final ValueChanged<String> onDelete;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Todos los días',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Text(
                'No hay movimientos para mostrar.',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
            )
          else
            for (var index = 0; index < transactions.length; index++)
              TransactionTile(
                transaction: transactions[index],
                isLast: index == transactions.length - 1,
                onEdit: () => onEdit(transactions[index]),
                onDelete: onDelete,
              ),
        ],
      ),
    );
  }
}
