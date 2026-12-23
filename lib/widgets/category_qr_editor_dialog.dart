import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class CategoryQrEditorDialog extends StatefulWidget {
  const CategoryQrEditorDialog({required this.category, this.qr, super.key});

  final Category category;
  final CategoryQr? qr;

  @override
  State<CategoryQrEditorDialog> createState() => _CategoryQrEditorDialogState();
}

class _CategoryQrEditorDialogState extends State<CategoryQrEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _aliasController = TextEditingController(
    text: widget.qr?.alias ?? '',
  );
  late final _bankController = TextEditingController(
    text: widget.qr?.bank ?? '',
  );
  String? _imagePath;
  DateTime? _expirationDate;
  String? _imageError;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.qr?.imagePath;
    _expirationDate = widget.qr?.expirationDate;
  }

  @override
  void dispose() {
    _aliasController.dispose();
    _bankController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (image == null || !mounted) return;
      setState(() {
        _imagePath = image.path;
        _imageError = null;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo seleccionar el QR: $error')),
      );
    }
  }

  Future<void> _pickExpirationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expirationDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('es', 'BO'),
      helpText: 'Vigencia del QR',
    );
    if (picked != null && mounted) {
      setState(() => _expirationDate = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final imagePath = _imagePath;
    if (imagePath == null) {
      setState(() => _imageError = 'Selecciona una imagen para el QR.');
      return;
    }

    Navigator.of(context).pop(
      CategoryQr(
        id: widget.qr?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        categoryId: widget.category.id,
        alias: _aliasController.text.trim(),
        bank: _bankController.text.trim().isEmpty
            ? null
            : _bankController.text.trim(),
        imagePath: imagePath,
        expirationDate: _expirationDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = _imagePath;

    return AlertDialog(
      title: Text(widget.qr == null ? 'Nuevo QR' : 'Editar QR'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.category.emoji} ${widget.category.name}',
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _aliasController,
                  autofocus: true,
                  maxLength: 40,
                  decoration: const InputDecoration(labelText: 'Alias'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ingresa un alias.'
                      : null,
                ),
                TextField(
                  controller: _bankController,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Banco o billetera (opcional)',
                  ),
                ),
                const SizedBox(height: 8),
                if (imagePath == null)
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.qr_code_rounded),
                    label: const Text('Seleccionar imagen QR'),
                  )
                else
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(imagePath),
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox(
                            width: 88,
                            height: 88,
                            child: Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Cambiar imagen'),
                        ),
                      ),
                    ],
                  ),
                if (_imageError case final error?) ...[
                  const SizedBox(height: 6),
                  Text(error, style: const TextStyle(color: AppColors.expense)),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickExpirationDate,
                        icon: const Icon(Icons.event_outlined),
                        label: Text(
                          _expirationDate == null
                              ? 'Añadir vencimiento'
                              : 'Vence ${dayLabel(_expirationDate!)}',
                        ),
                      ),
                    ),
                    if (_expirationDate != null)
                      IconButton(
                        tooltip: 'Quitar vencimiento',
                        onPressed: () => setState(() => _expirationDate = null),
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                ),
                const Text(
                  'La fecha de vencimiento es opcional.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
