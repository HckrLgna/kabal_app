import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_type.dart';
import 'package:kabal/themes/app_theme.dart';

class CategoryEditorDialog extends StatefulWidget {
  const CategoryEditorDialog({
    required this.categories,
    this.category,
    super.key,
  });

  final List<Category> categories;
  final Category? category;

  @override
  State<CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<CategoryEditorDialog> {
  static const _emojis = [
    '🛒',
    '🚇',
    '🏠',
    '💊',
    '📚',
    '🎬',
    '🐷',
    '🎉',
    '✈️',
    '🧯',
    '🪙',
    '💼',
    '💰',
    '📦',
    '✨',
  ];
  static const _colors = [
    0xFF16A34A,
    0xFF2563EB,
    0xFF7C3AED,
    0xFFDB2777,
    0xFFEA580C,
    0xFF0891B2,
    0xFFCA8A04,
    0xFF475569,
  ];

  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.category?.name ?? '',
  );
  late TransactionType _type = widget.category?.type ?? TransactionType.expense;
  late String _emoji = widget.category?.emoji ?? _emojis.first;
  late int _colorValue = widget.category?.colorValue ?? _colors.first;
  late bool _usesEnvelope = widget.category?.usesEnvelope ?? true;
  late CategoryRollover _rollover =
      widget.category?.rollover ?? CategoryRollover.reset;

  bool get _isEditing => widget.category != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final category = widget.category;
    Navigator.of(context).pop(
      Category(
        id: category?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        type: _type,
        emoji: _emoji,
        colorValue: _colorValue,
        usesEnvelope: _type == TransactionType.expense && _usesEnvelope,
        rollover: _type == TransactionType.expense && _usesEnvelope
            ? _rollover
            : CategoryRollover.reset,
        isPredefined: category?.isPredefined ?? false,
        isArchived: category?.isArchived ?? false,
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
                              _isEditing
                                  ? 'Editar categoría'
                                  : 'Nueva categoría',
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
                        validator: (value) {
                          final name = value?.trim() ?? '';
                          if (name.isEmpty) return 'Ingresa un nombre.';
                          final duplicate = widget.categories.any(
                            (item) =>
                                item.id != widget.category?.id &&
                                item.type == _type &&
                                item.name.toLowerCase() == name.toLowerCase(),
                          );
                          return duplicate ? 'Ya existe esta categoría.' : null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<TransactionType>(
                        initialValue: _type,
                        decoration: const InputDecoration(labelText: 'Tipo'),
                        items: const [
                          DropdownMenuItem(
                            value: TransactionType.expense,
                            child: Text('Egreso'),
                          ),
                          DropdownMenuItem(
                            value: TransactionType.income,
                            child: Text('Ingreso'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _type = value;
                            if (value == TransactionType.income) {
                              _usesEnvelope = false;
                              _rollover = CategoryRollover.reset;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text('Ícono'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final emoji in _emojis)
                            ChoiceChip(
                              label: Text(emoji),
                              selected: emoji == _emoji,
                              onSelected: (_) => setState(() => _emoji = emoji),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Color'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          for (final color in _colors)
                            InkWell(
                              onTap: () => setState(() => _colorValue = color),
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Color(color),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _colorValue == color
                                        ? AppColors.foreground
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (_type == TransactionType.expense) ...[
                        const SizedBox(height: 12),
                        Material(
                          color: AppColors.card,
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Usa sobre'),
                            value: _usesEnvelope,
                            onChanged: (value) => setState(() {
                              _usesEnvelope = value;
                              if (!value) {
                                _rollover = CategoryRollover.reset;
                              }
                            }),
                          ),
                        ),
                        if (_usesEnvelope)
                          DropdownButtonFormField<CategoryRollover>(
                            initialValue: _rollover,
                            decoration: const InputDecoration(
                              labelText: 'Cierre de mes',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: CategoryRollover.reset,
                                child: Text('Reiniciar saldo'),
                              ),
                              DropdownMenuItem(
                                value: CategoryRollover.carry,
                                child: Text('Arrastrar saldo'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _rollover = value);
                              }
                            },
                          ),
                      ],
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
