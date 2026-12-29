import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/themes/app_theme.dart';

class BudgetTemplateEditorDialog extends StatefulWidget {
  const BudgetTemplateEditorDialog({
    required this.categories,
    this.template,
    super.key,
  });

  final List<Category> categories;
  final BudgetTemplate? template;

  @override
  State<BudgetTemplateEditorDialog> createState() =>
      _BudgetTemplateEditorDialogState();
}

class _BudgetTemplateEditorDialogState
    extends State<BudgetTemplateEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.template?.name ?? '',
  );
  final Map<String, TextEditingController> _percentageControllers = {};
  late final Set<String> _selectedCategoryIds;
  String? _percentageError;

  @override
  void initState() {
    super.initState();
    final allocations = widget.template?.allocations ?? const [];
    final initialPercentages = {
      for (final allocation in allocations)
        allocation.categoryId: allocation.percentage,
    };
    _selectedCategoryIds = initialPercentages.keys.toSet();
    for (final category in widget.categories) {
      _percentageControllers[category.id] = TextEditingController(
        text: initialPercentages[category.id]?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final controller in _percentageControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double get _totalPercentage => widget.categories
      .where((category) => _selectedCategoryIds.contains(category.id))
      .fold(
        0,
        (sum, category) =>
            sum +
            (double.tryParse(
                  _percentageControllers[category.id]!.text.replaceAll(
                    ',',
                    '.',
                  ),
                ) ??
                0),
      );

  void _toggleCategory(String categoryId, bool selected) {
    setState(() {
      final controller = _percentageControllers[categoryId]!;
      if (selected) {
        _selectedCategoryIds.add(categoryId);
        controller.text = '10';
      } else {
        _selectedCategoryIds.remove(categoryId);
        controller.clear();
      }
      _percentageError = null;
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final allocations = <IncomeAllocation>[];
    for (final category in widget.categories) {
      final raw = _percentageControllers[category.id]!.text.trim();
      if (raw.isEmpty) continue;
      final percentage = double.tryParse(raw.replaceAll(',', '.'));
      if (percentage == null || !percentage.isFinite || percentage <= 0) {
        setState(() => _percentageError = 'Usa porcentajes mayores que 0.');
        return;
      }
      allocations.add(
        IncomeAllocation(categoryId: category.id, percentage: percentage),
      );
    }
    if (allocations.isEmpty) {
      setState(() => _percentageError = 'Selecciona al menos una categoría.');
      return;
    }
    final total = allocations.fold<double>(
      0,
      (sum, allocation) => sum + allocation.percentage,
    );
    if (total > 100.000001) {
      setState(() => _percentageError = 'El total no puede superar 100%.');
      return;
    }

    Navigator.of(context).pop(
      BudgetTemplate(
        id:
            widget.template?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        allocations: allocations,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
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
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.mutedForeground.withValues(
                              alpha: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.template == null
                                  ? 'Nueva plantilla'
                                  : 'Editar plantilla',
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
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        autofocus: true,
                        inputFormatters: [LengthLimitingTextInputFormatter(32)],
                        decoration: const InputDecoration(labelText: 'Nombre'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Ingresa un nombre.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      for (final category in widget.categories)
                        Row(
                          children: [
                            Expanded(
                              child: Material(
                                color: AppColors.card,
                                child: CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: _selectedCategoryIds.contains(
                                    category.id,
                                  ),
                                  title: Text(
                                    '${category.emoji} ${category.name}',
                                  ),
                                  onChanged: (selected) => _toggleCategory(
                                    category.id,
                                    selected ?? false,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: TextField(
                                controller: _percentageControllers[category.id],
                                enabled: _selectedCategoryIds.contains(
                                  category.id,
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d{0,3}[,.]?\d{0,2}'),
                                  ),
                                ],
                                decoration: const InputDecoration(
                                  suffixText: '%',
                                  isDense: true,
                                ),
                                onChanged: (_) => setState(() {
                                  _percentageError = null;
                                }),
                              ),
                            ),
                          ],
                        ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Total: ${_totalPercentage.toStringAsFixed(1)}% / 100%',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _totalPercentage > 100
                                ? AppColors.expense
                                : AppColors.mutedForeground,
                          ),
                        ),
                      ),
                      if (_percentageError != null)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _percentageError!,
                            style: const TextStyle(color: AppColors.expense),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        child: const Text('Guardar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
