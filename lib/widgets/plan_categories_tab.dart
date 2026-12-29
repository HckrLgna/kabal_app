import 'package:flutter/material.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_type.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/category_editor_dialog.dart';
import 'package:kabal/widgets/plan_action_button.dart';
import 'package:kabal/widgets/plan_feedback.dart';

class PlanCategoriesTab extends StatelessWidget {
  const PlanCategoriesTab({
    required this.categories,
    required this.qrCounts,
    required this.onSave,
    required this.onDelete,
    required this.onManageQrs,
    super.key,
  });

  final List<Category> categories;
  final Map<String, int> qrCounts;
  final Future<void> Function(Category) onSave;
  final Future<bool> Function(String) onDelete;
  final Future<void> Function(Category) onManageQrs;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        PlanActionButton(
          label: 'Agregar categoría',
          icon: Icons.add_rounded,
          onTap: () => _editCategory(context),
        ),
        const SizedBox(height: 10),
        for (final category in categories) ...[
          _CategoryTile(
            category: category,
            qrCount: qrCounts[category.id] ?? 0,
            onEdit: () => _editCategory(context, category),
            onToggleArchive: () => _toggleArchive(context, category),
            onManageQrs: () => onManageQrs(category),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Future<void> _editCategory(BuildContext context, [Category? category]) async {
    final result = await showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          CategoryEditorDialog(categories: categories, category: category),
    );
    if (result == null) return;
    try {
      await onSave(result);
    } on Exception catch (error) {
      if (!context.mounted) return;
      showPlanError(context, error);
    }
  }

  Future<void> _toggleArchive(BuildContext context, Category category) async {
    if (!category.isArchived) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Eliminar o archivar categoría'),
          content: Text(
            '“${category.name}” dejará de aparecer al registrar movimientos. '
            'Si ya tiene movimientos, se archivará para conservar su historial.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continuar'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      try {
        final deleted = await onDelete(category.id);
        if (!context.mounted) return;
        showPlanMessage(
          context,
          deleted
              ? 'Categoría eliminada.'
              : 'Categoría archivada para conservar su historial.',
        );
      } on Exception catch (error) {
        if (!context.mounted) return;
        showPlanError(context, error);
      }
      return;
    }

    try {
      await onSave(category.copyWith(isArchived: false));
      if (!context.mounted) return;
      showPlanMessage(context, 'Categoría restaurada.');
    } on Exception catch (error) {
      if (!context.mounted) return;
      showPlanError(context, error);
    }
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.qrCount,
    required this.onEdit,
    required this.onToggleArchive,
    required this.onManageQrs,
  });

  final Category category;
  final int qrCount;
  final VoidCallback onEdit;
  final VoidCallback onToggleArchive;
  final VoidCallback onManageQrs;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(category.colorValue).withValues(alpha: 0.14),
          child: Text(category.emoji),
        ),
        title: Text(category.name),
        subtitle: Text(
          [
            category.type == TransactionType.income ? 'Ingreso' : 'Egreso',
            if (category.usesEnvelope) 'Sobre · ${_rolloverLabel(category)}',
            if (category.isArchived) 'Archivada',
          ].join(' · '),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Acciones de ${category.name}',
          onSelected: (action) {
            if (action == 'qrs') onManageQrs();
            if (action == 'edit') onEdit();
            if (action == 'archive') onToggleArchive();
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'qrs',
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.qr_code_rounded),
                title: Text('Administrar QRs ($qrCount)'),
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.edit_outlined),
                title: Text('Editar'),
              ),
            ),
            PopupMenuItem(
              value: 'archive',
              child: ListTile(
                dense: true,
                leading: Icon(
                  category.isArchived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                ),
                title: Text(category.isArchived ? 'Restaurar' : 'Archivar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _rolloverLabel(Category category) =>
      category.rollover == CategoryRollover.carry
      ? 'arrastra saldo'
      : 'reinicia';
}
