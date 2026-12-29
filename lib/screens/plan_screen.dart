import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/transaction_type.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/budget_template_editor_dialog.dart';
import 'package:kabal/widgets/category_editor_dialog.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({
    required this.categories,
    required this.qrs,
    required this.templates,
    required this.onSaveCategory,
    required this.onDeleteCategory,
    required this.onManageQrs,
    required this.onSaveTemplate,
    required this.onDeleteTemplate,
    super.key,
  });

  final List<Category> categories;
  final List<CategoryQr> qrs;
  final List<BudgetTemplate> templates;
  final Future<void> Function(Category) onSaveCategory;
  final Future<bool> Function(String) onDeleteCategory;
  final Future<void> Function(Category) onManageQrs;
  final Future<void> Function(BudgetTemplate) onSaveTemplate;
  final Future<void> Function(String) onDeleteTemplate;

  @override
  Widget build(BuildContext context) {
    final envelopeCategories = categories
        .where(
          (category) =>
              !category.isArchived &&
              category.type == TransactionType.expense &&
              category.usesEnvelope,
        )
        .toList(growable: false);
    final qrCounts = <String, int>{};
    for (final qr in qrs) {
      qrCounts.update(qr.categoryId, (count) => count + 1, ifAbsent: () => 1);
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Plan y categorías',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const TabBar(
            tabs: [
              Tab(text: 'Categorías'),
              Tab(text: 'Plantillas'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _CategoriesTab(
                  categories: categories,
                  qrCounts: qrCounts,
                  onSave: onSaveCategory,
                  onDelete: onDeleteCategory,
                  onManageQrs: onManageQrs,
                ),
                _TemplatesTab(
                  templates: templates,
                  categories: envelopeCategories,
                  allCategories: categories,
                  onSave: onSaveTemplate,
                  onDelete: onDeleteTemplate,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesTab extends StatelessWidget {
  const _CategoriesTab({
    required this.categories,
    required this.qrCounts,
    required this.onSave,
    required this.onDelete,
    required this.onManageQrs,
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
        _PlanAction(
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
    final result = await showDialog<Category>(
      context: context,
      builder: (_) =>
          CategoryEditorDialog(categories: categories, category: category),
    );
    if (result == null) return;
    try {
      await onSave(result);
    } on Exception catch (error) {
      if (!context.mounted) return;
      _showError(context, error);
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
        _showMessage(
          context,
          deleted
              ? 'Categoría eliminada.'
              : 'Categoría archivada para conservar su historial.',
        );
      } on Exception catch (error) {
        if (!context.mounted) return;
        _showError(context, error);
      }
      return;
    }

    try {
      await onSave(category.copyWith(isArchived: false));
      if (!context.mounted) return;
      _showMessage(context, 'Categoría restaurada.');
    } on Exception catch (error) {
      if (!context.mounted) return;
      _showError(context, error);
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

class _TemplatesTab extends StatelessWidget {
  const _TemplatesTab({
    required this.templates,
    required this.categories,
    required this.allCategories,
    required this.onSave,
    required this.onDelete,
  });

  final List<BudgetTemplate> templates;
  final List<Category> categories;
  final List<Category> allCategories;
  final Future<void> Function(BudgetTemplate) onSave;
  final Future<void> Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        _PlanAction(
          label: 'Crear plantilla porcentual',
          icon: Icons.add_rounded,
          onTap: () => _editTemplate(context),
        ),
        const SizedBox(height: 10),
        if (templates.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Text(
              'Crea una plantilla para repartir cada ingreso entre tus sobres.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedForeground),
            ),
          ),
        for (final template in templates) ...[
          _TemplateTile(
            template: template,
            categories: allCategories,
            onEdit: () => _editTemplate(context, template),
            onDelete: () => _confirmDelete(context, template),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Future<void> _editTemplate(
    BuildContext context, [
    BudgetTemplate? template,
  ]) async {
    if (categories.isEmpty) {
      _showMessage(context, 'Primero crea una categoría de egreso con sobre.');
      return;
    }
    final result = await showDialog<BudgetTemplate>(
      context: context,
      builder: (_) => BudgetTemplateEditorDialog(
        categories: categories,
        template: template,
      ),
    );
    if (result == null) return;
    try {
      await onSave(result);
    } on Exception catch (error) {
      if (!context.mounted) return;
      _showError(context, error);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BudgetTemplate template,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar plantilla'),
        content: Text('¿Eliminar “${template.name}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await onDelete(template.id);
    } on Exception catch (error) {
      if (!context.mounted) return;
      _showError(context, error);
    }
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  final BudgetTemplate template;
  final List<Category> categories;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final categoriesById = {for (final item in categories) item.id: item};
    final assigned = template.allocations
        .map((allocation) {
          final category = categoriesById[allocation.categoryId];
          return '${category?.emoji ?? ''} ${category?.name ?? 'Categoría'} '
              '${allocation.percentage.toStringAsFixed(0)}%';
        })
        .join('  ·  ');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        title: Text(template.name),
        subtitle: Text(
          '${template.totalPercentage.toStringAsFixed(0)}% asignado · '
          '${(100 - template.totalPercentage).toStringAsFixed(1)}% sin asignar\n'
          '$assigned',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          tooltip: 'Acciones de ${template.name}',
          onSelected: (action) {
            if (action == 'edit') onEdit();
            if (action == 'delete') onDelete();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.edit_outlined),
                title: Text('Editar'),
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.delete_outline_rounded),
                title: Text('Eliminar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanAction extends StatelessWidget {
  const _PlanAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

void _showError(BuildContext context, Object error) {
  _showMessage(context, 'No se pudo completar la operación: $error');
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
