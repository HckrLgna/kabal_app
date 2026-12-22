import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/qr_attachment_field.dart';

class TransactionFormSheet extends StatefulWidget {
  const TransactionFormSheet({
    required this.initialType,
    required this.initialDate,
    required this.customCategories,
    required this.onAddCustomCategory,
    this.transaction,
    super.key,
  });

  final TransactionType initialType;
  final DateTime initialDate;
  final List<String> customCategories;
  final ValueChanged<String> onAddCustomCategory;
  final TransactionEntry? transaction;

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customCategoryController = TextEditingController();

  late TransactionType _type;
  late DateTime _selectedDate;
  late List<String> _localCustomCategories;
  String? _selectedCategory;
  String? _qrImagePath;
  DateTime? _qrExpirationDate;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _type = transaction?.type ?? widget.initialType;
    _selectedDate = transaction?.date ?? widget.initialDate;
    _localCustomCategories = [...widget.customCategories];
    if (transaction != null &&
        ![
          ...incomeCategories,
          ...expenseCategories,
        ].contains(transaction.category) &&
        !_localCustomCategories.contains(transaction.category)) {
      _localCustomCategories.add(transaction.category);
    }
    _selectedCategory = transaction?.category;
    _amountController.text = transaction?.amount.toString() ?? '';
    _descriptionController.text = transaction?.description ?? '';
    _qrImagePath = transaction?.qrImagePath;
    _qrExpirationDate = transaction?.qrExpirationDate;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  List<String> get _availableCategories => [
    ...(_type == TransactionType.income ? incomeCategories : expenseCategories),
    ..._localCustomCategories,
  ];

  void _addCustomCategory() {
    final value = _customCategoryController.text.trim();
    if (value.isEmpty || _localCustomCategories.contains(value)) return;

    setState(() {
      _localCustomCategories = [..._localCustomCategories, value];
      _selectedCategory = value;
      _customCategoryController.clear();
    });
    widget.onAddCustomCategory(value);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('es', 'CO'),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickQrImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (image == null || !mounted) return;
      setState(() {
        _qrImagePath = image.path;
        _qrExpirationDate = null;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo seleccionar la imagen: $error')),
      );
    }
  }

  Future<void> _pickQrExpirationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _qrExpirationDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('es', 'CO'),
      helpText: 'Vigencia del QR',
    );
    if (picked != null) setState(() => _qrExpirationDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null || _selectedCategory!.trim().isEmpty) return;
    if (_qrImagePath != null && _qrExpirationDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona la vigencia del QR.')),
      );
      return;
    }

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
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        qrImagePath: _qrImagePath,
        qrExpirationDate: _qrExpirationDate,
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
                      color: AppColors.mutedForeground.withOpacity(0.3),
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
                          .withOpacity(0.35),
                  fillColor:
                      (_type == TransactionType.income
                              ? AppColors.income
                              : AppColors.expense)
                          .withOpacity(0.12),
                  onPressed: (index) {
                    setState(() {
                      _type = index == 0
                          ? TransactionType.income
                          : TransactionType.expense;
                      if (!_availableCategories.contains(_selectedCategory)) {
                        _selectedCategory = null;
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
                  key: ValueKey('${_type.name}:${_selectedCategory ?? ''}'),
                  initialValue: _selectedCategory,
                  items: _availableCategories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(
                            '${categoryEmoji[category] ?? ''} $category'.trim(),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedCategory = value),
                  decoration: const InputDecoration(hintText: 'Seleccionar...'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Selecciona una categoría'
                      : null,
                ),
                const SizedBox(height: 12),
                _buildCustomCategoryField(),
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    hintText: 'Descripción (opcional)...',
                  ),
                ),
                const SizedBox(height: 12),
                QrAttachmentField(
                  imagePath: _qrImagePath,
                  expirationDate: _qrExpirationDate,
                  onSelectImage: _pickQrImage,
                  onSelectExpiration: _pickQrExpirationDate,
                  onRemove: () {
                    setState(() {
                      _qrImagePath = null;
                      _qrExpirationDate = null;
                    });
                  },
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
            'Monto COP',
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
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: _type == TransactionType.income
                  ? AppColors.income
                  : AppColors.expense,
              fontFamily: 'JetBrains Mono',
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

  Widget _buildCustomCategoryField() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _customCategoryController,
            decoration: const InputDecoration(hintText: 'Nueva categoría...'),
            onSubmitted: (_) => _addCustomCategory(),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 52,
          height: 52,
          child: ElevatedButton(
            onPressed: _addCustomCategory,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.muted,
              foregroundColor: AppColors.mutedForeground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: AppColors.border),
              ),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.tag_rounded, size: 18),
          ),
        ),
      ],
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
