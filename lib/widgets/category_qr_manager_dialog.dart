import 'package:flutter/material.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/category_qr_repository.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/category_qr_editor_dialog.dart';

class CategoryQrManagerDialog extends StatefulWidget {
  const CategoryQrManagerDialog({
    required this.category,
    required this.qrs,
    required this.onSave,
    required this.onDelete,
    super.key,
  });

  final Category category;
  final List<CategoryQr> qrs;
  final Future<CategoryQrSaveResult> Function(CategoryQr) onSave;
  final Future<bool> Function(String) onDelete;

  @override
  State<CategoryQrManagerDialog> createState() =>
      _CategoryQrManagerDialogState();
}

class _CategoryQrManagerDialogState extends State<CategoryQrManagerDialog> {
  late final List<CategoryQr> _qrs = [...widget.qrs];

  Future<void> _editQr([CategoryQr? qr]) async {
    final result = await showDialog<CategoryQr>(
      context: context,
      builder: (_) => CategoryQrEditorDialog(category: widget.category, qr: qr),
    );
    if (result == null) return;
    try {
      final saveResult = await widget.onSave(result);
      if (!mounted) return;
      setState(() {
        final index = _qrs.indexWhere((item) => item.id == saveResult.qr.id);
        if (index < 0) {
          _qrs.add(saveResult.qr);
        } else {
          _qrs[index] = saveResult.qr;
        }
        _sortQrs();
      });
      if (!saveResult.previousImageRemoved) {
        _showMessage(
          'QR guardado, pero no se pudo retirar la imagen anterior.',
        );
      }
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('No se pudo guardar el QR: $error');
    }
  }

  Future<void> _deleteQr(CategoryQr qr) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar QR'),
        content: Text('¿Eliminar “${qr.alias}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final imageRemoved = await widget.onDelete(qr.id);
      if (!mounted) return;
      setState(() => _qrs.removeWhere((item) => item.id == qr.id));
      if (!imageRemoved) {
        _showMessage('QR eliminado, pero no se pudo retirar su imagen.');
      }
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('No se pudo eliminar el QR: $error');
    }
  }

  void _sortQrs() => _qrs.sort(
    (a, b) => a.alias.toLowerCase().compareTo(b.alias.toLowerCase()),
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    return AlertDialog(
      title: Text('QRs · ${category.name}'),
      content: SizedBox(
        width: 460,
        height: 360,
        child: Column(
          children: [
            OutlinedButton.icon(
              onPressed: _editQr,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar QR'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _qrs.isEmpty
                  ? const Center(
                      child: Text(
                        'Esta categoría todavía no tiene QRs.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _qrs.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (context, index) {
                        final qr = _qrs[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.qr_code_rounded),
                          title: Text(qr.alias),
                          subtitle: Text(
                            [
                              ?qr.bank,
                              if (qr.expirationDate case final expiration?)
                                'Vence ${dayLabel(expiration)}'
                              else
                                'Sin vencimiento',
                            ].join(' · '),
                          ),
                          onTap: () => _editQr(qr),
                          trailing: IconButton(
                            tooltip: 'Eliminar ${qr.alias}',
                            onPressed: () => _deleteQr(qr),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}
