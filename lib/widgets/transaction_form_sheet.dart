import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/income_distribution_field.dart';

class TransactionFormSheet extends StatefulWidget {
  const TransactionFormSheet({
    required this.initialType,
    required this.initialDate,
    required this.categories,
    required this.templates,
    required this.onManageCategories,
    this.transaction,
    super.key,
  });

  final TransactionType initialType;
  final DateTime initialDate;
  final List<Category> categories;
  final List<BudgetTemplate> templates;
  final VoidCallback onManageCategories;
  final TransactionEntry? transaction;

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  late TransactionType _type;
  late DateTime _selectedDate;
  String? _selectedCategoryId;
  String? _selectedTemplateId;
  bool _preserveExistingAllocations = false;
  bool _distributionChanged = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _type = transaction?.type ?? widget.initialType;
    _selectedDate = transaction?.date ?? widget.initialDate;
    _selectedCategoryId = transaction == null
        ? null
        : transaction.categoryId ??
              _categoryIdForName(transaction.category, transaction.type);
    final matchingTemplate = transaction == null
        ? null
        : _matchingTemplate(transaction.allocations);
    _selectedTemplateId = matchingTemplate?.id;
    _preserveExistingAllocations =
        transaction != null &&
        transaction.allocations.isNotEmpty &&
        matchingTemplate == null;
    _amountController.text = transaction?.amount.toString() ?? '';
    _descriptionController.text = transaction?.description ?? '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<Category> get _availableCategories => widget.categories
      .where(
        (category) =>
            category.type == _type &&
            (!category.isArchived ||
                category.id == widget.transaction?.categoryId ||
                (widget.transaction?.categoryId == null &&
                    category.name == widget.transaction?.category)),
      )
      .toList(growable: false);

  Category? get _selectedCategory {
    for (final category in _availableCategories) {
      if (category.id == _selectedCategoryId ||
          (widget.transaction?.categoryId == null &&
              category.name == widget.transaction?.category)) {
        return category;
      }
    }
    return null;
  }

  String? _categoryIdForName(String name, TransactionType type) {
    for (final category in widget.categories) {
      if (category.name == name && category.type == type) return category.id;
    }
    return null;
  }

  BudgetTemplate? _matchingTemplate(List<IncomeAllocation> allocations) {
    for (final template in widget.templates) {
      if (template.allocations.length != allocations.length) continue;
      final matches = template.allocations.every(
        (templateAllocation) => allocations.any(
          (allocation) =>
              allocation.categoryId == templateAllocation.categoryId &&
              (allocation.percentage - templateAllocation.percentage).abs() <
                  0.000001,
        ),
      );
      if (matches) return template;
    }
    return null;
  }

  List<IncomeAllocation> get _selectedAllocations {
    if (_type != TransactionType.income) return const [];
    if (!_distributionChanged && widget.transaction != null) {
      return widget.transaction!.allocations;
    }
    if (_selectedTemplateId != null) {
      for (final template in widget.templates) {
        if (template.id == _selectedTemplateId) return template.allocations;
      }
    }
    if (_preserveExistingAllocations) {
      return widget.transaction?.allocations ?? const [];
    }
    return const [];
  }

  void _selectTemplate(String? value) {
    setState(() {
      _selectedTemplateId = value == null || value.isEmpty || value == '_saved_'
          ? null
          : value;
      _preserveExistingAllocations = value == '_saved_';
      _distributionChanged = true;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('es', 'BO'),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final category = _selectedCategory;
    if (category == null) return;

    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;
    if (amount <= 0) return;

    final existing = widget.transaction;
    Navigator.of(context).pop(
      TransactionEntry(
        id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
        ),
        type: _type,
        amount: amount,
        category: category.name,
        categoryId: category.id,
        description: _descriptionController.text.trim(),
        allocations: _selectedAllocations,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
          child: Form(
            key: _formKey,
            child: ListView(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.mutedForeground.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing ? 'Editar movimiento' : 'Nuevo movimiento',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ToggleButtons(
                  isSelected: [
                    _type == TransactionType.income,
                    _type == TransactionType.expense,
                  ],
                  borderRadius: BorderRadius.circular(18),
                  borderColor: AppColors.border,
                  selectedBorderColor:
                      (_type == TransactionType.income
                              ? AppColors.income
                              : AppColors.expense)
                          .withValues(alpha: 0.35),
                  fillColor:
                      (_type == TransactionType.income
                              ? AppColors.income
                              : AppColors.expense)
                          .withValues(alpha: 0.12),
                  onPressed: (index) {
                    setState(() {
                      _type = index == 0
                          ? TransactionType.income
                          : TransactionType.expense;
                      if (!_availableCategories.any(
                        (category) => category.id == _selectedCategoryId,
                      )) {
                        _selectedCategoryId = null;
                      }
                    });
                  },
                  constraints: const BoxConstraints(minHeight: 48),
                  children: [
                    _TransactionTypeLabel(
                      text: 'Ingreso',
                      icon: Icons.trending_up_rounded,
                      color: AppColors.income,
                      selected: _type == TransactionType.income,
                    ),
                    _TransactionTypeLabel(
                      text: 'Egreso',
                      icon: Icons.trending_down_rounded,
                      color: AppColors.expense,
                      selected: _type == TransactionType.expense,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildAmountField(),
                const SizedBox(height: 14),
                const _FieldLabel('Categoría'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('${_type.name}:${_selectedCategoryId ?? ''}'),
                  initialValue: _selectedCategoryId,
                  isExpanded: true,
                  items: _availableCategories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category.id,
                          child: Text(
                            '${category.emoji} ${category.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedCategoryId = value),
                  decoration: const InputDecoration(hintText: 'Seleccionar...'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Selecciona una categoría'
                      : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onManageCategories();
                    },
                    icon: const Icon(Icons.tune_rounded, size: 16),
                    label: const Text('Gestionar categorías y QRs'),
                  ),
                ),
                if (_type == TransactionType.income) ...[
                  const SizedBox(height: 4),
                  IncomeDistributionField(
                    templates: widget.templates,
                    selectedTemplateId: _selectedTemplateId,
                    preserveExistingAllocations: _preserveExistingAllocations,
                    savedAllocations:
                        widget.transaction?.allocations ?? const [],
                    onChanged: _selectTemplate,
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    hintText: 'Descripción (opcional)...',
                  ),
                ),
                const SizedBox(height: 12),
                _buildDateField(),
                const SizedBox(height: 14),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _type == TransactionType.income
                          ? AppColors.income
                          : AppColors.expense,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _isEditing
                          ? 'Guardar cambios'
                          : 'Agregar ${_type.label.toLowerCase()}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Text(
            'Monto (Bs)',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: AppTypography.mono(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: _type == TransactionType.income
                  ? AppColors.income
                  : AppColors.expense,
            ),
            decoration: const InputDecoration(
              hintText: '0',
              border: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
            validator: (value) {
              final amount = double.tryParse(
                (value ?? '').replaceAll(',', '.'),
              );
              return amount == null || amount <= 0
                  ? 'Ingresa un monto válido'
                  : null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.event_outlined,
              size: 18,
              color: AppColors.mutedForeground,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                longDayLabel(_selectedDate),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
        color: AppColors.mutedForeground,
      ),
    );
  }
}

class _TransactionTypeLabel extends StatelessWidget {
  const _TransactionTypeLabel({
    required this.text,
    required this.icon,
    required this.color,
    required this.selected,
  });

  final String text;
  final IconData icon;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 15,
            color: selected ? color : AppColors.mutedForeground,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: selected ? color : AppColors.mutedForeground,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
